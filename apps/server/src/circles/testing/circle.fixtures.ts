import { Types } from 'mongoose';

import type { Circle } from '../circle.schema';
import type { Membership } from '../membership.schema';

/** A stored circle document as `.lean()` returns it, for unit tests. */
export function storedCircle(overrides: Partial<Circle> = {}): Circle {
  const now = new Date('2026-12-10T00:00:00Z');
  const creatorId = overrides.createdBy ?? new Types.ObjectId();
  return {
    _id: new Types.ObjectId(),
    name: 'ABES Boys Hostel B',
    type: 'hostel',
    city: 'Ghaziabad',
    location: { type: 'Point', coordinates: [77.4465, 28.6331] },
    landmark: 'Near gate 2',
    inviteCode: '7KQ2M9XR',
    emailDomains: [],
    womenOnly: false,
    adminIds: [creatorId],
    memberCount: 1,
    status: 'active',
    createdBy: creatorId,
    createdAt: now,
    updatedAt: now,
    ...overrides,
  };
}

/** A stored membership document as `.lean()` returns it, for unit tests. */
export function storedMembership(overrides: Partial<Membership> = {}): Membership {
  const now = new Date('2026-12-10T00:00:00Z');
  return {
    _id: new Types.ObjectId(),
    userId: new Types.ObjectId(),
    circleId: new Types.ObjectId(),
    role: 'member',
    verifiedBy: 'code',
    createdAt: now,
    updatedAt: now,
    ...overrides,
  };
}
