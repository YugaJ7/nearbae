import { Types } from 'mongoose';

import type { User } from '../user.schema';

/** A fully populated active user as `.lean()` returns it, for unit tests. */
export function storedUser(overrides: Partial<User> = {}): User {
  const now = new Date('2026-12-10T00:00:00Z');
  return {
    _id: new Types.ObjectId(),
    firebaseUid: 'uid-1',
    email: 'aditi@abes.ac.in',
    emailDomain: 'abes.ac.in',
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
      womenOnlyRadar: false,
      verifiedOnly: false,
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
