import type { Model } from 'mongoose';
import { Types } from 'mongoose';

import type { Intent } from '../intents/intent.schema';
import type { NearbyAuthor } from '../nearby/nearby.mapper';
import type {
  NearbyVisibilityService,
  ViewerMatch,
} from '../nearby/visibility/nearby-visibility.service';
import type { User } from '../users/user.schema';
import { SocketConnectionRegistry } from './auth/socket-connection-registry';
import {
  NEARBY_COALESCE_MS,
  NEARBY_RATE_LIMIT_PER_MIN,
  NEARBY_RESYNC_SUPPRESSION_MS,
  NearbyFanout,
} from './nearby-fanout';
import type { RealtimeEmitter } from './realtime-emitter';

function makeIntent(userId: Types.ObjectId, overrides: Partial<Intent> = {}): Intent {
  const now = new Date('2026-12-14T10:00:00.000Z');
  return {
    _id: new Types.ObjectId(),
    userId,
    groupId: null,
    mode: 'ordering',
    platform: 'blinkit',
    itemName: 'Maggi + Coke',
    amountInr: 60,
    cartValueInr: 120,
    freeDeliveryThresholdInr: 199,
    deliveryFeeInr: 25,
    radiusM: 100,
    location: { type: 'Point', coordinates: [77.4465, 28.6331] },
    landmark: 'Gate 2',
    status: 'active',
    renewCount: 0,
    expiresAt: new Date('2026-12-14T10:30:00.000Z'),
    createdAt: now,
    updatedAt: now,
    ...overrides,
  };
}

function makeAuthor(id: Types.ObjectId): NearbyAuthor {
  return {
    _id: id,
    name: 'Neha',
    avatar: { type: 'initial', value: 'teal' },
    stats: { ratingUp: 12, ratingDown: 0, ordersPooled: 3, feesSavedInr: 75 },
  };
}

function setupFanout() {
  const emitToUser = jest.fn();
  const emitter = { emitToUser } as unknown as RealtimeEmitter;

  const viewersOf = jest.fn<Promise<ViewerMatch[]>, [Intent, Date, unknown?]>();
  const visibility = { viewersOf } as unknown as NearbyVisibilityService;

  const registry = new SocketConnectionRegistry();

  const exec = jest.fn();
  const lean = jest.fn().mockReturnValue({ exec });
  const findById = jest.fn().mockReturnValue({ lean });
  const users = { findById } as unknown as Model<User>;

  const fanout = new NearbyFanout(emitter, visibility, registry, users, () => Date.now());
  return { fanout, emitToUser, viewersOf, registry, findById, exec };
}

describe('NearbyFanout', () => {
  beforeEach(() => {
    jest.useFakeTimers();
    jest.setSystemTime(new Date('2026-12-14T10:00:00.000Z'));
  });

  afterEach(() => {
    jest.useRealTimers();
    jest.restoreAllMocks();
  });

  it('sends the first op at once, then coalesces later ops inside 2 s into the last one', async () => {
    const { fanout, emitToUser, viewersOf, registry, exec } = setupFanout();
    const authorId = new Types.ObjectId();
    const viewerId = new Types.ObjectId();
    const intent = makeIntent(authorId);
    const viewerIntent = makeIntent(viewerId);

    registry.add(viewerId.toHexString(), 'sock-v1');
    viewersOf.mockResolvedValue([{ viewerIntent, rawDistanceM: 22, distanceM: 25 }]);
    exec.mockResolvedValue(makeAuthor(authorId));

    await fanout.onIntentCreated(intent);
    expect(emitToUser).toHaveBeenCalledTimes(1);
    expect((emitToUser.mock.calls[0] as [string, string, { op: string }])[2].op).toBe('added');

    jest.advanceTimersByTime(500);
    await fanout.onIntentUpdated({ ...intent, itemName: 'First edit' });
    await fanout.onIntentUpdated({ ...intent, itemName: 'Updated item' });
    expect(emitToUser).toHaveBeenCalledTimes(1);

    jest.advanceTimersByTime(NEARBY_COALESCE_MS - 500);
    expect(emitToUser).toHaveBeenCalledTimes(2);
    const [targetViewer, eventName, payload] = emitToUser.mock.calls[1] as [
      string,
      string,
      { op: string; intentId: string; person: { itemName: string } },
    ];
    expect(targetViewer).toBe(viewerId.toHexString());
    expect(eventName).toBe('nearby.changed');
    expect(payload.op).toBe('updated');
    expect(payload.intentId).toBe(intent._id.toHexString());
    expect(payload.person.itemName).toBe('Updated item');

    jest.advanceTimersByTime(NEARBY_COALESCE_MS);
    expect(emitToUser).toHaveBeenCalledTimes(2);
    fanout.onModuleDestroy();
  });

  it('caps at 30 nearby.changed events/min per viewer, emits one resync, and suppresses for 10 s', async () => {
    const { fanout, emitToUser, viewersOf, registry, exec } = setupFanout();
    const authorId = new Types.ObjectId();
    const viewerId = new Types.ObjectId();
    const viewerIntent = makeIntent(viewerId);
    const viewerHex = viewerId.toHexString();

    registry.add(viewerHex, 'sock-v1');
    exec.mockResolvedValue(makeAuthor(authorId));

    for (let i = 0; i < NEARBY_RATE_LIMIT_PER_MIN + 3; i += 1) {
      const intent = makeIntent(authorId);
      viewersOf.mockResolvedValueOnce([{ viewerIntent, rawDistanceM: 20, distanceM: 20 }]);
      await fanout.onIntentCreated(intent);
    }

    jest.advanceTimersByTime(NEARBY_COALESCE_MS);

    expect(emitToUser).toHaveBeenCalledTimes(NEARBY_RATE_LIMIT_PER_MIN + 1);
    const lastCall = emitToUser.mock.calls[NEARBY_RATE_LIMIT_PER_MIN] as [string, string, unknown];
    expect(lastCall).toEqual([viewerHex, 'nearby.changed', { op: 'resync' }]);

    // During 10 s suppression, another intent emits nothing.
    jest.advanceTimersByTime(5_000);
    const suppressedIntent = makeIntent(authorId);
    viewersOf.mockResolvedValueOnce([{ viewerIntent, rawDistanceM: 20, distanceM: 20 }]);
    await fanout.onIntentCreated(suppressedIntent);
    jest.advanceTimersByTime(NEARBY_COALESCE_MS);
    expect(emitToUser).toHaveBeenCalledTimes(NEARBY_RATE_LIMIT_PER_MIN + 1);

    // After 10 s suppression window ends, normal events resume.
    jest.advanceTimersByTime(NEARBY_RESYNC_SUPPRESSION_MS);
    const resumedIntent = makeIntent(authorId);
    viewersOf.mockResolvedValueOnce([{ viewerIntent, rawDistanceM: 20, distanceM: 20 }]);
    await fanout.onIntentCreated(resumedIntent);
    jest.advanceTimersByTime(NEARBY_COALESCE_MS);
    expect(emitToUser).toHaveBeenCalledTimes(NEARBY_RATE_LIMIT_PER_MIN + 2);

    fanout.onModuleDestroy();
  });

  it('uses forRemoval viewers for stopped and expired intents and notifies owner', async () => {
    const { fanout, emitToUser, viewersOf, registry } = setupFanout();
    const authorId = new Types.ObjectId();
    const viewerId = new Types.ObjectId();
    const intent = makeIntent(authorId);
    const viewerIntent = makeIntent(viewerId);

    registry.add(viewerId.toHexString(), 'sock-v1');
    viewersOf.mockResolvedValue([{ viewerIntent, rawDistanceM: 30, distanceM: 30 }]);

    await fanout.onIntentStopped(intent);

    expect(viewersOf).toHaveBeenCalledWith(intent, expect.any(Date), { forRemoval: true });
    expect(emitToUser).toHaveBeenCalledWith(
      authorId.toHexString(),
      'intent.updated',
      expect.objectContaining({
        op: 'cancelled',
        intentId: intent._id.toHexString(),
        status: 'cancelled',
      }),
      undefined,
    );

    jest.advanceTimersByTime(NEARBY_COALESCE_MS);
    expect(emitToUser).toHaveBeenCalledWith(viewerId.toHexString(), 'nearby.changed', {
      op: 'removed',
      intentId: intent._id.toHexString(),
    });

    emitToUser.mockClear();
    await fanout.onIntentExpired(intent, 'evt-expired');
    expect(emitToUser).toHaveBeenCalledWith(
      authorId.toHexString(),
      'intent.updated',
      expect.objectContaining({
        op: 'expired',
        intentId: intent._id.toHexString(),
        status: 'expired',
      }),
      'evt-expired',
    );

    jest.advanceTimersByTime(NEARBY_COALESCE_MS);
    expect(emitToUser).toHaveBeenCalledWith(viewerId.toHexString(), 'nearby.changed', {
      op: 'removed',
      intentId: intent._id.toHexString(),
    });

    fanout.onModuleDestroy();
  });

  it('sends removed to viewers who lose visibility after an edit and updated to the rest', async () => {
    const { fanout, emitToUser, viewersOf, registry, exec } = setupFanout();
    const authorId = new Types.ObjectId();
    const keptId = new Types.ObjectId();
    const droppedId = new Types.ObjectId();
    const previous = makeIntent(authorId, { radiusM: 500 });
    const edited = makeIntent(authorId, { _id: previous._id, radiusM: 50 });
    const keptMatch = { viewerIntent: makeIntent(keptId), rawDistanceM: 30, distanceM: 30 };
    const droppedMatch = { viewerIntent: makeIntent(droppedId), rawDistanceM: 300, distanceM: 300 };

    registry.add(keptId.toHexString(), 'sock-k');
    registry.add(droppedId.toHexString(), 'sock-d');
    exec.mockResolvedValue(makeAuthor(authorId));
    viewersOf.mockImplementation((intent: Intent) =>
      Promise.resolve(intent === edited ? [keptMatch] : [keptMatch, droppedMatch]),
    );

    await fanout.onIntentUpdated(edited, previous);
    jest.advanceTimersByTime(NEARBY_COALESCE_MS);

    expect(viewersOf).toHaveBeenCalledWith(previous, expect.any(Date), { forRemoval: true });
    expect(emitToUser).toHaveBeenCalledWith(droppedId.toHexString(), 'nearby.changed', {
      op: 'removed',
      intentId: previous._id.toHexString(),
    });
    expect(emitToUser).toHaveBeenCalledWith(
      keptId.toHexString(),
      'nearby.changed',
      expect.objectContaining({ op: 'updated' }),
    );
    expect(emitToUser).not.toHaveBeenCalledWith(
      keptId.toHexString(),
      'nearby.changed',
      expect.objectContaining({ op: 'removed' }),
    );
    fanout.onModuleDestroy();
  });

  it('skips the removal diff when the visibility lookup for the edit fails', async () => {
    const { fanout, emitToUser, viewersOf } = setupFanout();
    const authorId = new Types.ObjectId();
    const previous = makeIntent(authorId);
    viewersOf.mockRejectedValueOnce(new Error('db down'));

    await fanout.onIntentUpdated(makeIntent(authorId, { _id: previous._id }), previous);
    jest.advanceTimersByTime(NEARBY_COALESCE_MS);

    expect(viewersOf).toHaveBeenCalledTimes(1);
    expect(emitToUser).not.toHaveBeenCalled();
    fanout.onModuleDestroy();
  });

  it('emits intent.updated to owner on renew and expiring', async () => {
    const { fanout, emitToUser, viewersOf } = setupFanout();
    const authorId = new Types.ObjectId();
    const intent = makeIntent(authorId);
    viewersOf.mockResolvedValue([]);

    await fanout.onIntentRenewed(intent);
    expect(emitToUser).toHaveBeenCalledWith(
      authorId.toHexString(),
      'intent.updated',
      expect.objectContaining({
        op: 'renewed',
        intentId: intent._id.toHexString(),
        status: 'active',
      }),
      undefined,
    );

    fanout.onIntentExpiring(intent, 5, 'evt-expiring');
    expect(emitToUser).toHaveBeenCalledWith(
      authorId.toHexString(),
      'intent.updated',
      expect.objectContaining({
        op: 'expiring',
        intentId: intent._id.toHexString(),
        status: 'active',
        minutesLeft: 5,
      }),
      'evt-expiring',
    );
  });

  it('skips viewers without a live socket', async () => {
    const { fanout, emitToUser, viewersOf, findById } = setupFanout();
    const authorId = new Types.ObjectId();
    const offlineViewerId = new Types.ObjectId();
    const intent = makeIntent(authorId);
    viewersOf.mockResolvedValue([
      { viewerIntent: makeIntent(offlineViewerId), rawDistanceM: 15, distanceM: 15 },
    ]);

    await fanout.onIntentCreated(intent);
    jest.advanceTimersByTime(NEARBY_COALESCE_MS);

    expect(findById).not.toHaveBeenCalled();
    expect(emitToUser).not.toHaveBeenCalled();
  });

  it('computes per-viewer person (distanceM & samePlatform) and omits coordinates/bearing/rawDistance', async () => {
    const { fanout, emitToUser, viewersOf, registry, exec } = setupFanout();
    const authorId = new Types.ObjectId();
    const viewer1Id = new Types.ObjectId();
    const viewer2Id = new Types.ObjectId();
    const intent = makeIntent(authorId, { platform: 'blinkit' });

    registry.add(viewer1Id.toHexString(), 'sock-1');
    registry.add(viewer2Id.toHexString(), 'sock-2');
    viewersOf.mockResolvedValue([
      {
        viewerIntent: makeIntent(viewer1Id, { platform: 'blinkit' }),
        rawDistanceM: 22.3,
        distanceM: 25,
      },
      {
        viewerIntent: makeIntent(viewer2Id, { platform: 'zepto' }),
        rawDistanceM: 141.9,
        distanceM: 150,
      },
    ]);
    exec.mockResolvedValue(makeAuthor(authorId));

    await fanout.onIntentCreated(intent);
    jest.advanceTimersByTime(NEARBY_COALESCE_MS);

    expect(emitToUser).toHaveBeenCalledTimes(2);
    const calls = emitToUser.mock.calls as [
      string,
      string,
      { person: { distanceM: number; samePlatform: boolean } },
    ][];
    expect(calls[0]?.[0]).toBe(viewer1Id.toHexString());
    expect(calls[0]?.[1]).toBe('nearby.changed');
    expect(calls[0]?.[2].person).toMatchObject({ distanceM: 25, samePlatform: true });
    expect(calls[1]?.[0]).toBe(viewer2Id.toHexString());
    expect(calls[1]?.[1]).toBe('nearby.changed');
    expect(calls[1]?.[2].person).toMatchObject({ distanceM: 150, samePlatform: false });

    const serialized = JSON.stringify(emitToUser.mock.calls);
    for (const forbidden of [
      '"lat"',
      '"lng"',
      '"bearing"',
      '"rawDistance"',
      '"rawDistanceM"',
      '"location"',
      '"coordinates"',
    ]) {
      expect(serialized).not.toContain(forbidden);
    }

    fanout.onModuleDestroy();
  });
});
