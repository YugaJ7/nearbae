import type { Messaging } from 'firebase-admin/messaging';
import { Types } from 'mongoose';

import { FakeMessaging } from '../../test/support/fake-messaging';
import type { DevicesRepository } from '../devices/devices.repository';
import type { User } from '../users/user.schema';
import type { UsersRepository } from '../users/users.repository';
import type { InboxService } from './inbox.service';
import { FcmPushSender } from './push-sender';
import type { PushMessage } from './push.types';

function makeUser(overrides: Partial<User> = {}): User {
  return {
    _id: new Types.ObjectId(),
    status: 'active',
    settings: {
      notifications: {
        nearby_orders: true,
        requests: true,
        order_updates: true,
        order_runs: true,
        messages: true,
      },
      theme: 'system',
    },
    ...overrides,
  } as unknown as User;
}

function makeMessage(userId: Types.ObjectId, overrides: Partial<PushMessage> = {}): PushMessage {
  return {
    userId,
    category: 'requests',
    type: 'request_incoming',
    route: '/requests/incoming/req-1',
    eventId: 'evt-1',
    title: 'Nearbae',
    body: 'Kunal wants to add 1 item to your order',
    channelId: 'requests',
    highPriority: true,
    ttlSeconds: 60,
    tag: 'request:req-1',
    data: { requestId: 'req-1' },
    ...overrides,
  };
}

describe('FcmPushSender', () => {
  function setup(user: User | null, tokens: string[] = ['tok-1']) {
    const messaging = new FakeMessaging();
    const findById = jest.fn().mockResolvedValue(user);
    const tokensFor = jest.fn().mockResolvedValue(tokens);
    const removeTokens = jest.fn().mockResolvedValue(0);
    const record = jest.fn().mockResolvedValue('row-1');

    const sender = new FcmPushSender(
      messaging as unknown as Messaging,
      { findById } as unknown as UsersRepository,
      { tokensFor, removeTokens } as unknown as DevicesRepository,
      { record } as unknown as InboxService,
    );

    return { sender, messaging, findById, tokensFor, removeTokens, record };
  }

  it('skips when user is not found', async () => {
    const { sender, messaging } = setup(null);
    const result = await sender.send(makeMessage(new Types.ObjectId()));

    expect(result).toEqual({ status: 'skipped_setting' });
    expect(messaging.calls).toHaveLength(0);
  });

  it('skips when user is not active', async () => {
    const user = makeUser({ status: 'suspended' });
    const { sender, messaging, record } = setup(user);
    const result = await sender.send(makeMessage(user._id));

    expect(result).toEqual({ status: 'skipped_setting' });
    expect(messaging.calls).toHaveLength(0);
    expect(record).not.toHaveBeenCalled();
  });

  it('stores the inbox row but sends no push when the category is disabled', async () => {
    const user = makeUser({
      settings: {
        notifications: {
          nearby_orders: true,
          requests: false,
          order_updates: true,
          order_runs: true,
          messages: true,
        },
        theme: 'system',
      },
    });
    const { sender, messaging, record } = setup(user);
    const message = makeMessage(user._id, { category: 'requests' });
    const result = await sender.send(message);

    expect(result).toEqual({ status: 'skipped_setting' });
    expect(record).toHaveBeenCalledWith(message);
    expect(messaging.calls).toHaveLength(0);
  });

  it('skips with skipped_no_device when user has no tokens', async () => {
    const user = makeUser();
    const { sender, messaging } = setup(user, []);
    const result = await sender.send(makeMessage(user._id));

    expect(result).toEqual({ status: 'skipped_no_device' });
    expect(messaging.calls).toHaveLength(0);
  });

  it('sends multicast with android private visibility, channel, tag, ttl, priority, and string data', async () => {
    const user = makeUser();
    const { sender, messaging, removeTokens } = setup(user, ['tok-1', 'tok-2']);

    const result = await sender.send(makeMessage(user._id));

    expect(result).toEqual({ status: 'sent', sent: 2, failed: 0 });
    expect(removeTokens).not.toHaveBeenCalled();
    expect(messaging.calls).toHaveLength(1);
    expect(messaging.calls[0]).toEqual({
      tokens: ['tok-1', 'tok-2'],
      notification: {
        title: 'Nearbae',
        body: 'Kunal wants to add 1 item to your order',
      },
      data: {
        requestId: 'req-1',
        eventId: 'evt-1',
        type: 'request_incoming',
        route: '/requests/incoming/req-1',
        notificationId: 'row-1',
      },
      android: {
        priority: 'high',
        ttl: 60_000,
        collapseKey: 'request:req-1',
        notification: {
          title: 'Nearbae',
          body: 'Kunal wants to add 1 item to your order',
          channelId: 'requests',
          tag: 'request:req-1',
          visibility: 'private',
          icon: 'ic_stat_nearbae',
          color: '#2455C5',
        },
      },
    });
  });

  it('uses normal priority and omits optional ttl/tag when not provided', async () => {
    const user = makeUser();
    const { sender, messaging } = setup(user, ['tok-1']);

    await sender.send(
      makeMessage(user._id, {
        category: 'nearby_orders',
        channelId: 'nearby_orders',
        highPriority: undefined,
        ttlSeconds: undefined,
        tag: undefined,
        data: undefined,
      }),
    );

    expect(messaging.calls[0]?.android).toEqual({
      priority: 'normal',
      notification: {
        title: 'Nearbae',
        body: 'Kunal wants to add 1 item to your order',
        channelId: 'nearby_orders',
        visibility: 'private',
        icon: 'ic_stat_nearbae',
        color: '#2455C5',
      },
    });
  });

  it('still sends the push, without notificationId, when the inbox row could not be stored', async () => {
    const user = makeUser();
    const { sender, messaging, record } = setup(user);
    record.mockResolvedValueOnce(null);

    const result = await sender.send(makeMessage(user._id));

    expect(result).toEqual({ status: 'sent', sent: 1, failed: 0 });
    expect(messaging.calls[0]?.data).not.toHaveProperty('notificationId');
  });

  it('rejects serialized payloads over 3500 bytes', async () => {
    const user = makeUser();
    const { sender, messaging } = setup(user, ['tok-1']);

    await expect(sender.send(makeMessage(user._id, { body: 'x'.repeat(3500) }))).rejects.toThrow(
      '3500',
    );
    expect(messaging.calls).toHaveLength(0);
  });

  it('removes dead tokens on registration-token-not-registered and invalid-registration-token', async () => {
    const user = makeUser();
    const { sender, messaging, removeTokens } = setup(user, [
      'good-tok',
      'unreg-tok',
      'invalid-tok',
      'transient-tok',
    ]);
    messaging.failToken('unreg-tok', 'messaging/registration-token-not-registered');
    messaging.failToken('invalid-tok', 'messaging/invalid-registration-token');
    messaging.failToken('transient-tok', 'messaging/internal-error');

    const result = await sender.send(makeMessage(user._id));

    expect(result).toEqual({ status: 'sent', sent: 1, failed: 3 });
    expect(removeTokens).toHaveBeenCalledWith(['unreg-tok', 'invalid-tok']);
  });

  it('never throws when sendEachForMulticast rejects and returns sent: 0, failed: tokens.length', async () => {
    const user = makeUser();
    const { sender, messaging } = setup(user, ['tok-1', 'tok-2']);
    messaging.failBatch(Object.assign(new Error('FCM down'), { code: 'messaging/unavailable' }));

    const result = await sender.send(makeMessage(user._id));

    expect(result).toEqual({ status: 'sent', sent: 0, failed: 2 });
  });
});
