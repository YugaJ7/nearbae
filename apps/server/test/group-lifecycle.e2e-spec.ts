import type { INestApplication, Type } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import type { Model } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { configureApp } from '../src/common/http/configure-app';
import { IDENTITY_VERIFIER } from '../src/firebase/identity-verifier';
import { GROUP_MODEL, type Group } from '../src/groups/group.schema';
import type { GroupDto } from '../src/groups/groups.mapper';
import { INTENT_MODEL, type Intent } from '../src/intents/intent.schema';
import type { IntentDto } from '../src/intents/intents.dto';
import { LocationWriteLimiter } from '../src/intents/location-write-limiter';
import { MESSAGE_MODEL, type Message } from '../src/messages/message.schema';
import { REQUEST_MODEL, type Request } from '../src/requests/request.schema';
import type { RequestAcceptedDto, RequestDto } from '../src/requests/requests.dto';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { onboard } from './support/onboard';

const ORIGIN = { lat: 28.6331, lng: 77.4465 };
const NEAR_30M = { lat: 28.6334, lng: 77.4465 };

describe('/v1/groups lifecycle (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let server: App;
  let users: Model<User>;
  let intents: Model<Intent>;
  let requests: Model<Request>;
  let groups: Model<Group>;
  let messages: Model<Message>;
  let userSeq = 0;

  beforeAll(async () => {
    // eslint-disable-next-line @typescript-eslint/no-require-imports
    const { AppModule } = require('../src/app.module') as { AppModule: Type };

    const moduleRef = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(IDENTITY_VERIFIER)
      .useValue(identity)
      .compile();

    app = moduleRef.createNestApplication({ logger: false });
    configureApp(app);
    await app.init();
    // Each user posts several intents within seconds here; the location-write limit is unit-tested.
    jest.spyOn(app.get(LocationWriteLimiter), 'assertAllowed').mockImplementation(() => undefined);

    server = app.getHttpServer() as App;
    users = app.get<Model<User>>(getModelToken(USER_MODEL));
    intents = app.get<Model<Intent>>(getModelToken(INTENT_MODEL));
    requests = app.get<Model<Request>>(getModelToken(REQUEST_MODEL));
    groups = app.get<Model<Group>>(getModelToken(GROUP_MODEL));
    messages = app.get<Model<Message>>(getModelToken(MESSAGE_MODEL));

    await Promise.all([
      users.syncIndexes(),
      intents.syncIndexes(),
      requests.syncIndexes(),
      groups.syncIndexes(),
    ]);
  });

  beforeEach(async () => {
    await Promise.all([
      requests.deleteMany({}),
      groups.deleteMany({}),
      intents.deleteMany({}),
      users.deleteMany({}),
      messages.deleteMany({}),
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
    const uid = `lc-u-${userSeq}`;
    const token = identity.idToken(uid, { email: `${uid}@example.com`, emailVerified: true });
    await auth(request(server).post('/v1/auth/session'), token).expect(201);
    await onboard(server, token, name);
    const doc = await users.findOne({ firebaseUid: uid }).lean<User>().exec();
    if (doc === null) throw new Error(`User not found for ${uid}`);
    return { token, userId: doc._id.toHexString() };
  }

  async function postIntent(
    token: string,
    location: { readonly lat: number; readonly lng: number },
  ): Promise<IntentDto> {
    const res = await auth(request(server).post('/v1/intents'), token)
      .send({
        platform: 'blinkit',
        cartValueInr: 40,
        freeDeliveryGapInr: 159,
        radiusM: 50,
        location,
      })
      .expect(201);
    return res.body as IntentDto;
  }

  async function formTwoMemberGroup(): Promise<{
    groupId: string;
    host: { token: string; userId: string; intentId: string };
    joiner: { token: string; userId: string; intentId: string };
  }> {
    const joiner = await createOnboardedUser('Joiner');
    const host = await createOnboardedUser('Host');
    const joinerIntent = await postIntent(joiner.token, ORIGIN);
    const hostIntent = await postIntent(host.token, NEAR_30M);

    const sent = (
      await auth(request(server).post('/v1/requests'), joiner.token)
        .send({ toIntentId: hostIntent.id })
        .expect(201)
    ).body as RequestDto;

    const accepted = (
      await auth(request(server).post(`/v1/requests/${sent.id}/accept`), host.token).expect(200)
    ).body as RequestAcceptedDto;

    return {
      groupId: accepted.group.id,
      host: { ...host, intentId: hostIntent.id },
      joiner: { ...joiner, intentId: joinerIntent.id },
    };
  }

  /** System messages of a group, oldest first, as `[key, params]`. */
  async function systemMessagesOf(groupId: string): Promise<[string, unknown][]> {
    const posted = await messages
      .find({ groupId, type: 'system' })
      .sort({ _id: 1 })
      .lean<Message[]>()
      .exec();
    return posted.map((m) => [m.body, m.params]);
  }

  /**
   * An `open` group: `Host` hosts, `Joiner` and `Third` are joiners. Joiner has paid (confirmed),
   * Third proposed cash. Built through the model so the leave paths are tested in isolation.
   */
  async function formOpenThreeMemberGroup() {
    const { groupId, host, joiner } = await formTwoMemberGroup();
    const third = await createOnboardedUser('Third');
    const thirdIntent = await postIntent(third.token, NEAR_30M);
    const paidAt = new Date();

    await groups.updateOne(
      { _id: groupId },
      {
        $set: {
          status: 'open',
          hostId: host.userId,
          hostUpiId: 'host@oksbi',
          hostNeededSince: null,
          activeCount: 3,
          'members.1.role': 'host',
          'members.1.payment.status': 'not_applicable',
          'members.0.payment': {
            status: 'confirmed',
            method: 'upi',
            sentAt: paidAt,
            confirmedAt: paidAt,
            lastRemindedAt: null,
          },
        },
      },
    );
    await groups.updateOne(
      { _id: groupId },
      {
        $push: {
          members: {
            userId: third.userId,
            role: 'joiner',
            state: 'active',
            items: [],
            shareInr: 0,
            cartValueInr: 40,
            gapInr: 159,
            feeSavedInr: 30,
            payment: {
              status: 'cash_proposed',
              method: 'cash',
              sentAt: paidAt,
              confirmedAt: null,
              lastRemindedAt: null,
            },
            itemUnavailable: false,
            receivedAt: null,
            joinedAt: new Date(),
            leftAt: null,
          },
        },
      },
    );
    await users.updateOne({ _id: third.userId }, { $set: { activeGroupId: groupId } });
    await intents.updateOne({ _id: thirdIntent.id }, { $set: { groupId } });
    return { groupId, host, joiner, third: { ...third, intentId: thirdIntent.id } };
  }

  it('host leaves an open 3-member group -> host_needed, payments reset, refund reminder', async () => {
    const { groupId, host, joiner } = await formOpenThreeMemberGroup();

    const leftRes = await auth(
      request(server).post(`/v1/groups/${groupId}/leave`),
      host.token,
    ).expect(200);
    const body = leftRes.body as GroupDto;
    expect(body.status).toBe('host_needed');
    expect(body.hostId).toBeNull();
    expect(body.hostNeededSince).not.toBeNull();

    const hostDoc = await users.findById(host.userId).lean<User>().exec();
    expect(hostDoc?.activeGroupId).toBeNull();

    const hostIntentDoc = await intents.findById(host.intentId).lean<Intent>().exec();
    expect(hostIntentDoc?.status).toBe('cancelled');

    // Joiner can still read the group; host gets 404.
    await auth(request(server).get(`/v1/groups/${groupId}`), joiner.token).expect(200);
    await auth(request(server).get(`/v1/groups/${groupId}`), host.token).expect(404);

    // Money and cash promises were with the departed host: every joiner payment is pending again.
    const groupDoc = await groups.findById(groupId).lean<Group>().exec();
    const remaining = groupDoc?.members.filter((m) => m.state === 'active') ?? [];
    expect(remaining).toHaveLength(2);
    for (const member of remaining) {
      expect(member.payment).toMatchObject({ status: 'pending', method: null, confirmedAt: null });
    }
    expect(await systemMessagesOf(groupId)).toEqual([
      ['group_created', null],
      ['member_left', { name: 'Host' }],
      ['refund_reminder', { name: 'Host' }],
    ]);
  });

  it('a joiner leaves an open 3-member group -> stays open, member_left only, payments kept', async () => {
    const { groupId, joiner, third } = await formOpenThreeMemberGroup();

    const res = await auth(request(server).post(`/v1/groups/${groupId}/leave`), third.token).expect(
      200,
    );
    const body = res.body as GroupDto;
    expect(body.status).toBe('open');
    expect(body.members.filter((m) => m.state === 'active')).toHaveLength(2);

    const [thirdDoc, thirdIntentDoc, groupDoc] = await Promise.all([
      users.findById(third.userId).lean<User>().exec(),
      intents.findById(third.intentId).lean<Intent>().exec(),
      groups.findById(groupId).lean<Group>().exec(),
    ]);
    expect(thirdDoc?.activeGroupId).toBeNull();
    expect(thirdIntentDoc?.status).toBe('cancelled');
    const joinerMember = groupDoc?.members.find((m) => m.userId.toHexString() === joiner.userId);
    expect(joinerMember?.payment.status).toBe('confirmed');
    expect(await systemMessagesOf(groupId)).toEqual([
      ['group_created', null],
      ['member_left', { name: 'Third' }],
    ]);
  });

  it('a joiner who paid leaves -> the chat reminds the host to refund them', async () => {
    const { groupId, joiner } = await formOpenThreeMemberGroup();

    await auth(request(server).post(`/v1/groups/${groupId}/leave`), joiner.token).expect(200);

    expect(await systemMessagesOf(groupId)).toEqual([
      ['group_created', null],
      ['member_left', { name: 'Joiner' }],
      ['refund_due', { name: 'Joiner' }],
    ]);
  });

  it('host leaves with 1 joiner -> host_needed; the joiner can set the place, take over and find more', async () => {
    const { groupId, host, joiner } = await formTwoMemberGroup();
    await auth(request(server).post(`/v1/groups/${groupId}/host`), host.token).expect(200);

    const left = (
      await auth(request(server).post(`/v1/groups/${groupId}/leave`), host.token).expect(200)
    ).body as GroupDto;
    expect(left.status).toBe('host_needed');

    await auth(request(server).patch(`/v1/groups/${groupId}/meeting-point`), joiner.token)
      .send({ label: 'Main gate' })
      .expect(200);
    const taken = (
      await auth(request(server).post(`/v1/groups/${groupId}/host`), joiner.token).expect(200)
    ).body as GroupDto;
    expect(taken).toMatchObject({ status: 'open', hostId: joiner.userId });

    // One person cannot order alone.
    const alone = await auth(
      request(server).post(`/v1/groups/${groupId}/order-placed`),
      joiner.token,
    ).expect(409);
    expect((alone.body as { error: { code: string } }).error.code).toBe('NOT_ENOUGH_MEMBERS');

    // Someone new can join the group that is down to one person.
    const third = await createOnboardedUser('Third');
    await postIntent(third.token, NEAR_30M);
    const live = await intents
      .findOne({ userId: joiner.userId, groupId, status: 'active' })
      .lean<Intent>()
      .exec();
    if (live === null) throw new Error('the joiner should still be searching');
    const sent = (
      await auth(request(server).post('/v1/requests'), third.token)
        .send({ toIntentId: live._id.toHexString() })
        .expect(201)
    ).body as RequestDto;
    const accepted = (
      await auth(request(server).post(`/v1/requests/${sent.id}/accept`), joiner.token).expect(200)
    ).body as RequestAcceptedDto;
    expect(accepted.group.id).toBe(groupId);
    expect(accepted.group.members.filter((m) => m.state === 'active')).toHaveLength(2);
  });

  it('member closes host_needed group -> 204, then GET returns 404', async () => {
    const { groupId, joiner, host } = await formTwoMemberGroup();

    await auth(request(server).post(`/v1/groups/${groupId}/close`), joiner.token).expect(204);

    await auth(request(server).get(`/v1/groups/${groupId}`), joiner.token).expect(404);
    await auth(request(server).get(`/v1/groups/${groupId}`), host.token).expect(404);
    expect(await groups.findById(groupId).lean().exec()).toBeNull();
  });

  it('last other member leaves -> closes as not_enough_members, 404 after', async () => {
    const { groupId, joiner, host } = await formTwoMemberGroup();

    const res = await auth(
      request(server).post(`/v1/groups/${groupId}/leave`),
      joiner.token,
    ).expect(200);
    const body = res.body as GroupDto;
    expect(body.status).toBe('closed');
    expect(body.closeReason).toBe('not_enough_members');

    await auth(request(server).get(`/v1/groups/${groupId}`), host.token).expect(404);
    await auth(request(server).get(`/v1/groups/${groupId}`), joiner.token).expect(404);
  });

  it('a close before ordering writes no history, prompts or stats and deletes the chat', async () => {
    const { groupId, host, joiner } = await formTwoMemberGroup();

    await auth(request(server).post(`/v1/groups/${groupId}/close`), host.token).expect(204);

    for (const { token } of [host, joiner]) {
      const orders = await auth(request(server).get('/v1/me/orders'), token).expect(200);
      expect(orders.body).toMatchObject({
        items: [],
        totals: { ordersPooled: 0, feesSavedInr: 0 },
      });
      const prompts = await auth(request(server).get('/v1/me/rating-prompts'), token).expect(200);
      expect(prompts.body).toMatchObject({ items: [] });
    }
    expect(await messages.countDocuments({ groupId })).toBe(0);
    expect(await requests.countDocuments({ groupId })).toBe(0);
  });

  it('leave after ordered -> 409 LEAVE_NOT_ALLOWED', async () => {
    const { groupId, joiner } = await formTwoMemberGroup();
    await groups.updateOne(
      { _id: groupId },
      { $set: { status: 'ordered', orderPlacedAt: new Date() } },
    );

    const res = await auth(
      request(server).post(`/v1/groups/${groupId}/leave`),
      joiner.token,
    ).expect(409);
    expect((res.body as { error: { code: string } }).error.code).toBe('LEAVE_NOT_ALLOWED');
  });

  it('find-more creates an intent with groupId, rejects INTENT_ALREADY_ACTIVE and GROUP_FULL', async () => {
    const { groupId, joiner } = await formTwoMemberGroup();

    // Joiner currently has an active intent from group creation -> INTENT_ALREADY_ACTIVE
    const dupRes = await auth(request(server).post(`/v1/groups/${groupId}/find-more`), joiner.token)
      .send({ location: ORIGIN })
      .expect(409);
    expect((dupRes.body as { error: { code: string } }).error.code).toBe('INTENT_ALREADY_ACTIVE');

    // End joiner's active intent, then find-more succeeds
    await intents.updateOne(
      { _id: joiner.intentId },
      { $set: { status: 'expired' }, $unset: { location: 1 } },
    );
    const createdRes = await auth(
      request(server).post(`/v1/groups/${groupId}/find-more`),
      joiner.token,
    )
      .send({ location: ORIGIN, landmark: 'Gate 2' })
      .expect(201);
    const created = createdRes.body as IntentDto;
    expect(created.groupId).toBe(groupId);
    expect(created.status).toBe('active');
    expect(created.radiusM).toBe(50);

    // When activeCount == 4 -> GROUP_FULL
    await groups.updateOne({ _id: groupId }, { $set: { activeCount: 4 } });
    const fullRes = await auth(
      request(server).post(`/v1/groups/${groupId}/find-more`),
      joiner.token,
    )
      .send({ location: ORIGIN })
      .expect(409);
    expect((fullRes.body as { error: { code: string } }).error.code).toBe('GROUP_FULL');
  });

  it("a joiner's find-more lets a newcomer in after the host's own search ended; the host decides", async () => {
    const { groupId, host, joiner } = await formTwoMemberGroup();
    await auth(request(server).post(`/v1/groups/${groupId}/host`), host.token).expect(200);
    await intents.updateMany(
      { _id: { $in: [host.intentId, joiner.intentId] } },
      { $set: { status: 'expired' }, $unset: { location: 1 } },
    );
    const posted = (
      await auth(request(server).post(`/v1/groups/${groupId}/find-more`), joiner.token)
        .send({ location: ORIGIN })
        .expect(201)
    ).body as IntentDto;
    const newcomer = await createOnboardedUser('Newcomer');
    await postIntent(newcomer.token, NEAR_30M);

    const sent = (
      await auth(request(server).post('/v1/requests'), newcomer.token)
        .send({ toIntentId: posted.id })
        .expect(201)
    ).body as RequestDto;
    expect(sent.status).toBe('pending');
    // Only the host may accept, not the member who re-posted
    await auth(request(server).post(`/v1/requests/${sent.id}/accept`), joiner.token).expect(404);
    const accepted = (
      await auth(request(server).post(`/v1/requests/${sent.id}/accept`), host.token).expect(200)
    ).body as RequestAcceptedDto;

    expect(accepted.group.id).toBe(groupId);
    expect(accepted.group.members.map((m) => m.user.id)).toContain(newcomer.userId);
  });
});
