import type { INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import { type Model, Types } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { AppModule } from '../src/app.module';
import { configureApp } from '../src/common/http/configure-app';
import { IDENTITY_VERIFIER } from '../src/firebase/identity-verifier';
import { GROUP_MODEL, type Group } from '../src/groups/group.schema';
import type { GroupDto } from '../src/groups/groups.mapper';
import { INTENT_MODEL, type Intent } from '../src/intents/intent.schema';
import type { IntentDto } from '../src/intents/intents.dto';
import { LocationWriteLimiter } from '../src/intents/location-write-limiter';
import type { NearbyResponseDto } from '../src/nearby/nearby.mapper';
import { BLOCK_MODEL, type Block } from '../src/nearby/visibility/block.schema';
import { REQUEST_MODEL, type Request } from '../src/requests/request.schema';
import type { RequestAcceptedDto, RequestDto } from '../src/requests/requests.dto';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { onboard } from './support/onboard';

const ORIGIN = { lat: 28.6331, lng: 77.4465 };
/** ~33 m north of ORIGIN after 4-decimal coordinate rounding. */
const NEAR_30M = { lat: 28.6334, lng: 77.4465 };
/** ~200 m north of ORIGIN (outside 50 m mutual range). */
const FAR_200M = { lat: 28.635, lng: 77.4465 };

function expectNoRequestSecrets(body: unknown): void {
  const serialized = JSON.stringify(body);
  expect(serialized).not.toContain('"coordinates"');
  expect(serialized).not.toContain('"location"');
  expect(serialized).not.toContain('"fromIntentId"');
  expect(serialized).not.toContain('"toIntentId"');
  expect(serialized).not.toContain('@example.com');
}

describe('/v1/requests (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let server: App;
  let users: Model<User>;
  let intents: Model<Intent>;
  let requests: Model<Request>;
  let groups: Model<Group>;
  let blocks: Model<Block>;
  let userSeq = 0;

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(IDENTITY_VERIFIER)
      .useValue(identity)
      .compile();

    app = moduleRef.createNestApplication({ logger: false });
    configureApp(app);
    await app.init();
    jest.spyOn(app.get(LocationWriteLimiter), 'assertAllowed').mockImplementation(() => undefined);

    server = app.getHttpServer() as App;
    users = app.get<Model<User>>(getModelToken(USER_MODEL));
    intents = app.get<Model<Intent>>(getModelToken(INTENT_MODEL));
    requests = app.get<Model<Request>>(getModelToken(REQUEST_MODEL));
    groups = app.get<Model<Group>>(getModelToken(GROUP_MODEL));
    blocks = app.get<Model<Block>>(getModelToken(BLOCK_MODEL));

    await Promise.all([
      users.syncIndexes(),
      intents.syncIndexes(),
      requests.syncIndexes(),
      groups.syncIndexes(),
      blocks.syncIndexes(),
    ]);
  });

  beforeEach(async () => {
    await Promise.all([
      requests.deleteMany({}),
      groups.deleteMany({}),
      intents.deleteMany({}),
      users.deleteMany({}),
      blocks.deleteMany({}),
    ]);
  });

  afterAll(async () => {
    await app.close();
  });

  function auth(req: request.Test, token: string): request.Test {
    return req
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN);
  }

  async function createOnboardedUser(name: string): Promise<{ token: string; userId: string }> {
    userSeq += 1;
    const uid = `req-u-${userSeq}`;
    const token = identity.idToken(uid, { email: `${uid}@example.com`, emailVerified: true });
    await auth(request(server).post('/v1/auth/session'), token).expect(201);
    await onboard(server, token, name);
    const doc = await users.findOne({ firebaseUid: uid }).lean<User>().exec();
    if (doc === null) throw new Error(`User not found for ${uid}`);
    return { token, userId: doc._id.toHexString() };
  }

  async function postIntent(
    token: string,
    overrides: {
      readonly cartValueInr?: number;
      readonly freeDeliveryGapInr?: number;
      readonly radiusM?: 50 | 100 | 200 | 500;
      readonly location?: { readonly lat: number; readonly lng: number };
    } = {},
  ): Promise<IntentDto> {
    const res = await auth(request(server).post('/v1/intents'), token)
      .send({
        platform: 'blinkit',
        cartValueInr: overrides.cartValueInr ?? 34,
        freeDeliveryGapInr: overrides.freeDeliveryGapInr ?? 165,
        radiusM: overrides.radiusM ?? 50,
        location: overrides.location ?? ORIGIN,
        landmark: 'Block C lobby',
      })
      .expect(201);
    return res.body as IntentDto;
  }

  // Case 1
  it('1. send -> 201 Request with the sender cart + gap snapshot, distanceM multiple of 5, no coordinates', async () => {
    const a = await createOnboardedUser('Aditi');
    const b = await createOnboardedUser('Neha');
    await postIntent(a.token, { cartValueInr: 80, freeDeliveryGapInr: 119, location: ORIGIN });
    const bIntent = await postIntent(b.token, { cartValueInr: 170, location: NEAR_30M });

    const res = await auth(request(server).post('/v1/requests'), a.token)
      .send({ toIntentId: bIntent.id })
      .expect(201);

    const body = res.body as RequestDto;
    expect(body.platform).toBe('blinkit');
    expect(body.fromCartValueInr).toBe(80);
    expect(body.fromGapInr).toBe(119);
    expect(body.groupId).toBeNull();
    expect(body.joinedImmediately).toBe(false);
    expect(body.distanceM).toBeGreaterThanOrEqual(5);
    expect(body.distanceM % 5).toBe(0);
    expect(body.status).toBe('pending');
    expect(body).not.toHaveProperty('amountInr');
    expect(body).not.toHaveProperty('fromMode');
    expectNoRequestSecrets(body);
  });

  // Case 2
  it('2. 4th pending outgoing -> 409 REQUEST_LIMIT_REACHED; after one is cancelled, sending works again', async () => {
    const sender = await createOnboardedUser('Sender');
    await postIntent(sender.token, { location: ORIGIN });

    const targets: IntentDto[] = [];
    for (let i = 0; i < 4; i += 1) {
      const target = await createOnboardedUser(`Target${i}`);
      targets.push(await postIntent(target.token, { location: NEAR_30M }));
    }

    const sentIds: string[] = [];
    for (const target of targets.slice(0, 3)) {
      const res = await auth(request(server).post('/v1/requests'), sender.token)
        .send({ toIntentId: target.id })
        .expect(201);
      sentIds.push((res.body as RequestDto).id);
    }

    const fourthTarget = targets[3];
    if (fourthTarget === undefined) throw new Error('missing 4th target');
    const fourth = await auth(request(server).post('/v1/requests'), sender.token)
      .send({ toIntentId: fourthTarget.id })
      .expect(409);
    expect((fourth.body as { error: { code: string } }).error.code).toBe('REQUEST_LIMIT_REACHED');

    await auth(request(server).post(`/v1/requests/${sentIds[0]}/cancel`), sender.token).expect(200);

    await auth(request(server).post('/v1/requests'), sender.token)
      .send({ toIntentId: fourthTarget.id })
      .expect(201);
  });

  // Case 3
  it('3. 21 sends in an hour (cancel each) -> 21st is 429 REQUEST_RATE_LIMITED with retryAfterS > 0', async () => {
    const sender = await createOnboardedUser('RateSender');
    const receiver = await createOnboardedUser('RateReceiver');
    await postIntent(sender.token, { location: ORIGIN });
    const targetIntent = await postIntent(receiver.token, { location: NEAR_30M });

    for (let i = 0; i < 20; i += 1) {
      const res = await auth(request(server).post('/v1/requests'), sender.token)
        .send({ toIntentId: targetIntent.id })
        .expect(201);
      const reqId = (res.body as RequestDto).id;
      await auth(request(server).post(`/v1/requests/${reqId}/cancel`), sender.token).expect(200);
    }

    const limited = await auth(request(server).post('/v1/requests'), sender.token)
      .send({ toIntentId: targetIntent.id })
      .expect(429);
    const err = (limited.body as { error: { code: string; details: { retryAfterS: number } } })
      .error;
    expect(err.code).toBe('REQUEST_RATE_LIMITED');
    expect(err.details.retryAfterS).toBeGreaterThan(0);
  });

  // Case 4
  it('4. same pair either direction while pending -> 409 REQUEST_ALREADY_PENDING', async () => {
    const a = await createOnboardedUser('PairA');
    const b = await createOnboardedUser('PairB');
    const aIntent = await postIntent(a.token, { location: ORIGIN });
    const bIntent = await postIntent(b.token, { location: NEAR_30M });

    await auth(request(server).post('/v1/requests'), a.token)
      .send({ toIntentId: bIntent.id })
      .expect(201);

    const sameDir = await auth(request(server).post('/v1/requests'), a.token)
      .send({ toIntentId: bIntent.id })
      .expect(409);
    expect((sameDir.body as { error: { code: string } }).error.code).toBe(
      'REQUEST_ALREADY_PENDING',
    );

    const reverseDir = await auth(request(server).post('/v1/requests'), b.token)
      .send({ toIntentId: aIntent.id })
      .expect(409);
    expect((reverseDir.body as { error: { code: string } }).error.code).toBe(
      'REQUEST_ALREADY_PENDING',
    );
  });

  // Case 5
  it('5. blocked either way -> 409 TARGET_NOT_AVAILABLE (never BLOCKED)', async () => {
    const a = await createOnboardedUser('BlockA');
    const b = await createOnboardedUser('BlockB');
    const c = await createOnboardedUser('BlockC');
    await postIntent(a.token, { location: ORIGIN });
    const bIntent = await postIntent(b.token, { location: NEAR_30M });
    const cIntent = await postIntent(c.token, { location: NEAR_30M });

    // A blocked B; C blocked A
    await blocks.create([
      {
        userId: new Types.ObjectId(a.userId),
        blockedUserId: new Types.ObjectId(b.userId),
      },
      {
        userId: new Types.ObjectId(c.userId),
        blockedUserId: new Types.ObjectId(a.userId),
      },
    ]);

    const res1 = await auth(request(server).post('/v1/requests'), a.token)
      .send({ toIntentId: bIntent.id })
      .expect(409);
    expect((res1.body as { error: { code: string } }).error.code).toBe('TARGET_NOT_AVAILABLE');

    const res2 = await auth(request(server).post('/v1/requests'), a.token)
      .send({ toIntentId: cIntent.id })
      .expect(409);
    expect((res2.body as { error: { code: string } }).error.code).toBe('TARGET_NOT_AVAILABLE');
  });

  // Case 6
  it('6. target out of range / own intent / stopped intent -> TARGET_NOT_AVAILABLE; no own intent -> INTENT_REQUIRED', async () => {
    const noIntentUser = await createOnboardedUser('NoIntent');
    const a = await createOnboardedUser('RangeA');
    const far = await createOnboardedUser('RangeFar');
    const stopped = await createOnboardedUser('Stopped');

    const aIntent = await postIntent(a.token, { radiusM: 50, location: ORIGIN });
    const farIntent = await postIntent(far.token, {
      radiusM: 50,
      location: FAR_200M,
    });
    const stoppedIntent = await postIntent(stopped.token, { location: NEAR_30M });
    await auth(request(server).delete(`/v1/intents/${stoppedIntent.id}`), stopped.token).expect(
      204,
    );

    const noIntentRes = await auth(request(server).post('/v1/requests'), noIntentUser.token)
      .send({ toIntentId: aIntent.id })
      .expect(409);
    expect((noIntentRes.body as { error: { code: string } }).error.code).toBe('INTENT_REQUIRED');

    for (const targetId of [farIntent.id, aIntent.id, stoppedIntent.id]) {
      const res = await auth(request(server).post('/v1/requests'), a.token)
        .send({ toIntentId: targetId })
        .expect(409);
      expect((res.body as { error: { code: string } }).error.code).toBe('TARGET_NOT_AVAILABLE');
    }
  });

  // Case 7
  it('7. decline hides receiver from sender nearby until sender posts a new intent; receiver still sees sender', async () => {
    const sender = await createOnboardedUser('DecSender');
    const receiver = await createOnboardedUser('DecReceiver');
    const senderIntent = await postIntent(sender.token, { location: ORIGIN });
    const receiverIntent = await postIntent(receiver.token, {
      location: NEAR_30M,
    });

    const sent = await auth(request(server).post('/v1/requests'), sender.token)
      .send({ toIntentId: receiverIntent.id })
      .expect(201);
    const reqId = (sent.body as RequestDto).id;

    await auth(request(server).post(`/v1/requests/${reqId}/decline`), receiver.token).expect(200);

    const senderNearby = await auth(request(server).get('/v1/nearby'), sender.token).expect(200);
    expect((senderNearby.body as NearbyResponseDto).items.map((i) => i.intentId)).not.toContain(
      receiverIntent.id,
    );

    const receiverNearby = await auth(request(server).get('/v1/nearby'), receiver.token).expect(
      200,
    );
    expect((receiverNearby.body as NearbyResponseDto).items.map((i) => i.intentId)).toContain(
      senderIntent.id,
    );

    await auth(request(server).delete(`/v1/intents/${senderIntent.id}`), sender.token).expect(204);
    await postIntent(sender.token, { location: ORIGIN });

    const senderNearbyAgain = await auth(request(server).get('/v1/nearby'), sender.token).expect(
      200,
    );
    expect((senderNearbyAgain.body as NearbyResponseDto).items.map((i) => i.intentId)).toContain(
      receiverIntent.id,
    );
  });

  // Case 8
  it('8. expiry: past expiresAt -> accept returns 409 REQUEST_EXPIRED, request is expired, receiver hidden from sender nearby', async () => {
    const sender = await createOnboardedUser('ExpSender');
    const receiver = await createOnboardedUser('ExpReceiver');
    await postIntent(sender.token, { location: ORIGIN });
    const receiverIntent = await postIntent(receiver.token, {
      location: NEAR_30M,
    });

    const sent = await auth(request(server).post('/v1/requests'), sender.token)
      .send({ toIntentId: receiverIntent.id })
      .expect(201);
    const reqId = (sent.body as RequestDto).id;

    await requests
      .updateOne(
        { _id: new Types.ObjectId(reqId) },
        { $set: { expiresAt: new Date(Date.now() - 5000) } },
      )
      .exec();

    const acceptRes = await auth(
      request(server).post(`/v1/requests/${reqId}/accept`),
      receiver.token,
    ).expect(409);
    expect((acceptRes.body as { error: { code: string } }).error.code).toBe('REQUEST_EXPIRED');

    const getRes = await auth(request(server).get(`/v1/requests/${reqId}`), sender.token).expect(
      200,
    );
    expect((getRes.body as RequestDto).status).toBe('expired');

    const nearbyRes = await auth(request(server).get('/v1/nearby'), sender.token).expect(200);
    expect((nearbyRes.body as NearbyResponseDto).items.map((i) => i.intentId)).not.toContain(
      receiverIntent.id,
    );
  });

  // Case 9
  it('9. accept -> 200 RequestAccepted, host_needed group, both intents stay active with groupId, GET group 200/404', async () => {
    const sender = await createOnboardedUser('AccSender');
    const receiver = await createOnboardedUser('AccReceiver');
    const third = await createOnboardedUser('AccThird');
    const senderIntent = await postIntent(sender.token, { location: ORIGIN });
    const receiverIntent = await postIntent(receiver.token, { location: NEAR_30M });

    const sent = await auth(request(server).post('/v1/requests'), sender.token)
      .send({ toIntentId: receiverIntent.id })
      .expect(201);
    const reqId = (sent.body as RequestDto).id;

    const acceptedRes = await auth(
      request(server).post(`/v1/requests/${reqId}/accept`),
      receiver.token,
    ).expect(200);
    const accepted = acceptedRes.body as RequestAcceptedDto;

    expect(accepted.request.status).toBe('accepted');
    expect(accepted.request.groupId).toBe(accepted.group.id);
    expect(accepted.request.joinedImmediately).toBe(false);
    expect(accepted.group.status).toBe('host_needed');
    expect(accepted.group.hostId).toBeNull();
    expect(accepted.group.members).toHaveLength(2);
    expect(accepted.group.members.every((m) => m.state === 'active')).toBe(true);
    expect(accepted.group.freeDeliveryThresholdInr).toBe(199);
    expect(accepted.group).not.toHaveProperty('readOnlyUntil');

    const [sIntentDoc, rIntentDoc, sUserDoc, rUserDoc] = await Promise.all([
      intents.findById(senderIntent.id).lean<Intent>().exec(),
      intents.findById(receiverIntent.id).lean<Intent>().exec(),
      users.findById(sender.userId).lean<User>().exec(),
      users.findById(receiver.userId).lean<User>().exec(),
    ]);
    for (const doc of [sIntentDoc, rIntentDoc]) {
      expect(doc?.status).toBe('active');
      expect(doc?.groupId?.toHexString()).toBe(accepted.group.id);
    }
    expect(sUserDoc?.activeGroupId?.toHexString()).toBe(accepted.group.id);
    expect(rUserDoc?.activeGroupId?.toHexString()).toBe(accepted.group.id);

    const g1 = await auth(
      request(server).get(`/v1/groups/${accepted.group.id}`),
      sender.token,
    ).expect(200);
    expect((g1.body as GroupDto).id).toBe(accepted.group.id);
    await auth(request(server).get(`/v1/groups/${accepted.group.id}`), receiver.token).expect(200);
    await auth(request(server).get(`/v1/groups/${accepted.group.id}`), third.token).expect(404);
  });

  /** A and B match into a hostless group; returns their intents and the group id. */
  async function formGroup(names: [string, string]) {
    const a = await createOnboardedUser(names[0]);
    const b = await createOnboardedUser(names[1]);
    const aIntent = await postIntent(a.token, {
      cartValueInr: 60,
      freeDeliveryGapInr: 139,
      location: ORIGIN,
    });
    const bIntent = await postIntent(b.token, {
      cartValueInr: 50,
      freeDeliveryGapInr: 49,
      location: NEAR_30M,
    });
    const sent = await auth(request(server).post('/v1/requests'), a.token)
      .send({ toIntentId: bIntent.id })
      .expect(201);
    const accepted = (
      await auth(
        request(server).post(`/v1/requests/${(sent.body as RequestDto).id}/accept`),
        b.token,
      ).expect(200)
    ).body as RequestAcceptedDto;
    return { a, b, aIntent, bIntent, groupId: accepted.group.id };
  }

  // Case 10
  it('10. nearby shows an open group as ONE group entry to outsiders, never to its members', async () => {
    const { a, groupId } = await formGroup(['Riya Sharma', 'Kunal']);
    const viewer = await createOnboardedUser('Viewer10');
    await postIntent(viewer.token, {
      cartValueInr: 40,
      freeDeliveryGapInr: 100,
      location: NEAR_30M,
    });

    const list = (await auth(request(server).get('/v1/nearby'), viewer.token).expect(200))
      .body as NearbyResponseDto;
    expect(list.items).toHaveLength(1);
    expect(list.items[0]).toMatchObject({
      kind: 'group',
      groupId,
      memberCount: 2,
      cartValueInr: 110,
      // max(60 + 139, 50 + 49) - 110
      freeDeliveryGapInr: 89,
      closesMyGap: true,
      hasHost: false,
      user: null,
      landmark: null,
    });
    expect([...(list.items[0]?.memberFirstNames ?? [])].sort()).toEqual(['Kunal', 'Riya']);
    expectNoRequestSecrets(list.items);

    const own = (await auth(request(server).get('/v1/nearby'), a.token).expect(200))
      .body as NearbyResponseDto;
    expect(own.items.some((i) => i.groupId === groupId)).toBe(false);
  });

  // Case 11
  it('11. hostless group: a request joins immediately (201 accepted), skips the 3-pending limit, cancels my other pending (group_joined)', async () => {
    const { a, b, aIntent, groupId } = await formGroup(['Imm11A', 'Imm11B']);
    const joiner = await createOnboardedUser('Joiner11');
    const joinerIntent = await postIntent(joiner.token, { location: NEAR_30M });

    // Fill the joiner's 3 pending slots first.
    const others: string[] = [];
    for (let i = 0; i < 3; i += 1) {
      const t = await createOnboardedUser(`Other11_${i}`);
      const tIntent = await postIntent(t.token, { location: NEAR_30M });
      const r = await auth(request(server).post('/v1/requests'), joiner.token)
        .send({ toIntentId: tIntent.id })
        .expect(201);
      others.push((r.body as RequestDto).id);
    }

    const joined = (
      await auth(request(server).post('/v1/requests'), joiner.token)
        .send({ toIntentId: aIntent.id })
        .expect(201)
    ).body as RequestDto;
    expect(joined.status).toBe('accepted');
    expect(joined.joinedImmediately).toBe(true);
    expect(joined.groupId).toBe(groupId);
    expect(joined.to.id).toBe(a.userId);
    expectNoRequestSecrets(joined);

    const group = (await auth(request(server).get(`/v1/groups/${groupId}`), b.token).expect(200))
      .body as GroupDto;
    expect(group.members).toHaveLength(3);
    const [joinerDoc, joinerIntentDoc] = await Promise.all([
      users.findById(joiner.userId).lean<User>().exec(),
      intents.findById(joinerIntent.id).lean<Intent>().exec(),
    ]);
    expect(joinerDoc?.activeGroupId?.toHexString()).toBe(groupId);
    expect(joinerIntentDoc?.status).toBe('active');
    expect(joinerIntentDoc?.groupId?.toHexString()).toBe(groupId);

    for (const id of others) {
      const r = (await auth(request(server).get(`/v1/requests/${id}`), joiner.token).expect(200))
        .body as RequestDto;
      expect(r.status).toBe('cancelled');
      expect(r.cancelReason).toBe('group_joined');
    }

    // Already in a group -> cannot join another one.
    const { aIntent: otherGroupIntent } = await formGroup(['Imm11C', 'Imm11D']);
    const again = await auth(request(server).post('/v1/requests'), joiner.token)
      .send({ toIntentId: otherGroupIntent.id })
      .expect(409);
    expect((again.body as { error: { code: string } }).error.code).toBe('ALREADY_IN_GROUP');
  });

  // Case 12
  it('12. hosted group: request goes to the host as pending; only the host accepts; at 4 every intent is matched and member requests close (group_full)', async () => {
    const {
      a: host,
      b: member,
      bIntent: memberIntent,
      aIntent: hostIntent,
      groupId,
    } = await formGroup(['Host12', 'Member12']);
    await groups.updateOne(
      { _id: groupId },
      { $set: { hostId: new Types.ObjectId(host.userId), status: 'open' } },
    );

    const c = await createOnboardedUser('Join12C');
    const cIntent = await postIntent(c.token, { location: NEAR_30M });
    const pending = (
      await auth(request(server).post('/v1/requests'), c.token)
        .send({ toIntentId: memberIntent.id })
        .expect(201)
    ).body as RequestDto;
    expect(pending.status).toBe('pending');
    expect(pending.joinedImmediately).toBe(false);
    expect(pending.to.id).toBe(host.userId);
    expect(pending.groupId).toBe(groupId);
    const stored = await requests.findById(pending.id).lean<Request>().exec();
    expect(stored?.toIntentId.toHexString()).toBe(hostIntent.id);

    // The member whose intent was targeted cannot accept.
    await auth(request(server).post(`/v1/requests/${pending.id}/accept`), member.token).expect(404);
    const acc = (
      await auth(request(server).post(`/v1/requests/${pending.id}/accept`), host.token).expect(200)
    ).body as RequestAcceptedDto;
    expect(acc.group.id).toBe(groupId);
    expect(acc.group.members).toHaveLength(3);

    // A pending request to the host from E is closed when D fills the group.
    const d = await createOnboardedUser('Join12D');
    const dIntent = await postIntent(d.token, { location: NEAR_30M });
    const e = await createOnboardedUser('Join12E');
    await postIntent(e.token, { location: NEAR_30M });
    const rD = (
      await auth(request(server).post('/v1/requests'), d.token)
        .send({ toIntentId: hostIntent.id })
        .expect(201)
    ).body as RequestDto;
    const rE = (
      await auth(request(server).post('/v1/requests'), e.token)
        .send({ toIntentId: hostIntent.id })
        .expect(201)
    ).body as RequestDto;
    const full = (
      await auth(request(server).post(`/v1/requests/${rD.id}/accept`), host.token).expect(200)
    ).body as RequestAcceptedDto;
    expect(full.group.members).toHaveLength(4);

    const docs = await intents
      .find({ _id: { $in: [hostIntent.id, memberIntent.id, cIntent.id, dIntent.id] } })
      .lean<Intent[]>()
      .exec();
    expect(docs.map((i) => i.status)).toEqual(['matched', 'matched', 'matched', 'matched']);

    const rEAfter = (await auth(request(server).get(`/v1/requests/${rE.id}`), e.token).expect(200))
      .body as RequestDto;
    expect(rEAfter.status).toBe('cancelled');
    expect(rEAfter.cancelReason).toBe('group_full');

    const late = await createOnboardedUser('Late12');
    await postIntent(late.token, { location: NEAR_30M });
    const lateRes = await auth(request(server).post('/v1/requests'), late.token)
      .send({ toIntentId: hostIntent.id })
      .expect(409);
    // The host's intent is `matched` now, so it is simply gone (GROUP_FULL is case 12b).
    expect((lateRes.body as { error: { code: string } }).error.code).toBe('TARGET_NOT_AVAILABLE');
  });

  function errorCode(res: request.Response): string {
    return (res.body as { error: { code: string } }).error.code;
  }

  // Case 12b
  it('12b. a live member intent of a group that has no room -> 409 GROUP_FULL', async () => {
    const { aIntent, groupId } = await formGroup(['Full12bA', 'Full12bB']);
    // Member intents stay live; only the group says it is full.
    await groups.updateOne({ _id: groupId }, { $set: { activeCount: 4 } });
    const late = await createOnboardedUser('Late12b');
    await postIntent(late.token, { location: NEAR_30M });

    const res = await auth(request(server).post('/v1/requests'), late.token)
      .send({ toIntentId: aIntent.id })
      .expect(409);
    expect(errorCode(res)).toBe('GROUP_FULL');
  });

  // Case 12c
  it('12c. immediate joins fill a hostless group to 4: every member intent matched, other pending close (group_full)', async () => {
    const { a, b, aIntent, bIntent, groupId } = await formGroup(['Fill12cA', 'Fill12cB']);
    const c = await createOnboardedUser('Fill12cC');
    const cIntent = await postIntent(c.token, { location: NEAR_30M });
    const d = await createOnboardedUser('Fill12cD');
    const dIntent = await postIntent(d.token, { location: NEAR_30M });
    const e = await createOnboardedUser('Fill12cE');
    const eIntent = await postIntent(e.token, { location: NEAR_30M, radiusM: 200 });

    const joinedC = (
      await auth(request(server).post('/v1/requests'), c.token)
        .send({ toIntentId: aIntent.id })
        .expect(201)
    ).body as RequestDto;
    expect(joinedC.status).toBe('accepted');

    // A pending request that touches a member (e.g. left over from a race) must close at 4.
    const now = Date.now();
    const leftover = await requests.create({
      fromUserId: new Types.ObjectId(e.userId),
      toUserId: new Types.ObjectId(b.userId),
      fromIntentId: new Types.ObjectId(eIntent.id),
      toIntentId: new Types.ObjectId(bIntent.id),
      platform: 'blinkit',
      fromCartValueInr: 34,
      fromGapInr: 165,
      distanceM: 5,
      groupId: null,
      status: 'pending',
      expiresAt: new Date(now + 60_000),
      purgeAt: new Date(now + 86_460_000),
    });

    const joinedD = (
      await auth(request(server).post('/v1/requests'), d.token)
        .send({ toIntentId: cIntent.id })
        .expect(201)
    ).body as RequestDto;
    expect(joinedD.status).toBe('accepted');
    expect(joinedD.joinedImmediately).toBe(true);

    const group = (await auth(request(server).get(`/v1/groups/${groupId}`), a.token).expect(200))
      .body as GroupDto;
    expect(group.members).toHaveLength(4);
    const docs = await intents
      .find({ _id: { $in: [aIntent.id, bIntent.id, cIntent.id, dIntent.id] } })
      .lean<Intent[]>()
      .exec();
    expect(docs).toHaveLength(4);
    expect(docs.every((i) => i.status === 'matched')).toBe(true);

    const leftoverAfter = await requests.findById(leftover._id).lean<Request>().exec();
    expect(leftoverAfter?.status).toBe('cancelled');
    expect(leftoverAfter?.cancelReason).toBe('group_full');
  });

  // Case 12d
  it('12d. a group with a moderation-hidden member is hidden from nearby and cannot be joined', async () => {
    const { b, aIntent, groupId } = await formGroup(['Mod12dA', 'Mod12dB']);
    const viewer = await createOnboardedUser('Viewer12d');
    await postIntent(viewer.token, { location: NEAR_30M });
    await users.updateOne(
      { _id: new Types.ObjectId(b.userId) },
      { $set: { 'moderation.hiddenFromNearby': true } },
    );

    const list = (await auth(request(server).get('/v1/nearby'), viewer.token).expect(200))
      .body as NearbyResponseDto;
    expect(list.items.some((i) => i.groupId === groupId)).toBe(false);

    const res = await auth(request(server).post('/v1/requests'), viewer.token)
      .send({ toIntentId: aIntent.id })
      .expect(409);
    expect(errorCode(res)).toBe('TARGET_NOT_AVAILABLE');
    const viewerDoc = await users.findById(viewer.userId).lean<User>().exec();
    expect(viewerDoc?.activeGroupId ?? null).toBeNull();
  });

  // Case 12e
  it('12e. nearby mixes group and person entries: closesMyGap first, then closest', async () => {
    const { groupId } = await formGroup(['Mix12eA', 'Mix12eB']); // cart 110, b at NEAR_30M
    const big = await createOnboardedUser('Big12e');
    const bigIntent = await postIntent(big.token, {
      cartValueInr: 150,
      radiusM: 200,
      location: { lat: 28.6337, lng: 77.4465 }, // ~33 m from the viewer
    });
    const small = await createOnboardedUser('Small12e');
    const smallIntent = await postIntent(small.token, {
      cartValueInr: 40,
      radiusM: 200,
      location: NEAR_30M, // same spot as the viewer
    });
    const viewer = await createOnboardedUser('Viewer12e');
    await postIntent(viewer.token, { freeDeliveryGapInr: 100, radiusM: 200, location: NEAR_30M });

    const list = (await auth(request(server).get('/v1/nearby'), viewer.token).expect(200))
      .body as NearbyResponseDto;
    expect(list.items.map((i) => [i.kind, i.closesMyGap])).toEqual([
      ['group', true],
      ['person', true],
      ['person', false],
    ]);
    const [groupEntry, bigEntry, smallEntry] = list.items;
    expect(groupEntry?.groupId).toBe(groupId);
    expect(bigEntry?.intentId).toBe(bigIntent.id);
    expect(smallEntry?.intentId).toBe(smallIntent.id);
    expect(groupEntry?.distanceM).toBeLessThan(bigEntry?.distanceM ?? 0);
  });

  // Case 13
  it('13. race: accept and cancel same request in parallel -> exactly one succeeds; never group + cancelled', async () => {
    const sender = await createOnboardedUser('Race13S');
    const receiver = await createOnboardedUser('Race13R');
    await postIntent(sender.token, { location: ORIGIN });
    const rIntent = await postIntent(receiver.token, { location: NEAR_30M });

    const sent = await auth(request(server).post('/v1/requests'), sender.token)
      .send({ toIntentId: rIntent.id })
      .expect(201);
    const reqId = (sent.body as RequestDto).id;

    const [accRes, canRes] = await Promise.all([
      auth(request(server).post(`/v1/requests/${reqId}/accept`), receiver.token),
      auth(request(server).post(`/v1/requests/${reqId}/cancel`), sender.token),
    ]);

    const statuses = [accRes.status, canRes.status].sort();
    expect(statuses).toEqual([200, 409]);

    const groupCount = await groups.countDocuments({}).exec();
    const reqDoc = await requests.findById(reqId).lean<Request>().exec();
    if (accRes.status === 200) {
      expect(groupCount).toBe(1);
      expect(reqDoc?.status).toBe('accepted');
    } else {
      expect(groupCount).toBe(0);
      expect(reqDoc?.status).toBe('cancelled');
    }
  });

  // Case 14
  it('14. race: user B accepts two incoming requests in parallel -> exactly one 200, other 409; B in one group', async () => {
    const a = await createOnboardedUser('Race14A');
    const b = await createOnboardedUser('Race14B');
    const c = await createOnboardedUser('Race14C');

    await postIntent(a.token, { location: ORIGIN });
    const bIntent = await postIntent(b.token, { location: NEAR_30M });
    await postIntent(c.token, { location: ORIGIN });

    const r1 = await auth(request(server).post('/v1/requests'), a.token)
      .send({ toIntentId: bIntent.id })
      .expect(201);
    const r2 = await auth(request(server).post('/v1/requests'), c.token)
      .send({ toIntentId: bIntent.id })
      .expect(201);

    const [res1, res2] = await Promise.all([
      auth(request(server).post(`/v1/requests/${(r1.body as RequestDto).id}/accept`), b.token),
      auth(request(server).post(`/v1/requests/${(r2.body as RequestDto).id}/accept`), b.token),
    ]);

    const sorted = [res1, res2].sort((x, y) => x.status - y.status);
    const first = sorted[0];
    const second = sorted[1];
    if (first === undefined || second === undefined) throw new Error('missing responses');
    expect(first.status).toBe(200);
    expect(second.status).toBe(409);
    expect(['ALREADY_IN_GROUP', 'REQUEST_NOT_PENDING']).toContain(
      (second.body as { error: { code: string } }).error.code,
    );

    const groupCount = await groups.countDocuments({}).exec();
    expect(groupCount).toBe(1);
    const bDoc = await users.findById(b.userId).lean<User>().exec();
    expect(bDoc?.activeGroupId).not.toBeNull();
  });

  // Case 15
  it('15. posting a new intent while in a group -> 409 ALREADY_IN_GROUP', async () => {
    const a = await createOnboardedUser('Grp15A');
    const b = await createOnboardedUser('Grp15B');
    await postIntent(a.token, { location: ORIGIN });
    const bIntent = await postIntent(b.token, { location: NEAR_30M });

    const sent = await auth(request(server).post('/v1/requests'), a.token)
      .send({ toIntentId: bIntent.id })
      .expect(201);
    await auth(
      request(server).post(`/v1/requests/${(sent.body as RequestDto).id}/accept`),
      b.token,
    ).expect(200);

    const res = await auth(request(server).post('/v1/intents'), a.token)
      .send({
        platform: 'blinkit',
        cartValueInr: 40,
        freeDeliveryGapInr: 159,
        radiusM: 50,
        location: ORIGIN,
      })
      .expect(409);
    expect((res.body as { error: { code: string } }).error.code).toBe('ALREADY_IN_GROUP');
  });

  // Case 16
  it('16. decline/cancel by wrong user -> 404; decline twice -> 409 REQUEST_NOT_PENDING', async () => {
    const sender = await createOnboardedUser('Wrong16S');
    const receiver = await createOnboardedUser('Wrong16R');
    const other = await createOnboardedUser('Wrong16O');
    await postIntent(sender.token, { location: ORIGIN });
    const rIntent = await postIntent(receiver.token, { location: NEAR_30M });

    const sent = await auth(request(server).post('/v1/requests'), sender.token)
      .send({ toIntentId: rIntent.id })
      .expect(201);
    const reqId = (sent.body as RequestDto).id;

    // Sender cannot decline; receiver cannot cancel; third party cannot do either
    await auth(request(server).post(`/v1/requests/${reqId}/decline`), sender.token).expect(404);
    await auth(request(server).post(`/v1/requests/${reqId}/cancel`), receiver.token).expect(404);
    await auth(request(server).post(`/v1/requests/${reqId}/decline`), other.token).expect(404);

    await auth(request(server).post(`/v1/requests/${reqId}/decline`), receiver.token).expect(200);
    const second = await auth(
      request(server).post(`/v1/requests/${reqId}/decline`),
      receiver.token,
    ).expect(409);
    expect((second.body as { error: { code: string } }).error.code).toBe('REQUEST_NOT_PENDING');
  });

  // Case 17
  it('17. onboarding gate: send without legal acceptance -> 403 LEGAL_ACCEPTANCE_REQUIRED', async () => {
    userSeq += 1;
    const uid = `unonboarded-${userSeq}`;
    const token = identity.idToken(uid, { email: `${uid}@example.com`, emailVerified: true });
    await auth(request(server).post('/v1/auth/session'), token).expect(201);

    const res = await auth(request(server).post('/v1/requests'), token)
      .send({ toIntentId: new Types.ObjectId().toHexString() })
      .expect(403);
    expect((res.body as { error: { code: string } }).error.code).toBe('LEGAL_ACCEPTANCE_REQUIRED');
  });
});
