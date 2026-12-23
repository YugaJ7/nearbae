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

function memberOf(group: GroupDto, userId: string): GroupDto['members'][number] | undefined {
  return group.members.find((m) => m.user.id === userId);
}

describe('/v1/groups payments (e2e)', () => {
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
    const uid = `gp-u-${userSeq}`;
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

  async function storedJoiner(groupId: string, userId: string) {
    const doc = await groups.findById(groupId).lean<Group>().exec();
    const member = doc?.members.find((m) => m.userId.equals(new Types.ObjectId(userId)));
    return { version: doc?.version, lastRemindedAt: member?.payment.lastRemindedAt ?? null };
  }

  async function createHostedGroup(hostUpiId?: string) {
    const joiner = await createOnboardedUser('Joiner');
    const host = await createOnboardedUser('Host', hostUpiId);
    await postIntent(joiner.token, ORIGIN);
    const hostIntent = await postIntent(host.token, NEAR_30M);

    const sent = (
      await auth(request(server).post('/v1/requests'), joiner.token)
        .send({ toIntentId: hostIntent.id })
        .expect(201)
    ).body as RequestDto;

    const accepted = (
      await auth(request(server).post(`/v1/requests/${sent.id}/accept`), host.token).expect(200)
    ).body as RequestAcceptedDto;

    await auth(request(server).post(`/v1/groups/${accepted.group.id}/host`), host.token).expect(
      200,
    );

    return { groupId: accepted.group.id, host, joiner, hostIntentId: hostIntent.id };
  }

  it('enforces SHARE_REQUIRED, HOST_HAS_NO_UPI, and body validation', async () => {
    const { groupId, joiner } = await createHostedGroup();

    // Validation: UPI without status: sent -> 400
    await auth(request(server).post(`/v1/groups/${groupId}/members/me/payment`), joiner.token)
      .send({ method: 'upi' })
      .expect(400);
    // Validation: cash with status: sent -> 400
    await auth(request(server).post(`/v1/groups/${groupId}/members/me/payment`), joiner.token)
      .send({ method: 'cash', status: 'sent' })
      .expect(400);

    // SHARE_REQUIRED when shareInr === 0
    const noShare = await auth(
      request(server).post(`/v1/groups/${groupId}/members/me/payment`),
      joiner.token,
    )
      .send({ method: 'cash' })
      .expect(409);
    expect((noShare.body as { error: { code: string } }).error.code).toBe('SHARE_REQUIRED');

    // Add item with amountInr -> shareInr = 50
    await auth(request(server).put(`/v1/groups/${groupId}/members/me/items`), joiner.token)
      .send({ items: [{ name: 'Curd', quantity: 1, amountInr: 50 }] })
      .expect(200);

    // HOST_HAS_NO_UPI on UPI payment when host has no upiId
    const noUpi = await auth(
      request(server).post(`/v1/groups/${groupId}/members/me/payment`),
      joiner.token,
    )
      .send({ method: 'upi', status: 'sent' })
      .expect(409);
    expect((noUpi.body as { error: { code: string } }).error.code).toBe('HOST_HAS_NO_UPI');

    // Cash payment succeeds
    const cashRes = (
      await auth(request(server).post(`/v1/groups/${groupId}/members/me/payment`), joiner.token)
        .send({ method: 'cash' })
        .expect(200)
    ).body as GroupDto;
    expect(cashRes.members.find((m) => m.user.id === joiner.userId)?.payment.status).toBe(
      'cash_proposed',
    );
  });

  it('enforces HOST_CHANGE_LOCKED, PAYMENTS_NOT_SETTLED, joiner cannot confirm, remind throttle, and share-change reset', async () => {
    const { groupId, host, joiner } = await createHostedGroup('host@oksbi');

    await auth(request(server).put(`/v1/groups/${groupId}/members/me/items`), joiner.token)
      .send({ items: [{ name: 'Paneer', quantity: 1, amountInr: 90 }] })
      .expect(200);

    // Remind in pending -> 204 (only lastRemindedAt is written, no version bump),
    // immediate second remind -> 429 REMIND_TOO_SOON
    const beforeRemind = await storedJoiner(groupId, joiner.userId);
    await auth(
      request(server).post(`/v1/groups/${groupId}/members/${joiner.userId}/payment/remind`),
      host.token,
    ).expect(204);
    const afterRemind = await storedJoiner(groupId, joiner.userId);
    expect(beforeRemind.lastRemindedAt).toBeNull();
    expect(afterRemind.lastRemindedAt).toBeInstanceOf(Date);
    expect(afterRemind.version).toBe(beforeRemind.version);
    const tooSoon = await auth(
      request(server).post(`/v1/groups/${groupId}/members/${joiner.userId}/payment/remind`),
      host.token,
    ).expect(429);
    expect((tooSoon.body as { error: { code: string } }).error.code).toBe('REMIND_TOO_SOON');

    // PAYMENTS_NOT_SETTLED before payment confirmed
    const unsettled = await auth(
      request(server).post(`/v1/groups/${groupId}/order-placed`),
      host.token,
    ).expect(409);
    expect((unsettled.body as { error: { code: string } }).error.code).toBe('PAYMENTS_NOT_SETTLED');

    // Joiner marks UPI sent -> HOST_CHANGE_LOCKED
    await auth(request(server).post(`/v1/groups/${groupId}/members/me/payment`), joiner.token)
      .send({ method: 'upi', status: 'sent' })
      .expect(200);

    const locked = await auth(
      request(server).post(`/v1/groups/${groupId}/host`),
      joiner.token,
    ).expect(409);
    expect((locked.body as { error: { code: string } }).error.code).toBe('HOST_CHANGE_LOCKED');

    // Joiner cannot confirm or reject
    const joinerConfirm = await auth(
      request(server).post(`/v1/groups/${groupId}/members/${joiner.userId}/payment/confirm`),
      joiner.token,
    ).expect(403);
    expect((joinerConfirm.body as { error: { code: string } }).error.code).toBe('NOT_HOST');

    // Host rejects -> pending, joiner re-sends -> host confirms -> confirmed
    const rejected = (
      await auth(
        request(server).post(`/v1/groups/${groupId}/members/${joiner.userId}/payment/reject`),
        host.token,
      ).expect(200)
    ).body as GroupDto;
    expect(rejected.members.find((m) => m.user.id === joiner.userId)?.payment.status).toBe(
      'pending',
    );

    await auth(request(server).post(`/v1/groups/${groupId}/members/me/payment`), joiner.token)
      .send({ method: 'upi', status: 'sent' })
      .expect(200);
    const confirmed = (
      await auth(
        request(server).post(`/v1/groups/${groupId}/members/${joiner.userId}/payment/confirm`),
        host.token,
      ).expect(200)
    ).body as GroupDto;
    expect(confirmed.members.find((m) => m.user.id === joiner.userId)?.payment.status).toBe(
      'confirmed',
    );

    // Changing shareInr after confirmation resets payment to pending
    const shareChanged = (
      await auth(request(server).put(`/v1/groups/${groupId}/members/me/items`), joiner.token)
        .send({ items: [{ name: 'Paneer', quantity: 2, amountInr: 180 }] })
        .expect(200)
    ).body as GroupDto;
    expect(shareChanged.members.find((m) => m.user.id === joiner.userId)?.payment.status).toBe(
      'pending',
    );

    // The member writes above kept the reminder throttle (no whole-array rewrite)
    expect((await storedJoiner(groupId, joiner.userId)).lastRemindedAt).toEqual(
      afterRemind.lastRemindedAt,
    );

    // Reminders, sends and rejects post nothing; the confirm and the share reset do
    expect(await systemLines(groupId, joiner.token)).toEqual([
      { code: 'host_changed', params: { name: 'Host' } },
      { code: 'payment_confirmed', params: { name: 'Joiner' } },
      { code: 'share_changed', params: { name: 'Joiner' } },
    ]);
  });

  it('a new host voids cash proposed to the previous host and becomes not_applicable', async () => {
    const { groupId, host, joiner, hostIntentId } = await createHostedGroup('host@oksbi');
    const third = await createOnboardedUser('Third Person', 'third@okaxis');
    await postIntent(third.token, NEAR_30M);
    const pending = (
      await auth(request(server).post('/v1/requests'), third.token)
        .send({ toIntentId: hostIntentId })
        .expect(201)
    ).body as RequestDto;
    await auth(request(server).post(`/v1/requests/${pending.id}/accept`), host.token).expect(200);

    // The joiner proposes cash to the current host (cash proposed does not lock the host)
    await auth(request(server).put(`/v1/groups/${groupId}/members/me/items`), joiner.token)
      .send({ items: [{ name: 'Eggs', quantity: 1, amountInr: 60 }] })
      .expect(200);
    const proposed = (
      await auth(request(server).post(`/v1/groups/${groupId}/members/me/payment`), joiner.token)
        .send({ method: 'cash' })
        .expect(200)
    ).body as GroupDto;
    expect(memberOf(proposed, joiner.userId)?.payment.status).toBe('cash_proposed');

    const hosted = (
      await auth(request(server).post(`/v1/groups/${groupId}/host`), third.token).expect(200)
    ).body as GroupDto;
    expect(hosted.hostId).toBe(third.userId);
    expect(hosted.hostUpiId).toBe('third@okaxis');
    expect(memberOf(hosted, third.userId)?.role).toBe('host');
    expect(memberOf(hosted, third.userId)?.payment.status).toBe('not_applicable');
    expect(memberOf(hosted, host.userId)?.role).toBe('joiner');
    expect(memberOf(hosted, host.userId)?.payment.status).toBe('pending');
    expect(memberOf(hosted, joiner.userId)?.payment).toMatchObject({
      status: 'pending',
      method: null,
    });

    const hostLines = (await systemLines(groupId, third.token)).filter(
      (line) => line.code === 'host_changed',
    );
    expect(hostLines).toEqual([
      { code: 'host_changed', params: { name: 'Host' } },
      { code: 'host_changed', params: { name: 'Third' } },
    ]);
  });
});
