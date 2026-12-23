import type { INestApplication, Type } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import { type Model, Types } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { configureApp } from '../src/common/http/configure-app';
import { IDENTITY_VERIFIER } from '../src/firebase/identity-verifier';
import { GROUP_MODEL, type Group } from '../src/groups/group.schema';
import { INTENT_MODEL, type Intent } from '../src/intents/intent.schema';
import type { IntentDto } from '../src/intents/intents.dto';
import { MESSAGE_MODEL, type Message } from '../src/messages/message.schema';
import type { MessageDto, MessagePageDto } from '../src/messages/messages.dto';
import { SystemMessages } from '../src/messages/system-messages';
import { REQUEST_MODEL, type Request } from '../src/requests/request.schema';
import type { RequestAcceptedDto, RequestDto } from '../src/requests/requests.dto';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { onboard } from './support/onboard';

const ORIGIN = { lat: 28.6331, lng: 77.4465 };
const NEAR_30M = { lat: 28.6334, lng: 77.4465 };

describe('/v1/groups/:groupId/messages (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let server: App;
  let users: Model<User>;
  let intents: Model<Intent>;
  let requests: Model<Request>;
  let groups: Model<Group>;
  let messages: Model<Message>;
  let systemMessages: SystemMessages;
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
    systemMessages = app.get(SystemMessages);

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

  async function createOnboardedUser(name: string): Promise<{ token: string; userId: string }> {
    userSeq += 1;
    const uid = `msg-u-${userSeq}`;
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

  async function formGroup(): Promise<{
    groupId: string;
    alice: { token: string; userId: string };
    bob: { token: string; userId: string };
  }> {
    const alice = await createOnboardedUser('Alice');
    const bob = await createOnboardedUser('Bob');
    await postIntent(alice.token, ORIGIN);
    const bobIntent = await postIntent(bob.token, NEAR_30M);

    const sent = (
      await auth(request(server).post('/v1/requests'), alice.token)
        .send({ toIntentId: bobIntent.id })
        .expect(201)
    ).body as RequestDto;

    const accepted = (
      await auth(request(server).post(`/v1/requests/${sent.id}/accept`), bob.token).expect(200)
    ).body as RequestAcceptedDto;

    return { groupId: accepted.group.id, alice, bob };
  }

  it('sends a message (201), deduplicates on clientMessageId (200), and pages newest first', async () => {
    const { groupId, alice, bob } = await formGroup();
    const outsider = await createOnboardedUser('Outsider');
    // Page a known set: drop the system message the accept may have posted (group_created).
    await messages.deleteMany({ groupId: new Types.ObjectId(groupId) });

    // Validation checks
    await auth(request(server).post(`/v1/groups/${groupId}/messages`), alice.token)
      .send({ clientMessageId: 'short', body: 'hi' })
      .expect(400);
    await auth(request(server).post(`/v1/groups/${groupId}/messages`), alice.token)
      .send({ clientMessageId: 'cid-valid-0001', body: '   ' })
      .expect(400);

    // Non-member gets 404
    await auth(request(server).post(`/v1/groups/${groupId}/messages`), outsider.token)
      .send({ clientMessageId: 'cid-valid-0001', body: 'hello' })
      .expect(404);
    await auth(request(server).get(`/v1/groups/${groupId}/messages`), outsider.token).expect(404);

    // First send -> 201
    const first = (
      await auth(request(server).post(`/v1/groups/${groupId}/messages`), alice.token)
        .send({ clientMessageId: 'cid-valid-0001', body: '  First message  ' })
        .expect(201)
    ).body as MessageDto;
    expect(first.body).toBe('First message');
    expect(first.senderId).toBe(alice.userId);
    expect(first.type).toBe('text');
    expect(first.systemCode).toBeNull();

    // Duplicate clientMessageId -> 200 with exact same message
    const dup = (
      await auth(request(server).post(`/v1/groups/${groupId}/messages`), alice.token)
        .send({ clientMessageId: 'cid-valid-0001', body: '  First message  ' })
        .expect(200)
    ).body as MessageDto;
    expect(dup.id).toBe(first.id);

    // Second & system message for paging
    await auth(request(server).post(`/v1/groups/${groupId}/messages`), bob.token)
      .send({ clientMessageId: 'cid-valid-0002', body: 'Second message' })
      .expect(201);
    await systemMessages.post(new Types.ObjectId(groupId), 'order_placed', { name: 'Bob' });

    // Page 1 (limit=2)
    const page1 = (
      await auth(request(server).get(`/v1/groups/${groupId}/messages?limit=2`), alice.token).expect(
        200,
      )
    ).body as MessagePageDto;
    expect(page1.items).toHaveLength(2);
    expect(page1.items[0]?.type).toBe('system');
    expect(page1.items[0]?.systemCode).toBe('order_placed');
    expect(page1.items[0]?.body).toBeNull();
    expect(page1.items[0]?.params).toEqual({ name: 'Bob' });
    expect(page1.items[1]?.body).toBe('Second message');
    expect(page1.nextBefore).toBe(page1.items[1]?.id);

    // Page 2 using before cursor
    const page2 = (
      await auth(
        request(server).get(`/v1/groups/${groupId}/messages?limit=2&before=${page1.nextBefore}`),
        alice.token,
      ).expect(200)
    ).body as MessagePageDto;
    expect(page2.items).toHaveLength(1);
    expect(page2.items[0]?.id).toBe(first.id);
    expect(page2.nextBefore).toBeNull();
  });

  it('enforces 20 messages / 60s rate limit with 429 RATE_LIMITED; a retry at the limit is 200', async () => {
    const { groupId, alice } = await formGroup();

    const sent: MessageDto[] = [];
    for (let i = 0; i < 20; i++) {
      const res = await auth(request(server).post(`/v1/groups/${groupId}/messages`), alice.token)
        .send({ clientMessageId: `cid-rate-${String(i).padStart(4, '0')}`, body: `msg ${i}` })
        .expect(201);
      sent.push(res.body as MessageDto);
    }

    const throttled = await auth(
      request(server).post(`/v1/groups/${groupId}/messages`),
      alice.token,
    )
      .send({ clientMessageId: 'cid-rate-0021', body: 'msg 21' })
      .expect(429);
    expect((throttled.body as { error: { code: string } }).error.code).toBe('RATE_LIMITED');

    // An idempotent retry is not a new message: it is answered before the rate limit
    const retried = (
      await auth(request(server).post(`/v1/groups/${groupId}/messages`), alice.token)
        .send({ clientMessageId: 'cid-rate-0000', body: 'msg 0' })
        .expect(200)
    ).body as MessageDto;
    expect(retried.id).toBe(sent[0]?.id);
  });
});
