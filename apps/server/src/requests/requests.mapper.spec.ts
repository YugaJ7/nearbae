import { Types } from 'mongoose';

import type { NearbyAuthor } from '../nearby/nearby.mapper';
import type { Request } from './request.schema';
import { type ReceiverIntentSummary, toRequestDto } from './requests.mapper';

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
    fromMode: 'need_item',
    toMode: 'ordering',
    platform: 'blinkit',
    amountInr: 34,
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

  it('maps request with cart impact and overFreeDeliveryInr when receiver crosses threshold', () => {
    const receiverIntents = new Map<string, ReceiverIntentSummary>([
      [
        toIntentId.toString(),
        { _id: toIntentId, cartValueInr: 170, freeDeliveryThresholdInr: 199 },
      ],
    ]);

    const dto = toRequestDto(baseRequest, authors, receiverIntents);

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
      fromMode: 'need_item',
      toMode: 'ordering',
      platform: 'blinkit',
      amountInr: 34,
      distanceM: 30,
      cartBeforeInr: 170,
      cartAfterInr: 204,
      overFreeDeliveryInr: 5,
      groupId: null,
      status: 'pending',
      cancelReason: null,
      expiresAt: expiresAt.toISOString(),
      respondedAt: null,
      createdAt: now.toISOString(),
    });
    expect(dto).not.toHaveProperty('fromIntentId');
    expect(dto).not.toHaveProperty('toIntentId');
  });

  it('returns null overFreeDeliveryInr when threshold is not crossed or not set, and handles respondedAt/groupId', () => {
    const groupId = new Types.ObjectId();
    const respondedAt = new Date('2026-12-08T21:04:15.000Z');
    const receiverIntents = new Map<string, ReceiverIntentSummary>([
      [
        toIntentId.toString(),
        { _id: toIntentId, cartValueInr: 100, freeDeliveryThresholdInr: 199 },
      ],
    ]);

    const dto = toRequestDto(
      {
        ...baseRequest,
        groupId,
        status: 'accepted',
        respondedAt,
      },
      authors,
      receiverIntents,
    );

    expect(dto.cartBeforeInr).toBe(100);
    expect(dto.cartAfterInr).toBe(134);
    expect(dto.overFreeDeliveryInr).toBeNull();
    expect(dto.groupId).toBe(groupId.toString());
    expect(dto.respondedAt).toBe(respondedAt.toISOString());
  });

  it('never reveals a block: cancelReason blocked is shown as intent_ended', () => {
    const blocked: Request = { ...baseRequest, status: 'cancelled', cancelReason: 'blocked' };

    expect(toRequestDto(blocked, new Map(), new Map()).cancelReason).toBe('intent_ended');
    expect(
      toRequestDto({ ...blocked, cancelReason: 'group_full' }, new Map(), new Map()).cancelReason,
    ).toBe('group_full');
  });

  it('returns null cart fields when receiver intent has no cartValueInr and falls back for missing authors', () => {
    const dto = toRequestDto(baseRequest, new Map(), new Map());

    expect(dto.cartBeforeInr).toBeNull();
    expect(dto.cartAfterInr).toBeNull();
    expect(dto.overFreeDeliveryInr).toBeNull();
    expect(dto.from.name).toBe('Deleted user');
    expect(dto.to.name).toBe('Deleted user');
  });
});
