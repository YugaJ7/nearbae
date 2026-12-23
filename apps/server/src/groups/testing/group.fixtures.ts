import { Types } from 'mongoose';

import type { Group, GroupMemberDoc, MemberPayment } from '../group.schema';

const FIXTURE_NOW = new Date('2026-12-18T20:00:00.000Z');

/** A payment sub-document with every Phase 6 field (test helper). */
export function paymentFixture(overrides: Partial<MemberPayment> = {}): MemberPayment {
  return {
    status: 'pending',
    method: null,
    sentAt: null,
    confirmedAt: null,
    lastRemindedAt: null,
    ...overrides,
  };
}

/** An active joiner by default; override any field (test helper). */
export function memberFixture(overrides: Partial<GroupMemberDoc> = {}): GroupMemberDoc {
  const role = overrides.role ?? 'joiner';
  return {
    userId: new Types.ObjectId(),
    role,
    state: 'active',
    items: [],
    shareInr: 0,
    cartValueInr: 120,
    gapInr: 79,
    feeSavedInr: 30,
    payment: paymentFixture({ status: role === 'host' ? 'not_applicable' : 'pending' }),
    itemUnavailable: false,
    receivedAt: null,
    joinedAt: FIXTURE_NOW,
    leftAt: null,
    ...overrides,
  };
}

/** A `host_needed` match group of the given members (two joiners by default) (test helper). */
export function groupFixture(overrides: Partial<Group> = {}): Group {
  const members = overrides.members ?? [memberFixture(), memberFixture()];
  return {
    _id: new Types.ObjectId(),
    origin: 'match',
    platform: 'blinkit',
    hostId: null,
    hostUpiId: null,
    members,
    activeCount: members.filter((m) => m.state === 'active').length,
    status: 'host_needed',
    version: 1,
    freeDeliveryThresholdInr: 199,
    hostNeededSince: FIXTURE_NOW,
    hostNudgeSentAt: null,
    meetingPoint: null,
    orderPlacedAt: null,
    remindersSent: 0,
    closeReason: null,
    createdAt: FIXTURE_NOW,
    updatedAt: FIXTURE_NOW,
    ...overrides,
  };
}
