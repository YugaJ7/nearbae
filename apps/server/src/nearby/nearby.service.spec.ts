import type { Model } from 'mongoose';
import { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { Intent } from '../intents/intent.schema';
import type { IntentsRepository } from '../intents/intents.repository';
import type { User } from '../users/user.schema';
import type { NearbyAuthor } from './nearby.mapper';
import { NEARBY_LIMIT_DEFAULT, NearbyService } from './nearby.service';
import type {
  NearbyVisibilityService,
  VisibleIntent,
} from './visibility/nearby-visibility.service';

function makeUser(id: Types.ObjectId): User {
  const now = new Date('2026-12-14T10:00:00.000Z');
  return {
    _id: id,
    emailDomain: 'example.com',
    emailVerified: true,
    name: 'Viewer',
    avatar: { type: 'initial', value: 'blue' },
    stats: { ratingUp: 0, ratingDown: 0, ordersPooled: 0, feesSavedInr: 0 },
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
    status: 'active',
    moderation: { openReportCount: 0, hiddenFromNearby: false },
    createdAt: now,
    updatedAt: now,
  };
}

function makeIntent(userId: Types.ObjectId, overrides: Partial<Intent> = {}): Intent {
  const now = new Date('2026-12-14T10:00:00.000Z');
  const expiresAt = new Date(now.getTime() + 30 * 60_000);
  return {
    _id: new Types.ObjectId(),
    userId,
    groupId: null,
    mode: 'need_item',
    platform: 'blinkit',
    itemName: 'Milk',
    amountInr: 34,
    cartValueInr: null,
    freeDeliveryThresholdInr: null,
    deliveryFeeInr: null,
    radiusM: 50,
    location: { type: 'Point', coordinates: [77.4465, 28.6331] },
    landmark: 'Gate 1',
    status: 'active',
    renewCount: 0,
    expiresAt,
    createdAt: now,
    updatedAt: now,
    ...overrides,
  };
}

describe('NearbyService', () => {
  let intentsRepo: jest.Mocked<Pick<IntentsRepository, 'findActiveByUserId'>>;
  let visibilityService: jest.Mocked<Pick<NearbyVisibilityService, 'visibleTo'>>;
  let usersExec: jest.Mock<Promise<NearbyAuthor[]>, []>;
  let usersLean: jest.Mock<{ exec: jest.Mock<Promise<NearbyAuthor[]>, []> }, []>;
  let usersFind: jest.Mock<
    { lean: jest.Mock<{ exec: jest.Mock<Promise<NearbyAuthor[]>, []> }, []> },
    [unknown, unknown]
  >;
  let service: NearbyService;

  beforeEach(() => {
    intentsRepo = { findActiveByUserId: jest.fn() };
    visibilityService = { visibleTo: jest.fn() };
    usersExec = jest.fn<Promise<NearbyAuthor[]>, []>();
    usersLean = jest.fn<{ exec: jest.Mock<Promise<NearbyAuthor[]>, []> }, []>(() => ({
      exec: usersExec,
    }));
    usersFind = jest.fn<
      { lean: jest.Mock<{ exec: jest.Mock<Promise<NearbyAuthor[]>, []> }, []> },
      [unknown, unknown]
    >(() => ({ lean: usersLean }));

    service = new NearbyService(
      intentsRepo as unknown as IntentsRepository,
      visibilityService as unknown as NearbyVisibilityService,
      { find: usersFind } as unknown as Model<User>,
    );
  });

  it('throws INTENT_REQUIRED (409) when the viewer has no active intent', async () => {
    const viewer = makeUser(new Types.ObjectId());
    intentsRepo.findActiveByUserId.mockResolvedValue(null);

    await expect(service.listNearby(viewer)).rejects.toMatchObject({
      code: 'INTENT_REQUIRED',
    } satisfies Partial<AppException>);
    expect(visibilityService.visibleTo).not.toHaveBeenCalled();
  });

  it('returns empty items without querying users when no nearby intents are visible', async () => {
    const viewer = makeUser(new Types.ObjectId());
    const viewerIntent = makeIntent(viewer._id);
    intentsRepo.findActiveByUserId.mockResolvedValue(viewerIntent);
    visibilityService.visibleTo.mockResolvedValue([]);

    const result = await service.listNearby(viewer);
    expect(result.myIntent.id).toBe(viewerIntent._id.toString());
    expect(result.items).toEqual([]);
    expect(result.pendingOutgoing).toBe(0);
    expect(usersFind).not.toHaveBeenCalled();
  });

  it('maps visible intents with author profiles, respects limit, and omits missing authors', async () => {
    const viewer = makeUser(new Types.ObjectId());
    const viewerIntent = makeIntent(viewer._id);
    const author1Id = new Types.ObjectId();
    const author2Id = new Types.ObjectId();
    const author3Id = new Types.ObjectId();

    const visible: VisibleIntent[] = [
      {
        intent: makeIntent(author1Id, {
          mode: 'ordering',
          cartValueInr: 140,
          freeDeliveryThresholdInr: 199,
        }),
        rawDistanceM: 28,
        distanceM: 30,
        samePlatform: true,
      },
      {
        intent: makeIntent(author2Id),
        rawDistanceM: 42,
        distanceM: 40,
        samePlatform: false,
      },
      {
        intent: makeIntent(author3Id),
        rawDistanceM: 48,
        distanceM: 50,
        samePlatform: false,
      },
    ];

    intentsRepo.findActiveByUserId.mockResolvedValue(viewerIntent);
    visibilityService.visibleTo.mockResolvedValue(visible);
    usersExec.mockResolvedValue([
      {
        _id: author1Id,
        name: 'Neha',
        avatar: { type: 'preset', value: 'fox' },
        stats: { ratingUp: 5, ratingDown: 0, ordersPooled: 3, feesSavedInr: 90 },
      },
      // author2Id omitted to test graceful skipping
    ]);

    const result = await service.listNearby(viewer, 2);
    expect(usersFind).toHaveBeenCalledWith(
      { _id: { $in: [author1Id, author2Id] } },
      { name: 1, avatar: 1, stats: 1 },
    );
    expect(result.items).toHaveLength(1);
    expect(result.items[0]).toMatchObject({
      intentId: visible[0]?.intent._id.toString(),
      distanceM: 30,
      freeDeliveryGapInr: 59,
      circleName: null,
      user: {
        id: author1Id.toString(),
        name: 'Neha',
        verifiedCircleName: null,
      },
    });
    expect(NEARBY_LIMIT_DEFAULT).toBe(20);
  });
});
