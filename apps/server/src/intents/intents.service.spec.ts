import { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { User } from '../users/user.schema';
import type { IntentEventsPort } from './intent-events.port';
import { INTENT_LIFETIME_MS, type Intent } from './intent.schema';
import type { IntentsRepository } from './intents.repository';
import { LocationFuzzer } from './location-fuzz';
import { LocationWriteLimiter } from './location-write-limiter';
import { IntentsService } from './intents.service';

function makeUser(overrides: Partial<User> = {}): User {
  const now = new Date('2026-12-08T20:00:00.000Z');
  return {
    _id: new Types.ObjectId(),
    firebaseUid: 'uid-1',
    email: 'user@example.com',
    emailDomain: 'example.com',
    emailVerified: true,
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
    activeGroupId: null,
    moderation: { openReportCount: 0, hiddenFromNearby: false },
    createdAt: now,
    updatedAt: now,
    ...overrides,
  };
}

function makeIntent(userId: Types.ObjectId, overrides: Partial<Intent> = {}): Intent {
  const now = new Date('2026-12-08T21:00:00.000Z');
  return {
    _id: new Types.ObjectId(),
    userId,
    groupId: null,
    platform: 'blinkit',
    cartValueInr: 34,
    freeDeliveryGapInr: 50,
    radiusM: 50,
    location: { type: 'Point', coordinates: [77.4465, 28.6331] },
    landmark: 'Block C lobby',
    status: 'active',
    renewCount: 0,
    expiresAt: new Date(Date.now() + INTENT_LIFETIME_MS),
    createdAt: now,
    updatedAt: now,
    ...overrides,
  };
}

function makeDeps() {
  const findById = jest.fn();
  const findActiveByUserId = jest.fn();
  const expireStale = jest.fn().mockResolvedValue([]);
  const create = jest.fn();
  const updateActive = jest.fn();
  const renewActive = jest.fn();
  const stopActive = jest.fn();

  const repository = {
    findById,
    findActiveByUserId,
    expireStale,
    create,
    updateActive,
    renewActive,
    stopActive,
  } as unknown as IntentsRepository;

  const onIntentCreated = jest.fn();
  const onIntentUpdated = jest.fn();
  const onIntentRenewed = jest.fn();
  const onIntentStopped = jest.fn();
  const onIntentExpiring = jest.fn();
  const onIntentExpired = jest.fn();

  const events: IntentEventsPort = {
    onIntentCreated,
    onIntentUpdated,
    onIntentRenewed,
    onIntentStopped,
    onIntentExpiring,
    onIntentExpired,
  };

  const service = new IntentsService(
    repository,
    events,
    new LocationWriteLimiter(),
    new LocationFuzzer(0),
  );
  return {
    service,
    repository: {
      findById,
      findActiveByUserId,
      expireStale,
      create,
      updateActive,
      renewActive,
      stopActive,
    },
    events: { onIntentCreated, onIntentUpdated, onIntentRenewed, onIntentStopped, onIntentExpired },
  };
}

describe('IntentsService', () => {
  describe('create', () => {
    const validDto = {
      platform: 'blinkit' as const,
      cartValueInr: 34,
      freeDeliveryGapInr: 50,
      radiusM: 50 as const,
      location: { lat: 28.633149, lng: 77.446551 },
      landmark: 'Block C lobby',
    };

    it('closes stale expired intents before checking for an active one', async () => {
      const { service, repository } = makeDeps();
      repository.findActiveByUserId.mockResolvedValue({ _id: 'x' });
      await expect(service.create(makeUser(), validDto)).rejects.toMatchObject({
        code: 'INTENT_ALREADY_ACTIVE',
      });
      expect(repository.expireStale).toHaveBeenCalledTimes(1);
      expect(repository.expireStale.mock.invocationCallOrder[0]).toBeLessThan(
        repository.findActiveByUserId.mock.invocationCallOrder[0] ?? 0,
      );
    });

    it('throws ALREADY_IN_GROUP when user.activeGroupId is set', async () => {
      const { service, repository, events } = makeDeps();
      const user = makeUser({ activeGroupId: new Types.ObjectId() });

      await expect(service.create(user, validDto)).rejects.toMatchObject({
        code: 'ALREADY_IN_GROUP',
      });
      expect(repository.create).not.toHaveBeenCalled();
      expect(events.onIntentCreated).not.toHaveBeenCalled();
    });

    it('throws INTENT_ALREADY_ACTIVE when an active intent already exists', async () => {
      const { service, repository } = makeDeps();
      const user = makeUser();
      repository.findActiveByUserId.mockResolvedValue(makeIntent(user._id));

      await expect(service.create(user, validDto)).rejects.toMatchObject({
        code: 'INTENT_ALREADY_ACTIVE',
      });
      expect(repository.create).not.toHaveBeenCalled();
    });

    it('throws INTENT_ALREADY_ACTIVE when repository hits duplicate key (11000)', async () => {
      const { service, repository, events } = makeDeps();
      const user = makeUser();
      repository.findActiveByUserId.mockResolvedValue(null);
      repository.create.mockResolvedValue({ kind: 'already_active' });

      await expect(service.create(user, validDto)).rejects.toMatchObject({
        code: 'INTENT_ALREADY_ACTIVE',
      });
      expect(events.onIntentCreated).not.toHaveBeenCalled();
    });

    it('creates intent with rounded location, 30-min expiry, and emits event', async () => {
      const { service, repository, events } = makeDeps();
      const user = makeUser();
      const created = makeIntent(user._id);
      repository.findActiveByUserId.mockResolvedValue(null);
      repository.create.mockResolvedValue({ kind: 'created', intent: created });

      const dto = await service.create(user, validDto);

      expect(dto.id).toBe(created._id.toString());
      expect('location' in dto).toBe(false);
      expect(repository.create).toHaveBeenCalledWith(
        expect.objectContaining({
          userId: user._id,
          location: { type: 'Point', coordinates: [77.4466, 28.6331] },
        }),
      );
      expect(events.onIntentCreated).toHaveBeenCalledWith(created);
    });
  });

  it('fans out expiry for a stale intent closed while posting', async () => {
    const { service, repository, events } = makeDeps();
    const user = makeUser();
    const stale = makeIntent(user._id, { status: 'expired' });
    repository.expireStale.mockResolvedValueOnce([stale]);
    repository.findActiveByUserId.mockResolvedValue(null);
    repository.create.mockResolvedValue({ kind: 'created', intent: makeIntent(user._id) });

    await service.create(user, {
      platform: 'blinkit',
      cartValueInr: 34,
      freeDeliveryGapInr: 50,
      radiusM: 50,
      location: { lat: 28.6331, lng: 77.4465 },
    });

    expect(events.onIntentExpired).toHaveBeenCalledWith(stale);
  });

  describe('location write limit (ADR 0031 #13)', () => {
    const validDto = {
      platform: 'blinkit' as const,
      cartValueInr: 34,
      freeDeliveryGapInr: 50,
      radiusM: 50 as const,
      location: { lat: 28.633149, lng: 77.446551 },
      landmark: 'Block C lobby',
    };

    it('rejects a second post within 60 s with THROTTLED and does not write', async () => {
      const { service, repository } = makeDeps();
      const user = makeUser();
      repository.findActiveByUserId.mockResolvedValue(null);
      repository.create.mockResolvedValue({ kind: 'created', intent: makeIntent(user._id) });

      await service.create(user, validDto);
      repository.create.mockClear();

      await expect(service.create(user, validDto)).rejects.toMatchObject({ code: 'THROTTLED' });
      expect(repository.create).not.toHaveBeenCalled();
    });

    it('does not count a failed post', async () => {
      const { service, repository } = makeDeps();
      const user = makeUser();
      repository.findActiveByUserId.mockResolvedValueOnce(makeIntent(user._id));
      await expect(service.create(user, validDto)).rejects.toMatchObject({
        code: 'INTENT_ALREADY_ACTIVE',
      });

      repository.findActiveByUserId.mockResolvedValue(null);
      repository.create.mockResolvedValue({ kind: 'created', intent: makeIntent(user._id) });
      await expect(service.create(user, validDto)).resolves.toBeDefined();
    });

    it('limits location moves but not other edits', async () => {
      const { service, repository } = makeDeps();
      const user = makeUser();
      const intent = makeIntent(user._id);
      repository.findById.mockResolvedValue(intent);
      repository.updateActive.mockResolvedValue(intent);
      const id = intent._id.toString();
      const location = { lat: 28.6331, lng: 77.4465 };

      await service.update(user, id, { location });
      await expect(service.update(user, id, { radiusM: 200 })).resolves.toBeDefined();
      await expect(service.update(user, id, { location })).rejects.toMatchObject({
        code: 'THROTTLED',
      });
    });
  });

  describe('getMine', () => {
    it('returns null when no active intent exists', async () => {
      const { service, repository } = makeDeps();
      const user = makeUser();
      repository.findActiveByUserId.mockResolvedValue(null);

      await expect(service.getMine(user)).resolves.toBeNull();
    });

    it('returns IntentDto when active intent exists', async () => {
      const { service, repository } = makeDeps();
      const user = makeUser();
      const intent = makeIntent(user._id);
      repository.findActiveByUserId.mockResolvedValue(intent);

      const dto = await service.getMine(user);
      expect(dto?.id).toBe(intent._id.toString());
    });
  });

  describe('update', () => {
    it('rejects invalid ObjectId with VALIDATION_FAILED', async () => {
      const { service } = makeDeps();
      await expect(
        service.update(makeUser(), 'not-an-id', { radiusM: 100 }),
      ).rejects.toBeInstanceOf(AppException);
      await expect(service.update(makeUser(), 'not-an-id', { radiusM: 100 })).rejects.toMatchObject(
        {
          code: 'VALIDATION_FAILED',
        },
      );
    });

    it('rejects empty update body with VALIDATION_FAILED', async () => {
      const { service } = makeDeps();
      const id = new Types.ObjectId().toString();
      await expect(service.update(makeUser(), id, {})).rejects.toMatchObject({
        code: 'VALIDATION_FAILED',
      });
    });

    it('returns NOT_FOUND when intent belongs to another user', async () => {
      const { service, repository } = makeDeps();
      const otherIntent = makeIntent(new Types.ObjectId());
      repository.findById.mockResolvedValue(otherIntent);

      await expect(
        service.update(makeUser(), otherIntent._id.toString(), { radiusM: 100 }),
      ).rejects.toMatchObject({ code: 'NOT_FOUND' });
    });

    it('returns INTENT_NOT_ACTIVE when intent is cancelled or expired', async () => {
      const { service, repository } = makeDeps();
      const user = makeUser();
      const cancelled = makeIntent(user._id, { status: 'cancelled' });
      repository.findById.mockResolvedValue(cancelled);

      await expect(
        service.update(user, cancelled._id.toString(), { radiusM: 100 }),
      ).rejects.toMatchObject({ code: 'INTENT_NOT_ACTIVE' });
    });

    it('rejects a platform change with ALREADY_IN_GROUP while the intent is in a group', async () => {
      const { service, repository } = makeDeps();
      const user = makeUser();
      const grouped = makeIntent(user._id, { groupId: new Types.ObjectId() });
      repository.findById.mockResolvedValue(grouped);

      await expect(
        service.update(user, grouped._id.toString(), { platform: 'zepto' }),
      ).rejects.toMatchObject({ code: 'ALREADY_IN_GROUP' });
      expect(repository.updateActive).not.toHaveBeenCalled();
    });

    it('lets a grouped member keep the same platform and edit other fields', async () => {
      const { service, repository } = makeDeps();
      const user = makeUser();
      const grouped = makeIntent(user._id, { groupId: new Types.ObjectId() });
      repository.findById.mockResolvedValue(grouped);
      repository.updateActive.mockResolvedValue({ ...grouped, cartValueInr: 90 });

      const dto = await service.update(user, grouped._id.toString(), {
        platform: 'blinkit',
        cartValueInr: 90,
      });

      expect(dto.cartValueInr).toBe(90);
    });

    it('updates fields, rounds location, and emits onIntentUpdated', async () => {
      const { service, repository, events } = makeDeps();
      const user = makeUser();
      const intent = makeIntent(user._id);
      const updated = makeIntent(user._id, { _id: intent._id, radiusM: 200 });
      repository.findById.mockResolvedValue(intent);
      repository.updateActive.mockResolvedValue(updated);

      const dto = await service.update(user, intent._id.toString(), {
        radiusM: 200,
        location: { lat: 28.633149, lng: 77.446551 },
        landmark: '',
      });

      expect(dto.radiusM).toBe(200);
      expect(repository.updateActive).toHaveBeenCalledWith(intent._id, user._id, expect.any(Date), {
        radiusM: 200,
        location: { type: 'Point', coordinates: [77.4466, 28.6331] },
        landmark: null,
      });
      expect(events.onIntentUpdated).toHaveBeenCalledWith(updated, intent);
    });
  });

  describe('renew', () => {
    it('returns INTENT_NOT_ACTIVE when intent is expired', async () => {
      const { service, repository } = makeDeps();
      const user = makeUser();
      const expired = makeIntent(user._id, { expiresAt: new Date(Date.now() - 1000) });
      repository.findById.mockResolvedValue(expired);

      await expect(service.renew(user, expired._id.toString())).rejects.toMatchObject({
        code: 'INTENT_NOT_ACTIVE',
      });
    });

    it('extends expiresAt by 30 min, increments renewCount, and emits onIntentRenewed', async () => {
      const { service, repository, events } = makeDeps();
      const user = makeUser();
      const intent = makeIntent(user._id);
      const renewed = makeIntent(user._id, { _id: intent._id, renewCount: 1 });
      repository.findById.mockResolvedValue(intent);
      repository.renewActive.mockResolvedValue(renewed);

      const dto = await service.renew(user, intent._id.toString());

      expect(dto.renewCount).toBe(1);
      expect(events.onIntentRenewed).toHaveBeenCalledWith(renewed);
    });
  });

  describe('stop', () => {
    it('returns NOT_FOUND for non-existent intent', async () => {
      const { service, repository } = makeDeps();
      repository.findById.mockResolvedValue(null);

      await expect(service.stop(makeUser(), new Types.ObjectId().toString())).rejects.toMatchObject(
        {
          code: 'NOT_FOUND',
        },
      );
    });

    it('stops active intent and emits onIntentStopped', async () => {
      const { service, repository, events } = makeDeps();
      const user = makeUser();
      const intent = makeIntent(user._id);
      const stopped = makeIntent(user._id, {
        _id: intent._id,
        status: 'cancelled',
        location: undefined,
      });
      repository.findById.mockResolvedValue(intent);
      repository.stopActive.mockResolvedValue(stopped);

      await service.stop(user, intent._id.toString());

      expect(repository.stopActive).toHaveBeenCalledWith(intent._id, user._id, expect.any(Date));
      // The removal fan-out gets the pre-stop location back (the stored doc no longer has it).
      expect(events.onIntentStopped).toHaveBeenCalledWith({
        ...stopped,
        location: intent.location,
      });
    });
  });
});
