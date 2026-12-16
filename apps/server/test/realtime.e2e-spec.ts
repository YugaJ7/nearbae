import { type INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import type { Server } from 'node:http';
import type { AddressInfo } from 'node:net';
import type { Model } from 'mongoose';
import { io, type Socket } from 'socket.io-client';
import request from 'supertest';
import type { App } from 'supertest/types';

import type { VerifiedIdentity, VerifyIdTokenOptions } from '../src/firebase/identity-verifier';
import { INTENT_MODEL, type Intent } from '../src/intents/intent.schema';
import type { IntentDto } from '../src/intents/intents.dto';
import { RealtimeEmitter } from '../src/realtime/realtime-emitter';
import type {
  NearbyChangedPayload,
  RtEnvelope,
  SessionRevokedPayload,
} from '../src/realtime/realtime.types';
import { USER_MODEL, type User } from '../src/users/user.schema';
import {
  FAKE_APP_CHECK_TOKEN,
  type FakeIdTokenClaims,
  FakeIdentityVerifier,
} from './support/fake-identity-verifier';
import { createTestApp } from './support/test-app';
import { onboard } from './support/onboard';

class ExpiringFakeIdentityVerifier extends FakeIdentityVerifier {
  private readonly expirations = new Map<string, Date>();

  idTokenWithExp(uid: string, expiresAt: Date, claims: FakeIdTokenClaims = {}): string {
    const token = this.idToken(uid, claims);
    this.expirations.set(token, expiresAt);
    return token;
  }

  override async verifyIdToken(
    token: string,
    options: VerifyIdTokenOptions,
  ): Promise<VerifiedIdentity> {
    const identity = await super.verifyIdToken(token, options);
    const expiresAt = this.expirations.get(token);
    return expiresAt === undefined ? identity : { ...identity, expiresAt };
  }
}

function connectSocket(baseUrl: string, auth: Record<string, unknown>): Socket {
  return io(`${baseUrl}/v1`, {
    transports: ['websocket'],
    reconnection: false,
    autoConnect: true,
    auth,
  });
}

function waitForConnect(socket: Socket): Promise<void> {
  return new Promise((resolve, reject) => {
    socket.once('connect', () => {
      resolve();
    });
    socket.once('connect_error', (err) => {
      reject(err);
    });
  });
}

function waitForConnectError(socket: Socket): Promise<Error & { data?: { code?: string } }> {
  return new Promise((resolve, reject) => {
    socket.once('connect_error', (err: Error & { data?: { code?: string } }) => {
      resolve(err);
    });
    socket.once('connect', () => {
      reject(new Error('Expected connect_error, but socket connected'));
    });
  });
}

function waitForEvent<T>(socket: Socket, event: string, timeoutMs = 4_000): Promise<T> {
  return new Promise((resolve, reject) => {
    const timer = setTimeout(() => {
      reject(new Error(`Timed out waiting for event "${event}" after ${timeoutMs} ms`));
    }, timeoutMs);
    socket.once(event, (payload: T) => {
      clearTimeout(timer);
      resolve(payload);
    });
  });
}

function waitForDisconnect(socket: Socket, timeoutMs = 4_000): Promise<string> {
  return new Promise((resolve, reject) => {
    if (socket.disconnected) {
      resolve('already_disconnected');
      return;
    }
    const timer = setTimeout(() => {
      reject(new Error(`Timed out waiting for disconnect after ${timeoutMs} ms`));
    }, timeoutMs);
    socket.once('disconnect', (reason) => {
      clearTimeout(timer);
      resolve(reason);
    });
  });
}

describe('Realtime gateway (e2e)', () => {
  const identity = new ExpiringFakeIdentityVerifier();
  let app: INestApplication;
  let httpServer: App;
  let baseUrl: string;
  let users: Model<User>;
  let intents: Model<Intent>;
  let emitter: RealtimeEmitter;
  const openSockets: Socket[] = [];

  function track(socket: Socket): Socket {
    openSockets.push(socket);
    return socket;
  }

  function authHeader(req: request.Test, token: string): request.Test {
    return req
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN);
  }

  async function createUser(uid: string): Promise<{ token: string; userId: string }> {
    const token = identity.idToken(uid, { email: `${uid}@example.com`, emailVerified: true });
    const res = await authHeader(request(httpServer).post('/v1/auth/session'), token).expect(201);
    const body = res.body as { user: { id: string } };
    await onboard(httpServer, token);
    return { token, userId: body.user.id };
  }

  beforeAll(async () => {
    app = await createTestApp(identity);
    await app.listen(0);
    httpServer = app.getHttpServer() as App;
    const address = (app.getHttpServer() as Server).address() as AddressInfo;
    baseUrl = `http://127.0.0.1:${address.port}`;
    users = app.get<Model<User>>(getModelToken(USER_MODEL));
    intents = app.get<Model<Intent>>(getModelToken(INTENT_MODEL));
    emitter = app.get(RealtimeEmitter);
    await intents.syncIndexes();
  });

  afterEach(async () => {
    for (const s of openSockets) {
      s.disconnect();
    }
    openSockets.length = 0;
    await intents.deleteMany({});
    await users.deleteMany({});
  });

  afterAll(async () => {
    await app.close();
  });

  it('1. rejects missing token with connect_error UNAUTHENTICATED', async () => {
    const socket = track(connectSocket(baseUrl, {}));
    const err = await waitForConnectError(socket);
    expect(err.data?.code).toBe('UNAUTHENTICATED');
  });

  it('2. rejects suspended user with connect_error ACCOUNT_SUSPENDED', async () => {
    const { token, userId } = await createUser('rt-suspended');
    await users.updateOne({ _id: userId }, { $set: { status: 'suspended' } });

    const socket = track(connectSocket(baseUrl, { token, appCheck: FAKE_APP_CHECK_TOKEN }));
    const err = await waitForConnectError(socket);
    expect(err.data?.code).toBe('ACCOUNT_SUSPENDED');
  });

  it('3. connects valid user and joins room user:{id}', async () => {
    const { token, userId } = await createUser('rt-valid');
    const socket = track(connectSocket(baseUrl, { token, appCheck: FAKE_APP_CHECK_TOKEN }));
    await waitForConnect(socket);

    const receivedPromise = waitForEvent<RtEnvelope<{ op: string }>>(socket, 'intent.updated');
    emitter.emitToUser(userId, 'intent.updated', {
      op: 'renewed',
      intentId: 'test-intent',
      status: 'active',
      expiresAt: new Date().toISOString(),
    });
    const envelope = await receivedPromise;
    expect(envelope.v).toBe(1);
    expect(typeof envelope.eventId).toBe('string');
    expect(envelope.data.op).toBe('renewed');
  });

  it('4 & 5. nearby.changed added within 2s for ~30m viewer and nothing for ~300m viewer', async () => {
    const userA = await createUser('rt-user-a');
    const userB = await createUser('rt-user-b');
    const userC = await createUser('rt-user-c');

    // User B (~30 m from A) and User C (~300 m from A with radiusM 50) post active intents first.
    await authHeader(request(httpServer).post('/v1/intents'), userB.token)
      .send({
        mode: 'need_item',
        platform: 'blinkit',
        itemName: 'Bread',
        amountInr: 45,
        radiusM: 100,
        location: { lat: 28.63325, lng: 77.44655 },
      })
      .expect(201);

    await authHeader(request(httpServer).post('/v1/intents'), userC.token)
      .send({
        mode: 'need_item',
        platform: 'blinkit',
        itemName: 'Eggs',
        amountInr: 70,
        radiusM: 50,
        location: { lat: 28.6358, lng: 77.44655 },
      })
      .expect(201);

    const socketB = track(
      connectSocket(baseUrl, { token: userB.token, appCheck: FAKE_APP_CHECK_TOKEN }),
    );
    const socketC = track(
      connectSocket(baseUrl, { token: userC.token, appCheck: FAKE_APP_CHECK_TOKEN }),
    );
    await Promise.all([waitForConnect(socketB), waitForConnect(socketC)]);

    const cEvents: unknown[] = [];
    socketC.on('nearby.changed', (payload: unknown) => cEvents.push(payload));

    const bAddedPromise = waitForEvent<RtEnvelope<NearbyChangedPayload>>(
      socketB,
      'nearby.changed',
      2_000,
    );

    const createRes = await authHeader(request(httpServer).post('/v1/intents'), userA.token)
      .send({
        mode: 'ordering',
        platform: 'blinkit',
        itemName: 'Maggi',
        amountInr: 60,
        radiusM: 100,
        location: { lat: 28.633, lng: 77.44655 },
      })
      .expect(201);
    const createdIntent = createRes.body as IntentDto;

    // 4. B receives nearby.changed op: 'added' within ~2.5s
    const addedEnvelope = await bAddedPromise;
    expect(addedEnvelope.data.op).toBe('added');
    if (addedEnvelope.data.op === 'added') {
      expect(addedEnvelope.data.intentId).toBe(createdIntent.id);
      expect(addedEnvelope.data.person.itemName).toBe('Maggi');
    }

    // 5. C (~300m away, radius 50) receives nothing
    await new Promise((resolve) => setTimeout(resolve, 2_500));
    expect(cEvents).toHaveLength(0);
  }, 15_000);

  it('6. A stops the intent -> B receives nearby.changed op: removed', async () => {
    const userA = await createUser('rt-stop-a');
    const userB = await createUser('rt-stop-b');

    await authHeader(request(httpServer).post('/v1/intents'), userB.token)
      .send({
        mode: 'need_item',
        platform: 'blinkit',
        itemName: 'Bread',
        amountInr: 45,
        radiusM: 100,
        location: { lat: 28.63325, lng: 77.44655 },
      })
      .expect(201);

    const createRes = await authHeader(request(httpServer).post('/v1/intents'), userA.token)
      .send({
        mode: 'ordering',
        platform: 'blinkit',
        itemName: 'Maggi',
        amountInr: 60,
        radiusM: 100,
        location: { lat: 28.633, lng: 77.44655 },
      })
      .expect(201);
    const createdIntent = createRes.body as IntentDto;

    const socketB = track(
      connectSocket(baseUrl, { token: userB.token, appCheck: FAKE_APP_CHECK_TOKEN }),
    );
    await waitForConnect(socketB);

    const bRemovedPromise = waitForEvent<RtEnvelope<NearbyChangedPayload>>(
      socketB,
      'nearby.changed',
      3_500,
    );
    await authHeader(
      request(httpServer).delete(`/v1/intents/${createdIntent.id}`),
      userA.token,
    ).expect(204);

    const removedEnvelope = await bRemovedPromise;
    expect(removedEnvelope.data).toEqual({ op: 'removed', intentId: createdIntent.id });
  }, 15_000);

  it('7. emits session.revoked {reason: token_expired} and disconnects when token expires', async () => {
    const uid = 'rt-expiring';
    await createUser(uid);
    const expToken = identity.idTokenWithExp(uid, new Date(Date.now() + 1_000), {
      email: `${uid}@example.com`,
      emailVerified: true,
    });

    const socket = track(
      connectSocket(baseUrl, { token: expToken, appCheck: FAKE_APP_CHECK_TOKEN }),
    );
    const revokedPromise = waitForEvent<RtEnvelope<SessionRevokedPayload>>(
      socket,
      'session.revoked',
      4_000,
    );
    const disconnectPromise = waitForDisconnect(socket, 4_000);
    await waitForConnect(socket);

    const revoked = await revokedPromise;
    expect(revoked.data).toEqual({ reason: 'token_expired' });
    await disconnectPromise;
  });

  it('8. evicts oldest socket on 4th connection with session.revoked {reason: replaced}', async () => {
    const { token } = await createUser('rt-evict');

    const s1 = track(connectSocket(baseUrl, { token, appCheck: FAKE_APP_CHECK_TOKEN }));
    await waitForConnect(s1);
    const s2 = track(connectSocket(baseUrl, { token, appCheck: FAKE_APP_CHECK_TOKEN }));
    await waitForConnect(s2);
    const s3 = track(connectSocket(baseUrl, { token, appCheck: FAKE_APP_CHECK_TOKEN }));
    await waitForConnect(s3);

    const revokedPromise = waitForEvent<RtEnvelope<SessionRevokedPayload>>(
      s1,
      'session.revoked',
      4_000,
    );
    const disconnectPromise = waitForDisconnect(s1, 4_000);

    const s4 = track(connectSocket(baseUrl, { token, appCheck: FAKE_APP_CHECK_TOKEN }));
    await waitForConnect(s4);

    const revoked = await revokedPromise;
    expect(revoked.data).toEqual({ reason: 'replaced' });
    await disconnectPromise;
  });
});
