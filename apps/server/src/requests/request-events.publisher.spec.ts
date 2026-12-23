import { type Model, Types } from 'mongoose';

import type { GroupEventsPort } from '../groups/events/group-events.port';
import type { Group } from '../groups/group.schema';
import { groupFixture, memberFixture } from '../groups/testing/group.fixtures';
import type { Intent } from '../intents/intent.schema';
import type { SystemMessages } from '../messages/system-messages';
import type { NearbyAuthor } from '../nearby/nearby.mapper';
import type { PushMessage } from '../notifications/push.types';
import type { NearbyFanout } from '../realtime/nearby-fanout';
import type { RealtimeEmitter } from '../realtime/realtime-emitter';
import type { User } from '../users/user.schema';
import type { Request } from './request.schema';
import type { AcceptMembership } from './request-events.port';
import { RequestEventsPublisher } from './request-events.publisher';

const CREATED: AcceptMembership = { kind: 'created' };

function makeAuthor(id: Types.ObjectId, name: string): NearbyAuthor {
  return {
    _id: id,
    name,
    avatar: { type: 'initial', value: 'blue' },
    stats: { ratingUp: 5, ratingDown: 0 } as unknown as NearbyAuthor['stats'],
  };
}

function makeRequest(overrides: Partial<Request> = {}): Request {
  const now = new Date('2026-12-16T10:00:00.000Z');
  return {
    _id: new Types.ObjectId(),
    fromUserId: new Types.ObjectId(),
    toUserId: new Types.ObjectId(),
    fromIntentId: new Types.ObjectId(),
    toIntentId: new Types.ObjectId(),
    platform: 'blinkit',
    fromCartValueInr: 120,
    fromGapInr: 79,
    distanceM: 150,
    groupId: null,
    status: 'pending',
    cancelReason: null,
    expiresAt: new Date('2026-12-16T10:01:00.000Z'),
    respondedAt: null,
    purgeAt: new Date('2026-12-17T10:01:00.000Z'),
    createdAt: now,
    updatedAt: now,
    ...overrides,
  };
}

describe('RequestEventsPublisher', () => {
  function setup(options?: { authors?: Record<string, NearbyAuthor | null> }) {
    const authors = options?.authors ?? {};
    const emitToUser = jest.fn<string, [string, string, object, string?]>(
      (_userId, _event, _data, eventId = 'generated-evt-1') => eventId,
    );
    const removePersonFor = jest.fn();
    const onIntentMatched = jest.fn().mockResolvedValue(undefined);
    const onGroupChanged = jest.fn().mockResolvedValue(undefined);
    const pushSend = jest.fn<
      Promise<{ status: 'sent'; sent: number; failed: number }>,
      [PushMessage]
    >(() => Promise.resolve({ status: 'sent', sent: 1, failed: 0 }));

    const usersModel = {
      findById: jest.fn((id: Types.ObjectId) => ({
        lean: jest.fn().mockReturnValue({
          exec: jest.fn().mockResolvedValue(authors[id.toHexString()] ?? null),
        }),
      })),
    };
    const joinGroupRoom = jest.fn();
    const groupChanged = jest.fn().mockResolvedValue(undefined);
    const postSystem = jest.fn().mockResolvedValue({});
    const publisher = new RequestEventsPublisher(
      { emitToUser, joinGroupRoom } as unknown as RealtimeEmitter,
      { removePersonFor, onIntentMatched, onGroupChanged } as unknown as NearbyFanout,
      { send: pushSend },
      usersModel as unknown as Model<User>,
      { groupChanged } as unknown as GroupEventsPort,
      { post: postSystem } as unknown as SystemMessages,
    );

    return {
      publisher,
      emitToUser,
      removePersonFor,
      onIntentMatched,
      onGroupChanged,
      pushSend,
      joinGroupRoom,
      groupChanged,
      postSystem,
    };
  }

  describe('onRequestCreated', () => {
    it('does nothing when sender is not found', async () => {
      const request = makeRequest();
      const { publisher, emitToUser, pushSend } = setup();

      await publisher.onRequestCreated(request);

      expect(emitToUser).not.toHaveBeenCalled();
      expect(pushSend).not.toHaveBeenCalled();
    });

    it('emits request.incoming and sends the together push with the exact same eventId', async () => {
      const request = makeRequest({ fromCartValueInr: 150, fromGapInr: 49 });
      const sender = makeAuthor(request.fromUserId, 'Asha Sharma');
      const { publisher, emitToUser, pushSend } = setup({
        authors: { [request.fromUserId.toHexString()]: sender },
      });

      await publisher.onRequestCreated(request);

      expect(emitToUser).toHaveBeenCalledTimes(1);
      const firstEmit = emitToUser.mock.calls[0];
      expect(firstEmit).toBeDefined();
      const [toUserId, eventName, payload, socketEventId] = firstEmit ?? [];
      expect(toUserId).toBe(request.toUserId.toHexString());
      expect(eventName).toBe('request.incoming');
      expect(payload).toMatchObject({
        requestId: request._id.toHexString(),
        platform: 'blinkit',
        fromCartValueInr: 150,
        fromGapInr: 49,
        groupId: null,
      });
      expect(payload).not.toHaveProperty('amountInr');
      expect(payload).not.toHaveProperty('fromMode');

      expect(pushSend).toHaveBeenCalledTimes(1);
      const pushArg = pushSend.mock.calls[0]?.[0];
      expect(pushArg).toBeDefined();
      expect(pushArg?.eventId).toBe(socketEventId);
      expect(pushArg?.userId).toEqual(request.toUserId);
      expect(pushArg?.type).toBe('request_incoming');
      expect(pushArg?.route).toBe(`/requests/incoming/${request._id.toHexString()}`);
      expect(pushArg?.highPriority).toBe(true);
      expect(pushArg?.ttlSeconds).toBe(60);
      expect(pushArg?.body).toBe('Asha wants to order together on Blinkit');
    });

    it('names the request platform in the together copy', async () => {
      const request = makeRequest({ platform: 'zepto' });
      const sender = makeAuthor(request.fromUserId, 'Rohan');
      const { publisher, pushSend } = setup({
        authors: { [request.fromUserId.toHexString()]: sender },
      });

      await publisher.onRequestCreated(request);

      expect(pushSend).toHaveBeenCalledWith(
        expect.objectContaining({
          body: 'Rohan wants to order together on Zepto',
        }),
      );
    });
  });

  describe('onRequestResolved', () => {
    it('on declined: emits only to sender, removes person from fanout, and pushes with same eventId', async () => {
      const request = makeRequest({ status: 'declined' });
      const receiver = makeAuthor(request.toUserId, 'Meera');
      const { publisher, emitToUser, removePersonFor, pushSend } = setup({
        authors: { [request.toUserId.toHexString()]: receiver },
      });

      await publisher.onRequestResolved(request);

      expect(emitToUser).toHaveBeenCalledTimes(1);
      expect(emitToUser).toHaveBeenCalledWith(request.fromUserId.toHexString(), 'request.updated', {
        requestId: request._id.toHexString(),
        status: 'declined',
        counterpart: { id: request.toUserId.toHexString(), name: 'Meera' },
      });
      expect(removePersonFor).toHaveBeenCalledWith(
        request.fromUserId.toHexString(),
        request.toIntentId.toHexString(),
      );
      expect(pushSend).toHaveBeenCalledWith(
        expect.objectContaining({
          userId: request.fromUserId,
          type: 'request_declined',
          route: '/nearby',
          eventId: 'generated-evt-1',
          body: "Meera couldn't take it. Still searching nearby…",
        }),
      );
    });

    it('on expired: emits to both sides, removes person, and sends request_expired push', async () => {
      const request = makeRequest({ status: 'expired' });
      const sender = makeAuthor(request.fromUserId, 'Asha');
      const receiver = makeAuthor(request.toUserId, 'Kunal');
      const { publisher, emitToUser, removePersonFor, pushSend } = setup({
        authors: {
          [request.fromUserId.toHexString()]: sender,
          [request.toUserId.toHexString()]: receiver,
        },
      });

      await publisher.onRequestResolved(request);

      expect(emitToUser).toHaveBeenCalledTimes(2);
      expect(emitToUser).toHaveBeenNthCalledWith(
        1,
        request.fromUserId.toHexString(),
        'request.updated',
        expect.objectContaining({ status: 'expired' }),
      );
      expect(emitToUser).toHaveBeenNthCalledWith(
        2,
        request.toUserId.toHexString(),
        'request.updated',
        expect.objectContaining({
          status: 'expired',
          counterpart: { id: request.fromUserId.toHexString(), name: 'Asha' },
        }),
      );
      expect(removePersonFor).toHaveBeenCalledTimes(1);
      expect(pushSend).toHaveBeenCalledWith(
        expect.objectContaining({
          type: 'request_expired',
          route: '/nearby',
          eventId: 'generated-evt-1',
        }),
      );
    });

    it('on cancelled: emits to both sides with cancelReason, skips removePersonFor and push', async () => {
      const request = makeRequest({ status: 'cancelled', cancelReason: 'sender_cancelled' });
      const { publisher, emitToUser, removePersonFor, pushSend } = setup();

      await publisher.onRequestResolved(request);

      expect(emitToUser).toHaveBeenCalledTimes(2);
      expect(emitToUser).toHaveBeenNthCalledWith(
        1,
        request.fromUserId.toHexString(),
        'request.updated',
        {
          requestId: request._id.toHexString(),
          status: 'cancelled',
          cancelReason: 'sender_cancelled',
          counterpart: { id: '', name: 'Someone' },
        },
      );
      expect(removePersonFor).not.toHaveBeenCalled();
      expect(pushSend).not.toHaveBeenCalled();
    });
  });

  describe('onRequestAccepted', () => {
    it('emits request.updated with groupId to both sides, pushes /match/{groupId}, ends intents, and resolves cancelled requests', async () => {
      const groupId = new Types.ObjectId();
      const request = makeRequest({ status: 'accepted', groupId });
      const cancelledReq = makeRequest({ status: 'cancelled', cancelReason: 'group_joined' });
      const endedIntent = { _id: new Types.ObjectId() } as unknown as Intent;
      const sender = makeAuthor(request.fromUserId, 'Asha');
      const receiver = makeAuthor(request.toUserId, 'Vikram');
      const { publisher, emitToUser, onIntentMatched, pushSend } = setup({
        authors: {
          [request.fromUserId.toHexString()]: sender,
          [request.toUserId.toHexString()]: receiver,
        },
      });

      await publisher.onRequestAccepted({
        request,
        group: { _id: groupId, members: [] } as unknown as Group,
        membership: CREATED,
        endedIntents: [endedIntent],
        cancelled: [cancelledReq],
      });

      expect(emitToUser).toHaveBeenCalledWith(
        request.fromUserId.toHexString(),
        'request.updated',
        expect.objectContaining({
          requestId: request._id.toHexString(),
          status: 'accepted',
          groupId: groupId.toHexString(),
          counterpart: { id: request.toUserId.toHexString(), name: 'Vikram' },
        }),
      );
      expect(emitToUser).toHaveBeenCalledWith(
        request.toUserId.toHexString(),
        'request.updated',
        expect.objectContaining({
          requestId: request._id.toHexString(),
          status: 'accepted',
          groupId: groupId.toHexString(),
          counterpart: { id: request.fromUserId.toHexString(), name: 'Asha' },
        }),
      );
      expect(pushSend).toHaveBeenCalledWith(
        expect.objectContaining({
          userId: request.fromUserId,
          type: 'request_accepted',
          route: `/match/${groupId.toHexString()}`,
          eventId: 'generated-evt-1',
          body: 'Match found! Chat with Vikram now',
        }),
      );
      expect(onIntentMatched).toHaveBeenCalledWith(endedIntent);
      expect(emitToUser).toHaveBeenCalledWith(
        cancelledReq.fromUserId.toHexString(),
        'request.updated',
        expect.objectContaining({
          requestId: cancelledReq._id.toHexString(),
          status: 'cancelled',
          cancelReason: 'group_joined',
        }),
      );
    });

    it('fans out the open group when no intent ended', async () => {
      const groupId = new Types.ObjectId();
      const request = makeRequest({ status: 'accepted', groupId });
      const { publisher, onGroupChanged, onIntentMatched } = setup();

      await publisher.onRequestAccepted({
        request,
        group: { _id: groupId, members: [] } as unknown as Group,
        membership: { kind: 'joined', joinerId: request.fromUserId },
        endedIntents: [],
        cancelled: [],
      });

      expect(onGroupChanged).toHaveBeenCalledWith(groupId);
      expect(onIntentMatched).not.toHaveBeenCalled();
    });

    it('immediate join: emits to requester and targeted member, pushes the member with the member event id', async () => {
      const groupId = new Types.ObjectId();
      const request = makeRequest({ status: 'accepted', groupId, joinedImmediately: true });
      const sender = makeAuthor(request.fromUserId, 'Asha');
      const member = makeAuthor(request.toUserId, 'Riya');
      const { publisher, emitToUser, pushSend } = setup({
        authors: {
          [request.fromUserId.toHexString()]: sender,
          [request.toUserId.toHexString()]: member,
        },
      });
      emitToUser.mockReturnValueOnce('evt-requester').mockReturnValueOnce('evt-member');

      await publisher.onRequestAccepted({
        request,
        group: { _id: groupId, members: [] } as unknown as Group,
        membership: { kind: 'joined', joinerId: request.fromUserId },
        endedIntents: [],
        cancelled: [],
      });

      expect(emitToUser.mock.calls.map((c) => [c[0], c[1]])).toEqual([
        [request.fromUserId.toHexString(), 'request.updated'],
        [request.toUserId.toHexString(), 'request.updated'],
      ]);
      expect(pushSend).toHaveBeenCalledTimes(1);
      expect(pushSend).toHaveBeenCalledWith(
        expect.objectContaining({
          userId: request.toUserId,
          type: 'request_accepted',
          eventId: 'evt-member',
          body: 'Match found! Chat with Asha now',
        }),
      );
    });

    it('never throws when push or fanout fails', async () => {
      const groupId = new Types.ObjectId();
      const request = makeRequest({ status: 'accepted', groupId });
      const { publisher, pushSend, onIntentMatched } = setup();
      pushSend.mockRejectedValue(new Error('fcm down'));
      onIntentMatched.mockRejectedValue(new Error('socket down'));

      await expect(
        publisher.onRequestAccepted({
          request,
          group: { _id: groupId, members: [] } as unknown as Group,
          membership: CREATED,
          endedIntents: [{ _id: new Types.ObjectId() } as unknown as Intent],
          cancelled: [],
        }),
      ).resolves.toBeUndefined();
    });
  });

  describe('onRequestAccepted: group side', () => {
    function acceptedInto(group: Group, overrides: Partial<Request> = {}) {
      const request = makeRequest({ status: 'accepted', groupId: group._id, ...overrides });
      const ctx = setup({
        authors: {
          [request.fromUserId.toHexString()]: makeAuthor(request.fromUserId, 'Asha Sharma'),
          [request.toUserId.toHexString()]: makeAuthor(request.toUserId, 'Vikram Rao'),
        },
      });
      return { request, ...ctx };
    }

    it('a new group: group.updated created via the port, then group_created is posted once', async () => {
      const a = memberFixture();
      const b = memberFixture();
      const gone = memberFixture({ state: 'left' });
      const group = groupFixture({ members: [a, b, gone] });
      const { publisher, request, joinGroupRoom, groupChanged, postSystem } = acceptedInto(group);

      await publisher.onRequestAccepted({
        request,
        group,
        membership: CREATED,
        endedIntents: [],
        cancelled: [],
      });

      // The port joins the members' sockets to the room before it emits group.updated.
      expect(groupChanged).toHaveBeenCalledTimes(1);
      expect(groupChanged).toHaveBeenCalledWith(group, {
        kind: 'created',
        actorId: request.toUserId,
      });
      expect(joinGroupRoom).not.toHaveBeenCalled();
      expect(postSystem).toHaveBeenCalledTimes(1);
      expect(postSystem).toHaveBeenCalledWith(group._id, 'group_created', undefined);
    });

    it('the host accepts a sender into an existing group: member_joined event and system message', async () => {
      const group = groupFixture({ status: 'open', version: 3 });
      const { publisher, request, joinGroupRoom, groupChanged, postSystem, emitToUser } =
        acceptedInto(group);

      await publisher.onRequestAccepted({
        request,
        group,
        membership: { kind: 'joined', joinerId: request.fromUserId },
        endedIntents: [],
        cancelled: [],
      });

      // The port joins every active member's sockets (the newcomer once) and emits group.updated.
      expect(groupChanged).toHaveBeenCalledTimes(1);
      expect(groupChanged).toHaveBeenCalledWith(group, {
        kind: 'member_joined',
        actorId: request.toUserId,
        targetId: request.fromUserId,
      });
      expect(joinGroupRoom).not.toHaveBeenCalled();
      expect(postSystem).toHaveBeenCalledTimes(1);
      expect(postSystem).toHaveBeenCalledWith(group._id, 'member_joined', { name: 'Asha' });
      expect(emitToUser).toHaveBeenCalledWith(
        request.fromUserId.toHexString(),
        'request.updated',
        expect.objectContaining({ status: 'accepted' }),
      );
    });

    it('the receiver joins the sender-hosted group: the receiver is named', async () => {
      const group = groupFixture({ status: 'open' });
      const { publisher, request, groupChanged, postSystem } = acceptedInto(group);

      await publisher.onRequestAccepted({
        request,
        group,
        membership: { kind: 'joined', joinerId: request.toUserId },
        endedIntents: [],
        cancelled: [],
      });

      expect(groupChanged).toHaveBeenCalledWith(group, {
        kind: 'member_joined',
        actorId: request.toUserId,
        targetId: request.toUserId,
      });
      expect(postSystem).toHaveBeenCalledWith(group._id, 'member_joined', { name: 'Vikram' });
    });

    it('an immediate join: the requester is the actor and the joiner', async () => {
      const group = groupFixture();
      const { publisher, request, groupChanged, postSystem } = acceptedInto(group, {
        joinedImmediately: true,
      });

      await publisher.onRequestAccepted({
        request,
        group,
        membership: { kind: 'joined', joinerId: request.fromUserId },
        endedIntents: [],
        cancelled: [],
      });

      expect(groupChanged).toHaveBeenCalledWith(group, {
        kind: 'member_joined',
        actorId: request.fromUserId,
        targetId: request.fromUserId,
      });
      expect(postSystem).toHaveBeenCalledWith(group._id, 'member_joined', { name: 'Asha' });
    });

    it('a failed group event or system message never blocks request.updated and the push', async () => {
      const group = groupFixture({ status: 'open' });
      const { publisher, request, groupChanged, postSystem, emitToUser, pushSend } =
        acceptedInto(group);
      groupChanged.mockRejectedValue(new Error('socket down'));
      postSystem.mockRejectedValue(new Error('db down'));

      await expect(
        publisher.onRequestAccepted({
          request,
          group,
          membership: { kind: 'joined', joinerId: request.fromUserId },
          endedIntents: [],
          cancelled: [],
        }),
      ).resolves.toBeUndefined();

      expect(postSystem).toHaveBeenCalledTimes(1);
      expect(emitToUser).toHaveBeenCalledTimes(2);
      expect(pushSend).toHaveBeenCalledTimes(1);
    });
  });
});
