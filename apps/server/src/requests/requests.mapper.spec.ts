import { Types } from 'mongoose';

import type { NearbyAuthor } from '../nearby/nearby.mapper';
import type { Request } from './request.schema';
import { toRequestDto } from './requests.mapper';

describe('toRequestDto', () => {
  const fromUserId = new Types.ObjectId();
  const toUserId = new Types.ObjectId();
  const fromIntentId = new Types.ObjectId();
  const toIntentId = new Types.ObjectId();
  const requestId = new Types.ObjectId();
  const now = new Date('2026-12-08T21:04:00.000Z');
  const expiresAt = new Date('2026-12-08T21:05:00.000Z');

  const baseRequest: Request = {
    _id: requestId,
    fromUserId,
    toUserId,
    fromIntentId,
    toIntentId,
    platform: 'blinkit',
    fromCartValueInr: 80,
    fromGapInr: 119,
    distanceM: 30,
    groupId: null,
    status: 'pending',
    cancelReason: null,
    expiresAt,
    respondedAt: null,
    purgeAt: new Date(expiresAt.getTime() + 86_400_000),
    createdAt: now,
    updatedAt: now,
  };

  const authors = new Map<string, NearbyAuthor>([
    [
      fromUserId.toString(),
      {
        _id: fromUserId,
        name: 'Aditi',
        avatar: { type: 'initial', value: 'blue' },
        stats: { ratingUp: 12, ratingDown: 0, ordersPooled: 2, feesSavedInr: 0 },
      },
    ],
    [
      toUserId.toString(),
      {
        _id: toUserId,
        name: 'Neha',
        avatar: { type: 'preset', value: 'fox' },
        stats: { ratingUp: 5, ratingDown: 0, ordersPooled: 1, feesSavedInr: 0 },
      },
    ],
  ]);

  it('maps the sender snapshot and never exposes intent ids', () => {
    const dto = toRequestDto(baseRequest, authors);

    expect(dto).toEqual({
      id: requestId.toString(),
      from: {
        id: fromUserId.toString(),
        name: 'Aditi',
        avatar: { type: 'initial', value: 'blue' },
        ratingUp: 12,
        ratingDown: 0,
        verifiedCircleName: null,
      },
      to: {
        id: toUserId.toString(),
        name: 'Neha',
        avatar: { type: 'preset', value: 'fox' },
        ratingUp: 5,
        ratingDown: 0,
        verifiedCircleName: null,
      },
      platform: 'blinkit',
      fromCartValueInr: 80,
      fromGapInr: 119,
      distanceM: 30,
      groupId: null,
      joinedImmediately: false,
      status: 'pending',
      cancelReason: null,
      expiresAt: expiresAt.toISOString(),
      respondedAt: null,
      createdAt: now.toISOString(),
    });
    expect(dto).not.toHaveProperty('fromIntentId');
    expect(dto).not.toHaveProperty('toIntentId');
  });

  it('maps an immediate join with groupId and respondedAt', () => {
    const groupId = new Types.ObjectId();
    const respondedAt = new Date('2026-12-08T21:04:15.000Z');
    const dto = toRequestDto(
      { ...baseRequest, groupId, status: 'accepted', respondedAt, joinedImmediately: true },
      authors,
    );

    expect(dto.joinedImmediately).toBe(true);
    expect(dto.groupId).toBe(groupId.toString());
    expect(dto.respondedAt).toBe(respondedAt.toISOString());
  });

  it('never reveals a block: cancelReason blocked is shown as intent_ended', () => {
    const blocked: Request = { ...baseRequest, status: 'cancelled', cancelReason: 'blocked' };

    expect(toRequestDto(blocked, new Map()).cancelReason).toBe('intent_ended');
    expect(toRequestDto({ ...blocked, cancelReason: 'group_full' }, new Map()).cancelReason).toBe(
      'group_full',
    );
  });

  it('falls back for missing authors', () => {
    const dto = toRequestDto(baseRequest, new Map());

    expect(dto.from.name).toBe('Deleted user');
    expect(dto.to.name).toBe('Deleted user');
  });
});
