import 'reflect-metadata';
import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';
import { Types } from 'mongoose';

import type { VerifiedIdentity } from '../firebase/identity-verifier';
import type { User } from '../users/user.schema';
import type { OnboardingGate } from '../users/onboarding-gate';
import { NearbyController, NearbyQueryDto } from './nearby.controller';
import type { NearbyResponseDto } from './nearby.mapper';
import { NEARBY_LIMIT_DEFAULT, type NearbyService } from './nearby.service';

function makeIdentity(): VerifiedIdentity {
  return {
    uid: 'firebase-uid-1',
    email: 'user@example.com',
    emailVerified: true,
    signInProvider: 'google.com',
    adminClaim: false,
  };
}

function makeUser(): User {
  const now = new Date('2026-12-14T10:00:00.000Z');
  return {
    _id: new Types.ObjectId(),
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

describe('NearbyController', () => {
  let listNearbyMock: jest.Mock;
  let requireActiveUserMock: jest.Mock;
  let controller: NearbyController;

  beforeEach(() => {
    listNearbyMock = jest.fn();
    requireActiveUserMock = jest.fn();

    const nearbyService = { listNearby: listNearbyMock } as unknown as NearbyService;
    const gate = { requireOnboardedUser: requireActiveUserMock } as unknown as OnboardingGate;

    controller = new NearbyController(nearbyService, gate);
  });

  it('calls NearbyService.listNearby with default limit 20 when query limit is omitted', async () => {
    const identity = makeIdentity();
    const user = makeUser();
    const response = { items: [], pendingOutgoing: 0 } as unknown as NearbyResponseDto;

    requireActiveUserMock.mockResolvedValue(user);
    listNearbyMock.mockResolvedValue(response);

    const result = await controller.listNearby(identity, {});

    expect(requireActiveUserMock).toHaveBeenCalledWith(identity);
    expect(listNearbyMock).toHaveBeenCalledWith(user, NEARBY_LIMIT_DEFAULT);
    expect(NEARBY_LIMIT_DEFAULT).toBe(20);
    expect(result).toBe(response);
  });

  it('calls NearbyService.listNearby with the provided limit', async () => {
    const identity = makeIdentity();
    const user = makeUser();
    const response = { items: [], pendingOutgoing: 0 } as unknown as NearbyResponseDto;

    requireActiveUserMock.mockResolvedValue(user);
    listNearbyMock.mockResolvedValue(response);

    const result = await controller.listNearby(identity, { limit: 5 });

    expect(requireActiveUserMock).toHaveBeenCalledWith(identity);
    expect(listNearbyMock).toHaveBeenCalledWith(user, 5);
    expect(result).toBe(response);
  });

  describe('NearbyQueryDto validation', () => {
    it.each([
      { raw: {}, valid: true },
      { raw: { limit: '1' }, valid: true },
      { raw: { limit: '50' }, valid: true },
      { raw: { limit: '0' }, valid: false },
      { raw: { limit: '51' }, valid: false },
      { raw: { limit: 'abc' }, valid: false },
    ])('validates $raw as valid=$valid', async ({ raw, valid }) => {
      const dto = plainToInstance(NearbyQueryDto, raw);
      const errors = await validate(dto);
      expect(errors.length === 0).toBe(valid);
    });
  });
});
