import { Types } from 'mongoose';

import type { Group } from './group.schema';
import { toGroupDto } from './groups.mapper';
import type { NearbyAuthor } from '../nearby/nearby.mapper';

describe('toGroupDto', () => {
  const hostId = new Types.ObjectId();
  const joinerId = new Types.ObjectId();
  const groupId = new Types.ObjectId();
  const now = new Date('2026-12-08T21:04:10.000Z');

  const authors = new Map<string, NearbyAuthor>([
    [
      hostId.toString(),
      {
        _id: hostId,
        name: 'Neha',
        avatar: { type: 'preset', value: 'fox' },
        stats: { ratingUp: 5, ratingDown: 0, ordersPooled: 3, feesSavedInr: 0 },
      },
    ],
    [
      joinerId.toString(),
      {
        _id: joinerId,
        name: 'Aditi',
        avatar: { type: 'initial', value: 'blue' },
        stats: { ratingUp: 2, ratingDown: 0, ordersPooled: 1, feesSavedInr: 0 },
      },
    ],
  ]);

  it('maps an open group with hostUpiId, active members totalInr, and omits readOnlyUntil', () => {
    const group: Group = {
      _id: groupId,
      origin: 'match',
      platform: 'blinkit',
      hostId,
      hostUpiId: 'neha@oksbi',
      members: [
        {
          userId: hostId,
          role: 'host',
          state: 'active',
          items: [],
          cartValueInr: 0,
          gapInr: 0,
          shareInr: 140,
          feeSavedInr: 0,
          payment: {
            status: 'not_applicable',
            method: null,
            sentAt: null,
            confirmedAt: null,
            lastRemindedAt: null,
          },
          itemUnavailable: false,
          receivedAt: null,
          joinedAt: now,
          leftAt: null,
        },
        {
          userId: joinerId,
          role: 'joiner',
          state: 'active',
          items: [{ name: 'Milk', quantity: 1, amountInr: 34 }],
          cartValueInr: 34,
          gapInr: 0,
          shareInr: 34,
          feeSavedInr: 0,
          payment: {
            status: 'pending',
            method: null,
            sentAt: null,
            confirmedAt: null,
            lastRemindedAt: null,
          },
          itemUnavailable: false,
          receivedAt: null,
          joinedAt: now,
          leftAt: null,
        },
      ],
      activeCount: 2,
      status: 'open',
      version: 1,
      freeDeliveryThresholdInr: 199,
      hostNeededSince: null,
      hostNudgeSentAt: null,
      meetingPoint: null,
      orderPlacedAt: null,
      remindersSent: 0,
      closeReason: null,
      createdAt: now,
      updatedAt: now,
    };

    const dto = toGroupDto(group, authors);

    expect(dto.id).toBe(groupId.toString());
    expect(dto.hostId).toBe(hostId.toString());
    expect(dto.hostUpiId).toBe('neha@oksbi');
    expect(dto.totalInr).toBe(174);
    expect(dto.members).toHaveLength(2);
    expect(dto.members[1]?.items).toEqual([{ name: 'Milk', quantity: 1, amountInr: 34 }]);
    expect(dto).not.toHaveProperty('readOnlyUntil');
  });

  it('maps a host_needed group with null hostId, hostNeededSince set, and fallback author', () => {
    const group: Group = {
      _id: groupId,
      origin: 'match',
      platform: 'zepto',
      hostId: null,
      hostUpiId: null,
      members: [
        {
          userId: joinerId,
          role: 'joiner',
          state: 'active',
          items: [],
          cartValueInr: 0,
          gapInr: 0,
          shareInr: 50,
          feeSavedInr: 0,
          payment: {
            status: 'pending',
            method: null,
            sentAt: null,
            confirmedAt: null,
            lastRemindedAt: null,
          },
          itemUnavailable: false,
          receivedAt: now,
          joinedAt: now,
          leftAt: now,
        },
      ],
      activeCount: 1,
      status: 'host_needed',
      version: 1,
      freeDeliveryThresholdInr: null,
      hostNeededSince: now,
      hostNudgeSentAt: null,
      meetingPoint: null,
      orderPlacedAt: null,
      remindersSent: 0,
      closeReason: null,
      createdAt: now,
      updatedAt: now,
    };

    const dto = toGroupDto(group, new Map());

    expect(dto.hostId).toBeNull();
    expect(dto.hostUpiId).toBeNull();
    expect(dto.hostNeededSince).toBe(now.toISOString());
    expect(dto.members[0]?.user.name).toBe('Deleted user');
    expect(dto.members[0]?.receivedAt).toBe(now.toISOString());
    expect(dto.members[0]?.leftAt).toBe(now.toISOString());
  });
});
