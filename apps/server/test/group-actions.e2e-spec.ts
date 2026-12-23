import type { INestApplication, Type } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import { type Model, Types } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { configureApp } from '../src/common/http/configure-app';
import { IDENTITY_VERIFIER } from '../src/firebase/identity-verifier';
import { GROUP_MODEL, type Group } from '../src/groups/group.schema';
import type { GroupDto } from '../src/groups/groups.mapper';
import { INTENT_MODEL, type Intent } from '../src/intents/intent.schema';
import type { IntentDto } from '../src/intents/intents.dto';
import { MESSAGE_MODEL, type Message } from '../src/messages/message.schema';
import type { MessagePageDto } from '../src/messages/messages.dto';
import { REQUEST_MODEL, type Request } from '../src/requests/request.schema';
import type { OrderHistoryPageDto } from '../src/orders/orders.mapper';
import { RATING_PROMPT_MODEL, type RatingPrompt } from '../src/ratings/rating-prompt.schema';
import type { RatingPromptListDto } from '../src/ratings/ratings.dto';
import type { RequestAcceptedDto, RequestDto } from '../src/requests/requests.dto';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { onboard } from './support/onboard';

const ORIGIN = { lat: 28.6331, lng: 77.4465 };
const NEAR_30M = { lat: 28.6334, lng: 77.4465 };

interface SystemLine {
  readonly code: string | null;
  readonly params: Readonly<Record<string, string>> | null;
}

describe('/v1/groups actions (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let server: App;
  let users: Model<User>;
  let intents: Model<Intent>;
  let requests: Model<Request>;
  let groups: Model<Group>;
  let messages: Model<Message>;
  let prompts: Model<RatingPrompt>;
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

    server = app.getHttpServer() as App;
    users = app.get<Model<User>>(getModelToken(USER_MODEL));
    intents = app.get<Model<Intent>>(getModelToken(INTENT_MODEL));
    requests = app.get<Model<Request>>(getModelToken(REQUEST_MODEL));
    groups = app.get<Model<Group>>(getModelToken(GROUP_MODEL));
    messages = app.get<Model<Message>>(getModelToken(MESSAGE_MODEL));
    prompts = app.get<Model<RatingPrompt>>(getModelToken(RATING_PROMPT_MODEL));

    await Promise.all([
      users.syncIndexes(),
      intents.syncIndexes(),
      requests.syncIndexes(),
      groups.syncIndexes(),
      messages.syncIndexes(),
    ]);
  });

  beforeEach(async () => {
    await Promise.all([
      messages.deleteMany({}),
      requests.deleteMany({}),
      groups.deleteMany({}),
      intents.deleteMany({}),
      users.deleteMany({}),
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

  async function createOnboardedUser(
    name: string,
    upiId?: string,
  ): Promise<{ token: string; userId: string }> {
    userSeq += 1;
    const uid = `ga-u-${userSeq}`;
    const token = identity.idToken(uid, { email: `${uid}@example.com`, emailVerified: true });
    await auth(request(server).post('/v1/auth/session'), token).expect(201);
    await onboard(server, token, name);
    const doc = await users.findOne({ firebaseUid: uid }).lean<User>().exec();
    if (doc === null) throw new Error(`User not found for ${uid}`);
    if (upiId !== undefined) {
      await users.updateOne({ _id: doc._id }, { $set: { upiId } }).exec();
    }
    return { token, userId: doc._id.toHexString() };
  }

  async function postIntent(
    token: string,
    location: { readonly lat: number; readonly lng: number },
  ): Promise<IntentDto> {
    const res = await auth(request(server).post('/v1/intents'), token)
      .send({
        platform: 'blinkit',
        cartValueInr: 60,
        freeDeliveryGapInr: 139,
        radiusM: 50,
        location,
      })
      .expect(201);
    return res.body as IntentDto;
  }

  /** The group's system messages, oldest first (without the accept's `group_created`). */
  async function systemLines(groupId: string, token: string): Promise<SystemLine[]> {
    const page = (
      await auth(request(server).get(`/v1/groups/${groupId}/messages?limit=50`), token).expect(200)
    ).body as MessagePageDto;
    return page.items
      .filter((m) => m.type === 'system' && m.systemCode !== 'group_created')
      .map((m) => ({ code: m.systemCode, params: m.params }))
      .reverse();
  }

  async function createTwoUserGroup(hostUpiId?: string) {
    const joiner = await createOnboardedUser('Joiner');
    const host = await createOnboardedUser('Host', hostUpiId);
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
      host,
      joiner,
      joinerIntentId: joinerIntent.id,
      hostIntentId: hostIntent.id,
    };
  }

  it('completes full lifecycle: become host -> meeting point -> items -> UPI -> confirm -> order placed -> both received -> 404 -> history -> rating', async () => {
    const { groupId, host, joiner, joinerIntentId, hostIntentId } =
      await createTwoUserGroup('host@oksbi');
    const outsider = await createOnboardedUser('Outsider');

    // Non-member always gets 404
    await auth(request(server).post(`/v1/groups/${groupId}/host`), outsider.token).expect(404);

    // Become host
    const hosted = (
      await auth(request(server).post(`/v1/groups/${groupId}/host`), host.token).expect(200)
    ).body as GroupDto;
    expect(hosted.status).toBe('open');
    expect(hosted.hostId).toBe(host.userId);
    expect(hosted.hostUpiId).toBe('host@oksbi');
    expect(hosted.hostNeededSince).toBeNull();

    // Set meeting point
    const withMp = (
      await auth(request(server).patch(`/v1/groups/${groupId}/meeting-point`), joiner.token)
        .send({ label: 'Main gate', note: 'Near guard cabin' })
        .expect(200)
    ).body as GroupDto;
    expect(withMp.meetingPoint?.label).toBe('Main gate');
    expect(withMp.meetingPoint?.note).toBe('Near guard cabin');

    // The same meeting point again is a no-op: no version bump, no second system message
    const sameMp = (
      await auth(request(server).patch(`/v1/groups/${groupId}/meeting-point`), host.token)
        .send({ label: ' Main gate ', note: 'Near guard cabin' })
        .expect(200)
    ).body as GroupDto;
    expect(sameMp.version).toBe(withMp.version);

    // Joiner adds items (shareInr defaults to sum of amountInr = 68)
    const withItems = (
      await auth(request(server).put(`/v1/groups/${groupId}/members/me/items`), joiner.token)
        .send({
          items: [
            { name: 'Amul Milk', quantity: 2, amountInr: 68 },
            { name: 'Coriander', quantity: 1, amountInr: null },
          ],
        })
        .expect(200)
    ).body as GroupDto;
    const joinerMember = withItems.members.find((m) => m.user.id === joiner.userId);
    expect(joinerMember?.shareInr).toBe(68);
    expect(joinerMember?.items).toHaveLength(2);

    // Joiner marks UPI sent
    const paid = (
      await auth(request(server).post(`/v1/groups/${groupId}/members/me/payment`), joiner.token)
        .send({ method: 'upi', status: 'sent' })
        .expect(200)
    ).body as GroupDto;
    expect(paid.members.find((m) => m.user.id === joiner.userId)?.payment.status).toBe('sent');

    // Host confirms payment
    const confirmed = (
      await auth(
        request(server).post(`/v1/groups/${groupId}/members/${joiner.userId}/payment/confirm`),
        host.token,
      ).expect(200)
    ).body as GroupDto;
    expect(confirmed.members.find((m) => m.user.id === joiner.userId)?.payment.status).toBe(
      'confirmed',
    );

    // Confirming again is a no-op (no second payment_confirmed)
    const reconfirmed = (
      await auth(
        request(server).post(`/v1/groups/${groupId}/members/${joiner.userId}/payment/confirm`),
        host.token,
      ).expect(200)
    ).body as GroupDto;
    expect(reconfirmed.version).toBe(confirmed.version);

    // Cannot mark received before order placed
    const earlyReceive = await auth(
      request(server).post(`/v1/groups/${groupId}/received`),
      joiner.token,
    ).expect(409);
    expect((earlyReceive.body as { error: { code: string } }).error.code).toBe('GROUP_NOT_ORDERED');

    // Host marks order placed -> intents end as matched
    const ordered = (
      await auth(request(server).post(`/v1/groups/${groupId}/order-placed`), host.token).expect(200)
    ).body as GroupDto;
    expect(ordered.status).toBe('ordered');
    expect(ordered.orderPlacedAt).not.toBeNull();

    const endedIntents = await intents
      .find({ _id: { $in: [joinerIntentId, hostIntentId] } })
      .lean<Intent[]>()
      .exec();
    expect(endedIntents.every((i) => i.status === 'matched' && i.location === undefined)).toBe(
      true,
    );

    // System messages, oldest first. The first items (share 0 -> 68 while pending) reset no
    // payment, so no share_changed; payment sent posts nothing (the host gets a push).
    expect(await systemLines(groupId, joiner.token)).toEqual([
      { code: 'host_changed', params: { name: 'Host' } },
      { code: 'meeting_point_set', params: { label: 'Main gate' } },
      { code: 'payment_confirmed', params: { name: 'Joiner' } },
      { code: 'order_placed', params: { name: 'Host' } },
    ]);

    // Joiner marks received
    const r1 = (
      await auth(request(server).post(`/v1/groups/${groupId}/received`), joiner.token).expect(200)
    ).body as GroupDto;
    expect(r1.members.find((m) => m.user.id === joiner.userId)?.receivedAt).not.toBeNull();

    // Duplicate received -> 409 ALREADY_RECEIVED
    const dup = await auth(
      request(server).post(`/v1/groups/${groupId}/received`),
      joiner.token,
    ).expect(409);
    expect((dup.body as { error: { code: string } }).error.code).toBe('ALREADY_RECEIVED');

    // Host marks received -> closes group as completed
    const r2 = (
      await auth(request(server).post(`/v1/groups/${groupId}/received`), host.token).expect(200)
    ).body as GroupDto;
    expect(r2.members.every((m) => m.receivedAt !== null)).toBe(true);

    // After close, GET returns 404 for every caller and activeGroupId is cleared
    await auth(request(server).get(`/v1/groups/${groupId}`), host.token).expect(404);
    await auth(request(server).get(`/v1/groups/${groupId}`), joiner.token).expect(404);
    const [hostDoc, joinerDoc] = await Promise.all([
      users.findById(host.userId).lean<User>().exec(),
      users.findById(joiner.userId).lean<User>().exec(),
    ]);
    expect(hostDoc?.activeGroupId).toBeNull();
    expect(joinerDoc?.activeGroupId).toBeNull();

    // Deleted at close: chat and requests are gone with the group (ADR 0034 #1)
    expect(await messages.countDocuments({ groupId })).toBe(0);
    expect(await requests.countDocuments({ groupId })).toBe(0);

    // Every member, host included, gets a history row with the co-member's name and the fee saved
    const pairs = [
      { me: host, role: 'host', other: joiner, otherName: 'Joiner', stats: hostDoc?.stats },
      { me: joiner, role: 'joiner', other: host, otherName: 'Host', stats: joinerDoc?.stats },
    ];
    for (const { me, role, other, otherName, stats } of pairs) {
      const orders = (await auth(request(server).get('/v1/me/orders'), me.token).expect(200))
        .body as OrderHistoryPageDto;
      expect(orders.items).toHaveLength(1);
      expect(orders.items[0]).toMatchObject({
        platform: 'blinkit',
        role,
        groupSize: 2,
        coMembers: [otherName],
      });
      const feeSaved = orders.items[0]?.feeSavedInr ?? 0;
      expect(feeSaved).toBeGreaterThan(0);
      expect(orders.totals).toEqual({ ordersPooled: 1, feesSavedInr: feeSaved });
      expect(stats).toMatchObject({ ordersPooled: 1, feesSavedInr: feeSaved });

      // One rating prompt for the other member, open for 24 h
      const open = (await auth(request(server).get('/v1/me/rating-prompts'), me.token).expect(200))
        .body as RatingPromptListDto;
      expect(open.items).toHaveLength(1);
      const stored = await prompts.findOne({ userId: me.userId }).lean<RatingPrompt>().exec();
      expect(stored?.targets.map((t) => t.userId.toHexString())).toEqual([other.userId]);
      expect((stored?.expiresAt.getTime() ?? 0) - (stored?.closedAt.getTime() ?? 0)).toBe(
        24 * 60 * 60_000,
      );

      await auth(
        request(server).post(`/v1/me/rating-prompts/${stored?._id.toHexString() ?? ''}`),
        me.token,
      )
        .send({ ratings: [{ toUserId: other.userId, positive: true }] })
        .expect(204);
    }
    const rated = await users.find({}).lean<User[]>().exec();
    expect(rated.filter((u) => u.stats.ratingUp === 1)).toHaveLength(2);
  });

  it('a joiner who left and rejoined pays in cash, orders and receives; the group still completes', async () => {
    const { groupId, host, joiner } = await createTwoUserGroup('host@oksbi');
    await auth(request(server).post(`/v1/groups/${groupId}/host`), host.token).expect(200);
    // The state a leave + rejoin leaves behind: an old `left` entry before the active one.
    const doc = await groups.findById(groupId).lean<Group>().exec();
    const active = doc?.members.find((m) => m.userId.toHexString() === joiner.userId);
    if (doc === null || active === undefined) throw new Error('group not formed');
    await groups.updateOne(
      { _id: groupId },
      { $set: { members: [{ ...active, state: 'left', leftAt: new Date() }, ...doc.members] } },
    );

    await auth(request(server).put(`/v1/groups/${groupId}/members/me/items`), joiner.token)
      .send({ items: [{ name: 'Bread', quantity: 1, amountInr: 40 }] })
      .expect(200);
    await auth(request(server).post(`/v1/groups/${groupId}/members/me/payment`), joiner.token)
      .send({ method: 'cash' })
      .expect(200);
    await auth(
      request(server).post(`/v1/groups/${groupId}/members/${joiner.userId}/payment/confirm`),
      host.token,
    ).expect(200);
    const agreed = await groups.findById(groupId).lean<Group>().exec();
    expect(agreed?.members.map((m) => m.state)).toEqual([
      'left',
      ...doc.members.map(() => 'active'),
    ]);

    await auth(request(server).post(`/v1/groups/${groupId}/order-placed`), host.token).expect(200);
    // An ordered group closes only when everyone has received (ADR 0023)
    await auth(request(server).post(`/v1/groups/${groupId}/close`), host.token).expect(409);
    await auth(request(server).post(`/v1/groups/${groupId}/received`), joiner.token).expect(200);
    await auth(request(server).post(`/v1/groups/${groupId}/received`), host.token).expect(200);

    await auth(request(server).get(`/v1/groups/${groupId}`), joiner.token).expect(404);
    const history = (await auth(request(server).get('/v1/me/orders'), joiner.token).expect(200))
      .body as OrderHistoryPageDto;
    expect(history.items).toHaveLength(1);
    expect(history.items[0]?.groupSize).toBe(2);
  });

  it('enforces ITEMS_MISSING, ITEM_UNAVAILABLE_UNRESOLVED, and NOT_HOST guards', async () => {
    const { groupId, host, joiner } = await createTwoUserGroup('host@oksbi');
    await auth(request(server).post(`/v1/groups/${groupId}/host`), host.token).expect(200);

    // Joiner cannot call host-only endpoints
    const notHostOrder = await auth(
      request(server).post(`/v1/groups/${groupId}/order-placed`),
      joiner.token,
    ).expect(403);
    expect((notHostOrder.body as { error: { code: string } }).error.code).toBe('NOT_HOST');

    const notHostUnavail = await auth(
      request(server).post(`/v1/groups/${groupId}/items/${joiner.userId}/unavailable`),
      joiner.token,
    ).expect(403);
    expect((notHostUnavail.body as { error: { code: string } }).error.code).toBe('NOT_HOST');

    // ITEMS_MISSING when joiner has no items
    const missingItems = await auth(
      request(server).post(`/v1/groups/${groupId}/order-placed`),
      host.token,
    ).expect(409);
    expect((missingItems.body as { error: { code: string } }).error.code).toBe('ITEMS_MISSING');

    // Add items + settle payment, then mark item unavailable
    await auth(request(server).put(`/v1/groups/${groupId}/members/me/items`), joiner.token)
      .send({ items: [{ name: 'Bread', quantity: 1, amountInr: 40 }] })
      .expect(200);
    await auth(request(server).post(`/v1/groups/${groupId}/members/me/payment`), joiner.token)
      .send({ method: 'upi', status: 'sent' })
      .expect(200);
    await auth(
      request(server).post(`/v1/groups/${groupId}/members/${joiner.userId}/payment/confirm`),
      host.token,
    ).expect(200);

    const unavail = (
      await auth(
        request(server).post(`/v1/groups/${groupId}/items/${joiner.userId}/unavailable`),
        host.token,
      ).expect(200)
    ).body as GroupDto;
    expect(unavail.members.find((m) => m.user.id === joiner.userId)?.itemUnavailable).toBe(true);

    // Marking it again is a no-op
    const unavailAgain = (
      await auth(
        request(server).post(`/v1/groups/${groupId}/items/${joiner.userId}/unavailable`),
        host.token,
      ).expect(200)
    ).body as GroupDto;
    expect(unavailAgain.version).toBe(unavail.version);

    const unresolved = await auth(
      request(server).post(`/v1/groups/${groupId}/order-placed`),
      host.token,
    ).expect(409);
    expect((unresolved.body as { error: { code: string } }).error.code).toBe(
      'ITEM_UNAVAILABLE_UNRESOLVED',
    );

    // Joiner updates items -> clears itemUnavailable
    const resolved = (
      await auth(request(server).put(`/v1/groups/${groupId}/members/me/items`), joiner.token)
        .send({ items: [{ name: 'Whole Wheat Bread', quantity: 1, amountInr: 40 }] })
        .expect(200)
    ).body as GroupDto;
    expect(resolved.members.find((m) => m.user.id === joiner.userId)?.itemUnavailable).toBe(false);
    // Same share (40): the confirmed payment stands and no share_changed is posted
    expect(resolved.members.find((m) => m.user.id === joiner.userId)?.payment.status).toBe(
      'confirmed',
    );
    expect(await systemLines(groupId, host.token)).toEqual([
      { code: 'host_changed', params: { name: 'Host' } },
      { code: 'payment_confirmed', params: { name: 'Joiner' } },
      { code: 'item_unavailable', params: { name: 'Joiner' } },
      { code: 'refund_item_unavailable', params: { name: 'Joiner' } },
    ]);

    // Invalid groupId -> 400
    await auth(
      request(server).post(`/v1/groups/${new Types.ObjectId().toHexString()}/host`),
      host.token,
    ).expect(404);
    await auth(request(server).post('/v1/groups/not-an-id/host'), host.token).expect(400);
  });
});
