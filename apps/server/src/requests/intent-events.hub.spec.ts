import { type Model, Types } from 'mongoose';

import type { Intent } from '../intents/intent.schema';
import type {
  NearbyVisibilityService,
  ViewerMatch,
} from '../nearby/visibility/nearby-visibility.service';
import type { SocketConnectionRegistry } from '../realtime/auth/socket-connection-registry';
import type { NearbyFanout } from '../realtime/nearby-fanout';
import type { User } from '../users/user.schema';
import { IntentEventsHub } from './intent-events.hub';
import type { RequestsService } from './requests.service';

function makeIntent(overrides: Partial<Intent> = {}): Intent {
  const now = new Date('2026-12-16T10:00:00.000Z');
  return {
    _id: new Types.ObjectId(),
    userId: new Types.ObjectId(),
    mode: 'ordering',
    platform: 'blinkit',
    amountInr: 200,
    radiusM: 500,
    location: { type: 'Point', coordinates: [77.6, 12.9] },
    status: 'active',
    expiresAt: new Date('2026-12-16T10:30:00.000Z'),
    createdAt: now,
    updatedAt: now,
    ...overrides,
  } as unknown as Intent;
}

function makeViewerMatch(mode: Intent['mode'], distanceM = 120): ViewerMatch {
  return {
    viewerIntent: makeIntent({ mode }),
    rawDistanceM: distanceM,
    distanceM,
  };
}

describe('IntentEventsHub', () => {
  function setup(options?: {
    authorName?: string | null;
    viewers?: ViewerMatch[];
    modifiedCount?: number;
  }) {
    const fanout = {
      onIntentCreated: jest.fn().mockResolvedValue(undefined),
      onIntentUpdated: jest.fn().mockResolvedValue(undefined),
      onIntentRenewed: jest.fn().mockResolvedValue(undefined),
      onIntentStopped: jest.fn().mockResolvedValue(undefined),
      onIntentExpiring: jest.fn(),
      onIntentExpired: jest.fn().mockResolvedValue(undefined),
    };
    const requests = {
      cancelForIntent: jest.fn().mockResolvedValue([]),
    };
    const visibility = {
      viewersOf: jest.fn().mockResolvedValue(options?.viewers ?? []),
    };
    const push = {
      send: jest.fn().mockResolvedValue({ status: 'sent', sent: 1, failed: 0 }),
    };
    const updateOne = jest.fn().mockReturnValue({
      exec: jest.fn().mockResolvedValue({ modifiedCount: options?.modifiedCount ?? 1 }),
    });
    const users = {
      findById: jest.fn().mockReturnValue({
        lean: jest.fn().mockReturnValue({
          exec: jest
            .fn()
            .mockResolvedValue(
              options?.authorName === null ? null : { name: options?.authorName ?? 'Asha' },
            ),
        }),
      }),
      updateOne,
    };

    const registry = { isConnected: jest.fn().mockReturnValue(false) };
    const hub = new IntentEventsHub(
      fanout as unknown as NearbyFanout,
      requests as unknown as RequestsService,
      visibility as unknown as NearbyVisibilityService,
      push,
      users as unknown as Model<User>,
      registry as unknown as SocketConnectionRegistry,
    );

    return { hub, fanout, requests, visibility, push, users, updateOne, registry };
  }

  it('delegates updated and renewed events to NearbyFanout', async () => {
    const intent = makeIntent();
    const previous = makeIntent({ radiusM: 200 });
    const { hub, fanout } = setup();

    await hub.onIntentUpdated(intent, previous);
    await hub.onIntentRenewed(intent);

    expect(fanout.onIntentUpdated).toHaveBeenCalledWith(intent, previous);
    expect(fanout.onIntentRenewed).toHaveBeenCalledWith(intent);
  });

  it('does not push nearby ordering when a need_item intent is created', async () => {
    const intent = makeIntent({ mode: 'need_item' });
    const { hub, fanout, visibility, push } = setup();

    await hub.onIntentCreated(intent);

    expect(fanout.onIntentCreated).toHaveBeenCalledWith(intent);
    expect(visibility.viewersOf).not.toHaveBeenCalled();
    expect(push.send).not.toHaveBeenCalled();
  });

  it('pushes nearby_order only to need_item viewers who win the 15-min claim, capped at 50', async () => {
    const intent = makeIntent({ mode: 'ordering', platform: 'zepto' });
    const viewers: ViewerMatch[] = [
      makeViewerMatch('ordering', 50),
      ...Array.from({ length: 55 }, (_, i) => makeViewerMatch('need_item', 100 + i)),
    ];
    const { hub, updateOne, push } = setup({ authorName: 'Kunal', viewers, modifiedCount: 1 });

    await hub.onIntentCreated(intent);

    expect(updateOne).toHaveBeenCalledTimes(50);
    expect(push.send).toHaveBeenCalledTimes(50);
    expect(push.send).toHaveBeenCalledWith(
      expect.objectContaining({
        category: 'nearby_orders',
        type: 'nearby_order',
        route: '/nearby',
        tag: 'nearby_order',
        body: 'Kunal is ordering on Zepto, ~100 m away. Need anything?',
      }),
    );
  });

  it('skips push for receivers whose 15-minute claim fails (modifiedCount !== 1)', async () => {
    const intent = makeIntent({ mode: 'ordering' });
    const viewer1 = makeViewerMatch('need_item', 100);
    const viewer2 = makeViewerMatch('need_item', 200);
    const { hub, updateOne, push } = setup({ viewers: [viewer1, viewer2] });
    updateOne
      .mockReturnValueOnce({ exec: jest.fn().mockResolvedValue({ modifiedCount: 0 }) })
      .mockReturnValueOnce({ exec: jest.fn().mockResolvedValue({ modifiedCount: 1 }) });

    await hub.onIntentCreated(intent);

    expect(push.send).toHaveBeenCalledTimes(1);
    expect(push.send).toHaveBeenCalledWith(
      expect.objectContaining({ userId: viewer2.viewerIntent.userId }),
    );
  });

  it('skips viewers with a live socket and claims only when the category is on', async () => {
    const intent = makeIntent({ mode: 'ordering' });
    const online = makeViewerMatch('need_item', 100);
    const offline = makeViewerMatch('need_item', 200);
    const { hub, updateOne, push, registry } = setup({ viewers: [online, offline] });
    registry.isConnected.mockImplementation(
      (id: string) => id === online.viewerIntent.userId.toHexString(),
    );

    await hub.onIntentCreated(intent);

    expect(push.send).toHaveBeenCalledTimes(1);
    expect(push.send).toHaveBeenCalledWith(
      expect.objectContaining({ userId: offline.viewerIntent.userId }),
    );
    expect(updateOne).toHaveBeenCalledWith(
      expect.objectContaining({
        _id: offline.viewerIntent.userId,
        status: 'active',
        'settings.notifications.nearby_orders': true,
      }),
      expect.anything(),
    );
  });

  it('gives the 15-minute slot back when the push reached no device', async () => {
    const intent = makeIntent({ mode: 'ordering' });
    const viewer = makeViewerMatch('need_item', 100);
    const { hub, updateOne, push } = setup({ viewers: [viewer] });
    push.send.mockResolvedValueOnce({ status: 'skipped_no_device' });

    await hub.onIntentCreated(intent);

    expect(updateOne).toHaveBeenCalledTimes(2);
    expect(updateOne).toHaveBeenLastCalledWith(
      expect.objectContaining({ _id: viewer.viewerIntent.userId }),
      { $unset: { lastNearbyPushAt: 1 } },
    );
  });

  it('cancels pending requests on stopped and expired intents and pushes owner on expiring/expired', async () => {
    const intent = makeIntent();
    const { hub, fanout, requests, push } = setup();

    await hub.onIntentStopped(intent);
    expect(fanout.onIntentStopped).toHaveBeenCalledWith(intent);
    expect(requests.cancelForIntent).toHaveBeenCalledWith(intent._id);

    await hub.onIntentExpiring(intent, 5);
    const expiringId = (fanout.onIntentExpiring.mock.calls as unknown[][])[0]?.[2] as string;
    expect(fanout.onIntentExpiring).toHaveBeenCalledWith(intent, 5, expect.any(String));
    expect(push.send).toHaveBeenCalledWith(
      expect.objectContaining({ type: 'intent_expiring', eventId: expiringId }),
    );
    expect(push.send).toHaveBeenCalledWith(
      expect.objectContaining({
        userId: intent.userId,
        type: 'intent_expiring',
        route: '/',
        body: 'Your search ends in 5 minutes. Renew to keep looking',
      }),
    );

    await hub.onIntentExpired(intent);
    const expiredId = (fanout.onIntentExpired.mock.calls as unknown[][])[0]?.[1] as string;
    expect(fanout.onIntentExpired).toHaveBeenCalledWith(intent, expect.any(String));
    expect(expiredId).not.toBe(expiringId);
    expect(push.send).toHaveBeenCalledWith(
      expect.objectContaining({ type: 'intent_expired', eventId: expiredId }),
    );
    expect(requests.cancelForIntent).toHaveBeenCalledTimes(2);
    expect(push.send).toHaveBeenCalledWith(
      expect.objectContaining({
        userId: intent.userId,
        type: 'intent_expired',
        route: '/',
        body: 'Your search expired. Tap to renew',
      }),
    );
  });

  it('swallows errors in side effects without throwing', async () => {
    const intent = makeIntent({ mode: 'ordering' });
    const { hub, visibility, requests, push } = setup();
    visibility.viewersOf.mockRejectedValue(new Error('db error'));
    requests.cancelForIntent.mockRejectedValue(new Error('cancel error'));
    push.send.mockRejectedValue(new Error('push error'));

    await expect(hub.onIntentCreated(intent)).resolves.toBeUndefined();
    await expect(hub.onIntentStopped(intent)).resolves.toBeUndefined();
    await expect(hub.onIntentExpiring(intent, 5)).resolves.toBeUndefined();
    await expect(hub.onIntentExpired(intent)).resolves.toBeUndefined();
  });
});
