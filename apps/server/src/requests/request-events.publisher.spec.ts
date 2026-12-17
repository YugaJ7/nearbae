import { type Model, Types } from 'mongoose';

import type { Group } from '../groups/group.schema';
import type { Intent } from '../intents/intent.schema';
import type { NearbyAuthor } from '../nearby/nearby.mapper';
import type { PushMessage } from '../notifications/push.types';
import type { NearbyFanout } from '../realtime/nearby-fanout';
import type { RealtimeEmitter } from '../realtime/realtime-emitter';
import type { User } from '../users/user.schema';
import type { Request } from './request.schema';
import { cartFigures, RequestEventsPublisher } from './request-events.publisher';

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
    fromMode: 'need_item',
    toMode: 'ordering',
    platform: 'blinkit',
    amountInr: 120,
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
  function setup(options?: {
    authors?: Record<string, NearbyAuthor | null>;
    receiverIntent?: Pick<Intent, 'cartValueInr' | 'freeDeliveryThresholdInr'> | null;
  }) {
    const authors = options?.authors ?? {};
    const emitToUser = jest.fn<string, [string, string, object, string?]>(
      (_userId, _event, _data, eventId = 'generated-evt-1') => eventId,
    );
    const removePersonFor = jest.fn();
    const onIntentMatched = jest.fn().mockResolvedValue(undefined);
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
    const intentsModel = {
      findById: jest.fn().mockReturnValue({
        lean: jest.fn().mockReturnValue({
          exec: jest.fn().mockResolvedValue(options?.receiverIntent ?? null),
        }),
      }),
    };

    const publisher = new RequestEventsPublisher(
      { emitToUser } as unknown as RealtimeEmitter,
      { removePersonFor, onIntentMatched } as unknown as NearbyFanout,
      { send: pushSend },
      usersModel as unknown as Model<User>,
      intentsModel as unknown as Model<Intent>,
    );

    return { publisher, emitToUser, removePersonFor, onIntentMatched, pushSend };
  }

  describe('cartFigures', () => {
    it('returns nulls when receiver intent or cartValueInr is missing', () => {
      expect(cartFigures(100, null)).toEqual({
        cartBeforeInr: null,
        cartAfterInr: null,
        overFreeDeliveryInr: null,
      });
      expect(cartFigures(100, { cartValueInr: null, freeDeliveryThresholdInr: 200 })).toEqual({
        cartBeforeInr: null,
        cartAfterInr: null,
        overFreeDeliveryInr: null,
      });
    });

    it('computes cartAfterInr and positive overFreeDeliveryInr only when threshold exceeded', () => {
      expect(cartFigures(50, { cartValueInr: 150, freeDeliveryThresholdInr: 200 })).toEqual({
        cartBeforeInr: 150,
        cartAfterInr: 200,
        overFreeDeliveryInr: null,
      });
      expect(cartFigures(80, { cartValueInr: 150, freeDeliveryThresholdInr: 200 })).toEqual({
        cartBeforeInr: 150,
        cartAfterInr: 230,
        overFreeDeliveryInr: 30,
      });
    });
  });

  describe('onRequestCreated', () => {
    it('does nothing when sender is not found', async () => {
      const request = makeRequest();
      const { publisher, emitToUser, pushSend } = setup();

      await publisher.onRequestCreated(request);

      expect(emitToUser).not.toHaveBeenCalled();
      expect(pushSend).not.toHaveBeenCalled();
    });

    it('emits request.incoming and sends ordering push with the exact same eventId', async () => {
      const request = makeRequest({ toMode: 'ordering', amountInr: 150 });
      const sender = makeAuthor(request.fromUserId, 'Asha Sharma');
      const { publisher, emitToUser, pushSend } = setup({
        authors: { [request.fromUserId.toHexString()]: sender },
        receiverIntent: { cartValueInr: 100, freeDeliveryThresholdInr: 200 },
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
        fromMode: 'need_item',
        toMode: 'ordering',
        platform: 'blinkit',
        amountInr: 150,
        cartBeforeInr: 100,
        cartAfterInr: 250,
        overFreeDeliveryInr: 50,
        groupId: null,
      });

      expect(pushSend).toHaveBeenCalledTimes(1);
      const pushArg = pushSend.mock.calls[0]?.[0];
      expect(pushArg).toBeDefined();
      expect(pushArg?.eventId).toBe(socketEventId);
      expect(pushArg?.userId).toEqual(request.toUserId);
      expect(pushArg?.type).toBe('request_incoming');
      expect(pushArg?.route).toBe(`/requests/incoming/${request._id.toHexString()}`);
      expect(pushArg?.highPriority).toBe(true);
      expect(pushArg?.ttlSeconds).toBe(60);
      expect(pushArg?.body).toBe('Asha wants to add 1 item (₹150) to your order');
    });

    it('uses together copy when toMode is need_item', async () => {
      const request = makeRequest({ toMode: 'need_item', platform: 'zepto' });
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
        group: { _id: groupId } as unknown as Group,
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

    it('never throws when push or fanout fails', async () => {
      const groupId = new Types.ObjectId();
      const request = makeRequest({ status: 'accepted', groupId });
      const { publisher, pushSend, onIntentMatched } = setup();
      pushSend.mockRejectedValue(new Error('fcm down'));
      onIntentMatched.mockRejectedValue(new Error('socket down'));

      await expect(
        publisher.onRequestAccepted({
          request,
          group: { _id: groupId } as unknown as Group,
          endedIntents: [{ _id: new Types.ObjectId() } as unknown as Intent],
          cancelled: [],
        }),
      ).resolves.toBeUndefined();
    });
  });
});
