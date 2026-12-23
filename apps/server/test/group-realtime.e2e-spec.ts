import { type INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import type { Server } from 'node:http';
import type { AddressInfo } from 'node:net';
import { type Model, Types } from 'mongoose';
import { io, type Socket } from 'socket.io-client';
import request from 'supertest';
import type { App } from 'supertest/types';

import { GROUP_EVENTS, type GroupEventsPort } from '../src/groups/events/group-events.port';
import { GROUP_MODEL, type Group } from '../src/groups/group.schema';
import { INTENT_MODEL, type Intent } from '../src/intents/intent.schema';
import type { IntentDto } from '../src/intents/intents.dto';
import { MESSAGE_MODEL, type Message } from '../src/messages/message.schema';
import type { RtEnvelope } from '../src/realtime/realtime.types';
import { REQUEST_MODEL, type Request } from '../src/requests/request.schema';
import type { RequestAcceptedDto, RequestDto } from '../src/requests/requests.dto';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { onboard } from './support/onboard';
import { createTestApp } from './support/test-app';

const ORIGIN = { lat: 28.6331, lng: 77.4465 };
const NEAR_30M = { lat: 28.6334, lng: 77.4465 };

interface GroupUpdatedEnvelopeData {
  readonly groupId: string;
  readonly version: number;
  readonly change: {
    readonly kind: string;
    readonly actorId: string | null;
    readonly subjectUserId: string | null;
  };
  readonly group: { readonly id: string };
}

function connectSocket(baseUrl: string, token: string): Socket {
  return io(`${baseUrl}/v1`, {
    transports: ['websocket'],
    reconnection: false,
    autoConnect: true,
    auth: { token, appCheck: FAKE_APP_CHECK_TOKEN },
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

function expectNoEvent(socket: Socket, event: string, waitMs = 300): Promise<void> {
  return new Promise((resolve, reject) => {
    const onEvent = () => {
      clearTimeout(timer);
      reject(new Error(`Expected no "${event}" event, but received one`));
    };
    const timer = setTimeout(() => {
      socket.off(event, onEvent);
      resolve();
    }, waitMs);
    socket.once(event, onEvent);
  });
}

describe('Group realtime rooms (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let httpServer: App;
  let baseUrl: string;
  let users: Model<User>;
  let intents: Model<Intent>;
  let requests: Model<Request>;
  let groups: Model<Group>;
  let messages: Model<Message>;
  let groupEvents: GroupEventsPort;
  const openSockets: Socket[] = [];
  let userSeq = 0;

  function track(socket: Socket): Socket {
    openSockets.push(socket);
    return socket;
  }

  function authHeader(req: request.Test, token: string): request.Test {
    return req
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN);
  }

  async function createUser(name: string): Promise<{ token: string; userId: string }> {
    userSeq += 1;
    const uid = `grt-u-${userSeq}`;
    const token = identity.idToken(uid, { email: `${uid}@example.com`, emailVerified: true });
    const res = await authHeader(request(httpServer).post('/v1/auth/session'), token).expect(201);
    const body = res.body as { user: { id: string } };
    await onboard(httpServer, token, name);
    return { token, userId: body.user.id };
  }

  async function postIntent(
    token: string,
    location: { readonly lat: number; readonly lng: number },
  ): Promise<IntentDto> {
    const res = await authHeader(request(httpServer).post('/v1/intents'), token)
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

  beforeAll(async () => {
    app = await createTestApp(identity);
    await app.listen(0);
    httpServer = app.getHttpServer() as App;
    const address = (app.getHttpServer() as Server).address() as AddressInfo;
    baseUrl = `http://127.0.0.1:${address.port}`;
    users = app.get<Model<User>>(getModelToken(USER_MODEL));
    intents = app.get<Model<Intent>>(getModelToken(INTENT_MODEL));
    requests = app.get<Model<Request>>(getModelToken(REQUEST_MODEL));
    groups = app.get<Model<Group>>(getModelToken(GROUP_MODEL));
    messages = app.get<Model<Message>>(getModelToken(MESSAGE_MODEL));
    groupEvents = app.get<GroupEventsPort>(GROUP_EVENTS);

    await Promise.all([
      users.syncIndexes(),
      intents.syncIndexes(),
      requests.syncIndexes(),
      groups.syncIndexes(),
    ]);
  });

  afterEach(async () => {
    for (const s of openSockets) {
      s.disconnect();
    }
    openSockets.length = 0;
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

  it('delivers group.updated to members after accept and on reconnect, and never to non-members', async () => {
    const sender = await createUser('Asha');
    const receiver = await createUser('Rohan');
    const outsider = await createUser('Outsider');

    const senderSocket = track(connectSocket(baseUrl, sender.token));
    const receiverSocket = track(connectSocket(baseUrl, receiver.token));
    const outsiderSocket = track(connectSocket(baseUrl, outsider.token));
    await Promise.all([
      waitForConnect(senderSocket),
      waitForConnect(receiverSocket),
      waitForConnect(outsiderSocket),
    ]);

    await postIntent(sender.token, ORIGIN);
    const receiverIntent = await postIntent(receiver.token, NEAR_30M);

    const sent = (
      await authHeader(request(httpServer).post('/v1/requests'), sender.token)
        .send({ toIntentId: receiverIntent.id })
        .expect(201)
    ).body as RequestDto;

    // Creating the group joins both members to the room, then emits group.updated `created`.
    const senderCreated = waitForEvent<RtEnvelope<GroupUpdatedEnvelopeData>>(
      senderSocket,
      'group.updated',
    );
    const receiverCreated = waitForEvent<RtEnvelope<GroupUpdatedEnvelopeData>>(
      receiverSocket,
      'group.updated',
    );
    const outsiderCreatedGuard = expectNoEvent(outsiderSocket, 'group.updated');
    const accepted = (
      await authHeader(
        request(httpServer).post(`/v1/requests/${sent.id}/accept`),
        receiver.token,
      ).expect(200)
    ).body as RequestAcceptedDto;

    const groupId = accepted.group.id;
    const created = await Promise.all([senderCreated, receiverCreated]);
    await outsiderCreatedGuard;
    for (const payload of created) {
      expect(payload.data.groupId).toBe(groupId);
      expect(payload.data.change).toEqual({
        kind: 'created',
        actorId: receiver.userId,
        subjectUserId: null,
      });
    }
    const groupDoc = await groups.findById(groupId).lean<Group>().exec();
    expect(groupDoc).not.toBeNull();
    if (groupDoc === null) throw new Error('Expected groupDoc');

    const senderEvent = waitForEvent<RtEnvelope<GroupUpdatedEnvelopeData>>(
      senderSocket,
      'group.updated',
    );
    const receiverEvent = waitForEvent<RtEnvelope<GroupUpdatedEnvelopeData>>(
      receiverSocket,
      'group.updated',
    );
    const outsiderGuard = expectNoEvent(outsiderSocket, 'group.updated');

    await groupEvents.groupChanged(groupDoc, {
      kind: 'meeting_point',
      actorId: new Types.ObjectId(receiver.userId),
    });

    const [sPayload, rPayload] = await Promise.all([senderEvent, receiverEvent, outsiderGuard]);
    expect(sPayload.data.groupId).toBe(groupId);
    expect(sPayload.data.change.kind).toBe('meeting_point_set');
    expect(sPayload.data.group.id).toBe(groupId);
    expect(rPayload.data.groupId).toBe(groupId);

    // Reconnect: a fresh socket joins group:{id} from users.activeGroupId on handshake.
    senderSocket.disconnect();
    const reconnectedSocket = track(connectSocket(baseUrl, sender.token));
    await waitForConnect(reconnectedSocket);

    const reconnectEvent = waitForEvent<RtEnvelope<GroupUpdatedEnvelopeData>>(
      reconnectedSocket,
      'group.updated',
    );
    const outsiderGuard2 = expectNoEvent(outsiderSocket, 'group.updated');

    await groupEvents.groupChanged(groupDoc, {
      kind: 'items_changed',
      actorId: new Types.ObjectId(receiver.userId),
    });

    const reconnectedPayload = await Promise.all([reconnectEvent, outsiderGuard2]);
    expect(reconnectedPayload[0].data.change.kind).toBe('items_changed');
  });

  it('existing members get group.updated (member_joined, version + 1) when someone joins', async () => {
    const asha = await createUser('Asha');
    const rohan = await createUser('Rohan');
    const meera = await createUser('Meera Iyer');
    const outsider = await createUser('Outsider');
    const sockets = [asha, rohan, meera, outsider].map((u) =>
      track(connectSocket(baseUrl, u.token)),
    );
    await Promise.all(sockets.map((s) => waitForConnect(s)));
    const [ashaSocket, rohanSocket, meeraSocket, outsiderSocket] = sockets;
    if (!ashaSocket || !rohanSocket || !meeraSocket || !outsiderSocket) throw new Error('sockets');

    // Asha + Rohan form a hostless group by accept.
    const ashaIntent = await postIntent(asha.token, ORIGIN);
    const rohanIntent = await postIntent(rohan.token, NEAR_30M);
    const sent = (
      await authHeader(request(httpServer).post('/v1/requests'), asha.token)
        .send({ toIntentId: rohanIntent.id })
        .expect(201)
    ).body as RequestDto;
    const createdEvents = [ashaSocket, rohanSocket].map((socket) =>
      waitForEvent<RtEnvelope<GroupUpdatedEnvelopeData>>(socket, 'group.updated'),
    );
    const accepted = (
      await authHeader(
        request(httpServer).post(`/v1/requests/${sent.id}/accept`),
        rohan.token,
      ).expect(200)
    ).body as RequestAcceptedDto;
    const groupId = accepted.group.id;
    for (const payload of await Promise.all(createdEvents)) {
      expect(payload.data.change.kind).toBe('created');
    }
    const before = await groups.findById(groupId).lean<Group>().exec();
    if (before === null) throw new Error('Expected the group');

    // Meera's request to the hostless group joins immediately.
    await postIntent(meera.token, NEAR_30M);
    const ashaEvent = waitForEvent<RtEnvelope<GroupUpdatedEnvelopeData>>(
      ashaSocket,
      'group.updated',
    );
    const rohanEvent = waitForEvent<RtEnvelope<GroupUpdatedEnvelopeData>>(
      rohanSocket,
      'group.updated',
    );
    const meeraEvent = waitForEvent<RtEnvelope<GroupUpdatedEnvelopeData>>(
      meeraSocket,
      'group.updated',
    );
    const outsiderGuard = expectNoEvent(outsiderSocket, 'group.updated');
    const joined = (
      await authHeader(request(httpServer).post('/v1/requests'), meera.token)
        .send({ toIntentId: ashaIntent.id })
        .expect(201)
    ).body as RequestDto;
    expect(joined.joinedImmediately).toBe(true);

    const payloads = await Promise.all([ashaEvent, rohanEvent, meeraEvent]);
    await outsiderGuard;
    for (const payload of payloads) {
      expect(payload.data.groupId).toBe(groupId);
      expect(payload.data.version).toBe(before.version + 1);
      expect(payload.data.change).toEqual({
        kind: 'member_joined',
        actorId: meera.userId,
        subjectUserId: meera.userId,
      });
    }
    // The newcomer's sockets joined the room once: no duplicate group.updated.
    await expectNoEvent(meeraSocket, 'group.updated');

    const posted = await messages
      .find({ groupId: before._id, type: 'system' })
      .sort({ _id: 1 })
      .lean<Message[]>()
      .exec();
    expect(posted.map((m) => [m.body, m.params])).toEqual([
      ['group_created', null],
      ['member_joined', { name: 'Meera' }],
    ]);
  });
});
