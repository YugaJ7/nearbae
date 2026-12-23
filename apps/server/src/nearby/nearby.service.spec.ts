import { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { Intent } from '../intents/intent.schema';
import type { IntentsRepository } from '../intents/intents.repository';
import type { User } from '../users/user.schema';
import type { NearbyPersonDto } from './nearby.mapper';
import { NEARBY_LIMIT_DEFAULT, NearbyService } from './nearby.service';
import type { NearbyEntriesService } from './visibility/nearby-entries.service';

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
    platform: 'blinkit',
    cartValueInr: 34,
    freeDeliveryGapInr: 50,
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
  let entries: jest.Mocked<Pick<NearbyEntriesService, 'listFor'>>;
  let service: NearbyService;

  beforeEach(() => {
    intentsRepo = { findActiveByUserId: jest.fn() };
    entries = { listFor: jest.fn() };
    service = new NearbyService(
      intentsRepo as unknown as IntentsRepository,
      entries as unknown as NearbyEntriesService,
    );
  });

  it('throws INTENT_REQUIRED (409) when the viewer has no active intent', async () => {
    const viewer = makeUser(new Types.ObjectId());
    intentsRepo.findActiveByUserId.mockResolvedValue(null);

    await expect(service.listNearby(viewer)).rejects.toMatchObject({
      code: 'INTENT_REQUIRED',
    } satisfies Partial<AppException>);
    expect(entries.listFor).not.toHaveBeenCalled();
  });

  it('returns my intent, the entries capped at the limit and pendingOutgoing 0', async () => {
    const viewer = makeUser(new Types.ObjectId());
    const viewerIntent = makeIntent(viewer._id);
    intentsRepo.findActiveByUserId.mockResolvedValue(viewerIntent);
    const items = [1, 2, 3].map((n) => ({ intentId: String(n) }) as NearbyPersonDto);
    entries.listFor.mockResolvedValue(items);

    const result = await service.listNearby(viewer, 2);
    expect(entries.listFor).toHaveBeenCalledWith(viewerIntent, expect.any(Date));
    expect(result.myIntent.id).toBe(viewerIntent._id.toString());
    expect(result.myIntent.freeDeliveryGapInr).toBe(50);
    expect(result.items.map((i) => i.intentId)).toEqual(['1', '2']);
    expect(result.pendingOutgoing).toBe(0);
    expect(NEARBY_LIMIT_DEFAULT).toBe(20);
  });
});
