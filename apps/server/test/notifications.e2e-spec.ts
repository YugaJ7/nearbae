import type { INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { type Model, Types } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { GroupCloser } from '../src/groups/close/group-closer';
import { GROUP_MODEL, type Group } from '../src/groups/group.schema';
import { INTENT_MODEL, type Intent } from '../src/intents/intent.schema';
import type { IntentDto } from '../src/intents/intents.dto';
import { MESSAGE_MODEL, type Message } from '../src/messages/message.schema';
import type { NotificationPageDto } from '../src/notifications/inbox.dto';
import {
  chatCollapseKey,
  type InboxNotification,
  NOTIFICATION_MODEL,
} from '../src/notifications/notification.schema';
import { REQUEST_MODEL, type Request } from '../src/requests/request.schema';
import type { RequestAcceptedDto, RequestDto } from '../src/requests/requests.dto';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { onboard } from './support/onboard';
import { createTestApp } from './support/test-app';

const ORIGIN = { lat: 28.6331, lng: 77.4465 };
const NEAR_30M = { lat: 28.6334, lng: 77.4465 };

interface TestUser {
  readonly token: string;
  readonly id: Types.ObjectId;
}

describe('/v1/notifications (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let server: App;
  let users: Model<User>;
  let intents: Model<Intent>;
  let requests: Model<Request>;
  let groups: Model<Group>;
  let rows: Model<InboxNotification>;
  let userSeq = 0;

  beforeAll(async () => {
    app = await createTestApp(identity);
    server = app.getHttpServer() as App;
    users = app.get<Model<User>>(getModelToken(USER_MODEL));
    intents = app.get<Model<Intent>>(getModelToken(INTENT_MODEL));
    requests = app.get<Model<Request>>(getModelToken(REQUEST_MODEL));
    groups = app.get<Model<Group>>(getModelToken(GROUP_MODEL));
    rows = app.get<Model<InboxNotification>>(getModelToken(NOTIFICATION_MODEL));
    await Promise.all([
      users.syncIndexes(),
      intents.syncIndexes(),
      requests.syncIndexes(),
      groups.syncIndexes(),
      rows.syncIndexes(),
    ]);
  });

  beforeEach(async () => {
    await Promise.all([
      rows.deleteMany({}),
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

  async function createUser(name: string): Promise<TestUser> {
    userSeq += 1;
    const uid = `inbox-u-${userSeq}`;
    const token = identity.idToken(uid, { email: `${uid}@example.com`, emailVerified: true });
    await auth(request(server).post('/v1/auth/session'), token).expect(201);
    await onboard(server, token, name);
    const doc = await users.findOne({ firebaseUid: uid }).lean<User>().orFail().exec();
    return { token, id: doc._id };
  }

  async function inboxOf(user: TestUser, query = ''): Promise<NotificationPageDto> {
    const res = await auth(request(server).get(`/v1/notifications${query}`), user.token).expect(
      200,
    );
    return res.body as NotificationPageDto;
  }

  function markRead(user: TestUser, body: object): request.Test {
    return auth(request(server).post('/v1/notifications/read'), user.token).send(body);
  }

  async function postIntent(
    user: TestUser,
    location: { readonly lat: number; readonly lng: number },
  ): Promise<IntentDto> {
    const res = await auth(request(server).post('/v1/intents'), user.token)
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

  async function sendRequest(from: TestUser, to: TestUser): Promise<RequestDto> {
    await postIntent(from, ORIGIN);
    const target = await postIntent(to, NEAR_30M);
    const res = await auth(request(server).post('/v1/requests'), from.token)
      .send({ toIntentId: target.id })
      .expect(201);
    return res.body as RequestDto;
  }

  async function formGroup(alice: TestUser, bob: TestUser): Promise<string> {
    const sent = await sendRequest(alice, bob);
    const res = await auth(request(server).post(`/v1/requests/${sent.id}/accept`), bob.token)
      .send()
      .expect(200);
    return (res.body as RequestAcceptedDto).group.id;
  }

  /** `count` rows, the newest last; two of them share a timestamp to exercise the cursor. */
  async function seedRows(user: TestUser, count: number): Promise<string[]> {
    const start = Date.now() - 60_000;
    const docs = Array.from({ length: count }, (_, i) => ({
      _id: new Types.ObjectId(),
      userId: user.id,
      type: 'order_placed' as const,
      category: 'order_updates' as const,
      title: 'Nearbae',
      body: `Row ${i}`,
      data: { route: '/' },
      readAt: null,
      createdAt: new Date(start + (i === 1 ? 0 : i) * 1000),
    }));
    await rows.insertMany(docs);
    return docs.map((doc) => doc._id.toHexString());
  }

  it('needs a signed-in user; the inbox is readable before onboarding', async () => {
    await request(server)
      .get('/v1/notifications')
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .expect(401);
    const token = identity.idToken('inbox-new', {
      email: 'inbox-new@example.com',
      emailVerified: true,
    });
    await auth(request(server).post('/v1/auth/session'), token).expect(201);
    const res = await auth(request(server).get('/v1/notifications'), token).expect(200);
    expect(res.body).toEqual({ items: [], nextBefore: null, unreadCount: 0 });
  });

  it('stores a request notification for the receiver only, with its deep link', async () => {
    const alice = await createUser('Alice');
    const bob = await createUser('Bob');
    const sent = await sendRequest(alice, bob);

    const page = await inboxOf(bob);
    const row = page.items.find((item) => item.type === 'request_incoming');

    expect(row).toMatchObject({
      category: 'requests',
      readAt: null,
      data: { route: `/requests/incoming/${sent.id}`, requestId: sent.id },
    });
    const aliceTypes = (await inboxOf(alice)).items.map((item) => item.type);
    expect(aliceTypes).not.toContain('request_incoming');
  });

  it('still stores the row when the category is muted', async () => {
    const alice = await createUser('Alice');
    const bob = await createUser('Bob');
    await users.updateOne({ _id: bob.id }, { $set: { 'settings.notifications.requests': false } });

    await sendRequest(alice, bob);

    const types = (await inboxOf(bob)).items.map((item) => item.type);
    expect(types).toContain('request_incoming');
  });

  it('pages newest first without gaps or repeats', async () => {
    const user = await createUser('Pager');
    const ids = await seedRows(user, 5);

    const seen: string[] = [];
    let cursor: string | null = null;
    do {
      const query: string = cursor === null ? '?limit=2' : `?limit=2&before=${cursor}`;
      const page = await inboxOf(user, query);
      expect(page.unreadCount).toBe(5);
      seen.push(...page.items.map((item) => item.id));
      cursor = page.nextBefore;
    } while (cursor !== null);

    expect(seen).toHaveLength(5);
    expect(new Set(seen)).toEqual(new Set(ids));
    expect(seen.slice(0, 3)).toEqual([ids[4], ids[3], ids[2]]);
  });

  it('rejects a malformed cursor, limit and read request', async () => {
    const user = await createUser('Strict');
    for (const query of ['?before=nope', '?limit=0', '?limit=51', '?unknown=1']) {
      await auth(request(server).get(`/v1/notifications${query}`), user.token).expect(400);
    }
    const id = new Types.ObjectId().toHexString();
    for (const body of [
      {},
      { all: false },
      { ids: [] },
      { ids: ['x'] },
      { ids: [id], all: true },
    ]) {
      await markRead(user, body).expect(400);
    }
  });

  it("marks only the caller's rows read, by id and all at once", async () => {
    const mine = await createUser('Mine');
    const other = await createUser('Other');
    const [first = ''] = await seedRows(mine, 3);
    const [theirs = ''] = await seedRows(other, 2);

    await markRead(mine, { ids: [first, theirs] }).expect(204);
    expect((await inboxOf(mine)).unreadCount).toBe(2);
    expect((await inboxOf(other)).unreadCount).toBe(2);

    await markRead(mine, { all: true }).expect(204);
    const page = await inboxOf(mine);
    expect(page.unreadCount).toBe(0);
    expect(page.items.every((item) => item.readAt !== null)).toBe(true);
    expect((await inboxOf(other)).unreadCount).toBe(2);
  });

  it('keeps one chat row per group, unread again on a new message, gone after the close', async () => {
    const alice = await createUser('Alice');
    const bob = await createUser('Bob');
    const groupId = await formGroup(alice, bob);
    const collapseKey = chatCollapseKey(new Types.ObjectId(groupId));
    const say = (n: number): request.Test =>
      auth(request(server).post(`/v1/groups/${groupId}/messages`), alice.token)
        .send({ clientMessageId: `cid-inbox-000${n}`, body: `Message ${n}` })
        .expect(201);

    await say(1);
    await markRead(bob, { all: true }).expect(204);
    await say(2);

    const chatRows = (await inboxOf(bob)).items.filter((item) => item.type === 'message');
    expect(chatRows).toHaveLength(1);
    expect(chatRows[0]).toMatchObject({
      body: 'Alice: Message 2',
      readAt: null,
      data: { route: `/groups/${groupId}`, groupId },
    });

    // Two first messages at once still end up in one row (unique collapse key).
    await rows.deleteMany({ collapseKey });
    await Promise.all([say(3), say(4)]);
    expect(await rows.countDocuments({ collapseKey })).toBe(1);

    await app.get(GroupCloser).close(new Types.ObjectId(groupId), 'host_left', {});
    expect(await rows.countDocuments({ collapseKey })).toBe(0);
  });

  it('sweeps chat written while the group was closing', async () => {
    const alice = await createUser('Alice');
    const bob = await createUser('Bob');
    const groupId = new Types.ObjectId(await formGroup(alice, bob));
    const collapseKey = chatCollapseKey(groupId);
    const messages = app.get<Model<Message>>(getModelToken(MESSAGE_MODEL));

    // The requests are deleted after the chat, still inside the transaction.
    const deleteRequests = requests.deleteMany.bind(requests);
    let lateRows = 0;
    const spy = jest.spyOn(requests, 'deleteMany').mockImplementation(((
      ...args: Parameters<typeof deleteRequests>
    ) => {
      const query = deleteRequests(...args);
      const exec = query.exec.bind(query);
      query.exec = async () => {
        await messages.create({
          groupId,
          senderId: alice.id,
          clientMessageId: 'cid-late-0001',
          type: 'text',
          body: 'Too late',
        });
        await rows.create({
          userId: bob.id,
          type: 'message',
          category: 'messages',
          title: 'Nearbae',
          body: 'Alice: Too late',
          data: { route: `/groups/${groupId.toHexString()}` },
          collapseKey,
          readAt: null,
          createdAt: new Date(),
        });
        lateRows = await rows.countDocuments({ collapseKey });
        return exec();
      };
      return query;
    }) as typeof requests.deleteMany);
    try {
      await app.get(GroupCloser).close(groupId, 'host_left', {});
    } finally {
      spy.mockRestore();
    }

    expect(lateRows).toBe(1);
    expect(await rows.countDocuments({ collapseKey })).toBe(0);
    expect(await messages.countDocuments({ groupId })).toBe(0);
  });
});
