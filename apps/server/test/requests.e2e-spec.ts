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
      readonly mode?: 'need_item' | 'ordering';
      readonly amountInr?: number;
      readonly cartValueInr?: number;
      readonly freeDeliveryThresholdInr?: number;
      readonly radiusM?: 50 | 100 | 200 | 500;
      readonly location?: { readonly lat: number; readonly lng: number };
    } = {},
  ): Promise<IntentDto> {
    const res = await auth(request(server).post('/v1/intents'), token)
      .send({
        mode: overrides.mode ?? 'need_item',
        platform: 'blinkit',
        itemName: 'Milk 500 ml',
        amountInr: overrides.amountInr ?? 34,
        cartValueInr: overrides.cartValueInr,
        freeDeliveryThresholdInr: overrides.freeDeliveryThresholdInr,
        radiusM: overrides.radiusM ?? 50,
        location: overrides.location ?? ORIGIN,
        landmark: 'Block C lobby',
      })
      .expect(201);
    return res.body as IntentDto;
  }

  // Case 1
  it('1. send -> 201 Request with amountInr, fromMode, toMode, distanceM multiple of 5, no coordinates', async () => {
    const a = await createOnboardedUser('Aditi');
    const b = await createOnboardedUser('Neha');
    await postIntent(a.token, { mode: 'need_item', amountInr: 34, location: ORIGIN });
    const bIntent = await postIntent(b.token, {
      mode: 'ordering',
      amountInr: 170,
      cartValueInr: 170,
      freeDeliveryThresholdInr: 199,
      location: NEAR_30M,
    });

    const res = await auth(request(server).post('/v1/requests'), a.token)
      .send({ toIntentId: bIntent.id })
      .expect(201);

    const body = res.body as RequestDto;
    expect(body.amountInr).toBe(34);
    expect(body.fromMode).toBe('need_item');
    expect(body.toMode).toBe('ordering');
    expect(body.distanceM).toBeGreaterThanOrEqual(5);
    expect(body.distanceM % 5).toBe(0);
    expect(body.cartBeforeInr).toBe(170);
    expect(body.cartAfterInr).toBe(204);
    expect(body.overFreeDeliveryInr).toBe(5);
    expect(body.status).toBe('pending');
    expectNoRequestSecrets(body);
  });

  // Case 2
  it('2. 4th pending outgoing -> 409 REQUEST_LIMIT_REACHED; after one is cancelled, sending works again', async () => {
    const sender = await createOnboardedUser('Sender');
    await postIntent(sender.token, { location: ORIGIN });

    const targets: IntentDto[] = [];
    for (let i = 0; i < 4; i += 1) {
      const target = await createOnboardedUser(`Target${i}`);
      targets.push(await postIntent(target.token, { mode: 'ordering', location: NEAR_30M }));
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
    const targetIntent = await postIntent(receiver.token, { mode: 'ordering', location: NEAR_30M });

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
    const bIntent = await postIntent(b.token, { mode: 'ordering', location: NEAR_30M });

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
    const bIntent = await postIntent(b.token, { mode: 'ordering', location: NEAR_30M });
    const cIntent = await postIntent(c.token, { mode: 'ordering', location: NEAR_30M });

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
      mode: 'ordering',
      radiusM: 50,
      location: FAR_200M,
    });
    const stoppedIntent = await postIntent(stopped.token, { mode: 'ordering', location: NEAR_30M });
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
      mode: 'ordering',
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
      mode: 'ordering',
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
  it('9. accept (need_item -> ordering) -> 200 RequestAccepted, open group, host = receiver, intents & users updated, GET group 200/404', async () => {
    const sender = await createOnboardedUser('AccSender');
    const receiver = await createOnboardedUser('AccReceiver');
    const third = await createOnboardedUser('AccThird');
    const senderIntent = await postIntent(sender.token, { mode: 'need_item', location: ORIGIN });
    const receiverIntent = await postIntent(receiver.token, {
      mode: 'ordering',
      location: NEAR_30M,
    });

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
    expect(accepted.group.status).toBe('open');
    expect(accepted.group.hostId).toBe(receiver.userId);
    expect(accepted.group.members).toHaveLength(2);
    expect(accepted.group.members.every((m) => m.state === 'active')).toBe(true);
    expect(accepted.group).not.toHaveProperty('readOnlyUntil');

    const [sIntentDoc, rIntentDoc, sUserDoc, rUserDoc] = await Promise.all([
      intents.findById(senderIntent.id).lean<Intent>().exec(),
      intents.findById(receiverIntent.id).lean<Intent>().exec(),
      users.findById(sender.userId).lean<User>().exec(),
      users.findById(receiver.userId).lean<User>().exec(),
    ]);
    expect(sIntentDoc?.status).toBe('matched');
    expect(rIntentDoc?.status).toBe('active');
    expect(rIntentDoc?.groupId?.toHexString()).toBe(accepted.group.id);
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

  // Case 10
  it('10. two need_item intents -> group host_needed, hostId null, both intents matched', async () => {
    const a = await createOnboardedUser('NeedA');
    const b = await createOnboardedUser('NeedB');
    const aIntent = await postIntent(a.token, { mode: 'need_item', location: ORIGIN });
    const bIntent = await postIntent(b.token, { mode: 'need_item', location: NEAR_30M });

    const sent = await auth(request(server).post('/v1/requests'), a.token)
      .send({ toIntentId: bIntent.id })
      .expect(201);
    const reqId = (sent.body as RequestDto).id;

    const acceptedRes = await auth(
      request(server).post(`/v1/requests/${reqId}/accept`),
      b.token,
    ).expect(200);
    const accepted = acceptedRes.body as RequestAcceptedDto;

    expect(accepted.group.status).toBe('host_needed');
    expect(accepted.group.hostId).toBeNull();
    const [aDoc, bDoc] = await Promise.all([
      intents.findById(aIntent.id).lean<Intent>().exec(),
      intents.findById(bIntent.id).lean<Intent>().exec(),
    ]);
    expect(aDoc?.status).toBe('matched');
    expect(bDoc?.status).toBe('matched');
  });

  // Case 11
  it('11. host with room: 3rd user joins -> same group, 3 members; joiner other pending requests cancelled (group_joined)', async () => {
    const host = await createOnboardedUser('Host11');
    const j1 = await createOnboardedUser('Join1_11');
    const j2 = await createOnboardedUser('Join2_11');
    const bystander = await createOnboardedUser('Bystander11');

    const hostIntent = await postIntent(host.token, { mode: 'ordering', location: ORIGIN });
    await postIntent(j1.token, { mode: 'need_item', location: NEAR_30M });
    await postIntent(j2.token, { mode: 'need_item', location: NEAR_30M });
    const bystanderIntent = await postIntent(bystander.token, {
      mode: 'ordering',
      location: NEAR_30M,
    });

    const r1 = await auth(request(server).post('/v1/requests'), j1.token)
      .send({ toIntentId: hostIntent.id })
      .expect(201);
    const g1 = (
      await auth(
        request(server).post(`/v1/requests/${(r1.body as RequestDto).id}/accept`),
        host.token,
      ).expect(200)
    ).body as RequestAcceptedDto;

    const r2 = await auth(request(server).post('/v1/requests'), j2.token)
      .send({ toIntentId: hostIntent.id })
      .expect(201);
    const rOther = await auth(request(server).post('/v1/requests'), j2.token)
      .send({ toIntentId: bystanderIntent.id })
      .expect(201);

    const g2 = (
      await auth(
        request(server).post(`/v1/requests/${(r2.body as RequestDto).id}/accept`),
        host.token,
      ).expect(200)
    ).body as RequestAcceptedDto;

    expect(g2.group.id).toBe(g1.group.id);
    expect(g2.group.members).toHaveLength(3);

    const cancelledOther = (
      await auth(
        request(server).get(`/v1/requests/${(rOther.body as RequestDto).id}`),
        j2.token,
      ).expect(200)
    ).body as RequestDto;
    expect(cancelledOther.status).toBe('cancelled');
    expect(cancelledOther.cancelReason).toBe('group_joined');
  });

  // Case 12
  it('12. group reaches 4 -> host intent matched, pending to host cancelled (group_full), new send rejected', async () => {
    const host = await createOnboardedUser('Host12');
    const hostIntent = await postIntent(host.token, { mode: 'ordering', location: ORIGIN });

    const joiners: { token: string }[] = [];
    for (let i = 0; i < 4; i += 1) {
      const u = await createOnboardedUser(`Join12_${i}`);
      await postIntent(u.token, { mode: 'need_item', location: NEAR_30M });
      joiners.push(u);
    }

    // Send all 4 requests to host before accepting the 3rd, or send 4th before 3rd accepts.
    for (const joiner of joiners.slice(0, 2)) {
      const r = await auth(request(server).post('/v1/requests'), joiner.token)
        .send({ toIntentId: hostIntent.id })
        .expect(201);
      await auth(
        request(server).post(`/v1/requests/${(r.body as RequestDto).id}/accept`),
        host.token,
      ).expect(200);
    }

    const joiner3 = joiners[2];
    const joiner4 = joiners[3];
    if (joiner3 === undefined || joiner4 === undefined) throw new Error('missing joiners');
    // Both 3rd and 4th send to host while group has 3 members
    const r3 = await auth(request(server).post('/v1/requests'), joiner3.token)
      .send({ toIntentId: hostIntent.id })
      .expect(201);
    const r4 = await auth(request(server).post('/v1/requests'), joiner4.token)
      .send({ toIntentId: hostIntent.id })
      .expect(201);

    const acc3 = (
      await auth(
        request(server).post(`/v1/requests/${(r3.body as RequestDto).id}/accept`),
        host.token,
      ).expect(200)
    ).body as RequestAcceptedDto;
    expect(acc3.group.members).toHaveLength(4);

    const hostIntentDoc = await intents.findById(hostIntent.id).lean<Intent>().exec();
    expect(hostIntentDoc?.status).toBe('matched');

    const r4After = (
      await auth(
        request(server).get(`/v1/requests/${(r4.body as RequestDto).id}`),
        joiner4.token,
      ).expect(200)
    ).body as RequestDto;
    expect(r4After.status).toBe('cancelled');
    expect(r4After.cancelReason).toBe('group_full');

    const lateUser = await createOnboardedUser('Late12');
    await postIntent(lateUser.token, { mode: 'need_item', location: NEAR_30M });
    const lateRes = await auth(request(server).post('/v1/requests'), lateUser.token)
      .send({ toIntentId: hostIntent.id })
      .expect(409);
    expect(['TARGET_NOT_AVAILABLE', 'GROUP_FULL']).toContain(
      (lateRes.body as { error: { code: string } }).error.code,
    );
  });

  // Case 13
  it('13. race: accept and cancel same request in parallel -> exactly one succeeds; never group + cancelled', async () => {
    const sender = await createOnboardedUser('Race13S');
    const receiver = await createOnboardedUser('Race13R');
    await postIntent(sender.token, { mode: 'need_item', location: ORIGIN });
    const rIntent = await postIntent(receiver.token, { mode: 'ordering', location: NEAR_30M });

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

    await postIntent(a.token, { mode: 'ordering', location: ORIGIN });
    const bIntent = await postIntent(b.token, { mode: 'need_item', location: NEAR_30M });
    await postIntent(c.token, { mode: 'ordering', location: ORIGIN });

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
    await postIntent(a.token, { mode: 'need_item', location: ORIGIN });
    const bIntent = await postIntent(b.token, { mode: 'ordering', location: NEAR_30M });

    const sent = await auth(request(server).post('/v1/requests'), a.token)
      .send({ toIntentId: bIntent.id })
      .expect(201);
    await auth(
      request(server).post(`/v1/requests/${(sent.body as RequestDto).id}/accept`),
      b.token,
    ).expect(200);

    const res = await auth(request(server).post('/v1/intents'), a.token)
      .send({
        mode: 'need_item',
        platform: 'blinkit',
        itemName: 'Bread',
        amountInr: 40,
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
    const rIntent = await postIntent(receiver.token, { mode: 'ordering', location: NEAR_30M });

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
