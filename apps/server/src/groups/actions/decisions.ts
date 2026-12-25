import { HttpStatus } from '@nestjs/common';
import type { Types } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import {
  notFound,
  requireActiveMember,
  requireActiveTarget,
  requireHost,
  requireStatus,
} from '../access/group-access';
import type { GroupWrite } from '../group-mutator';
import {
  type Group,
  type GroupItem,
  type GroupMemberDoc,
  MAX_SHARE_INR,
  type MemberPayment,
  type PaymentStatus,
} from '../group.schema';
import { assertReadyToOrder, isHostChangeLocked } from '../payments/payment-rules';

/**
 * Payments that were sent to, proposed to or settled with someone. They go back to `pending` when
 * the share changes or a new host takes over (state-machines §4; ADR 0034 #3, notes 2026-12-23).
 */
const RESETTABLE: readonly PaymentStatus[] = ['sent', 'cash_proposed', 'confirmed', 'cash_agreed'];

/** `$set` fields (relative to a member) that put a payment back to `pending`. */
const PAYMENT_RESET_FIELDS: Readonly<Record<string, unknown>> = {
  'payment.status': 'pending',
  'payment.method': null,
  'payment.sentAt': null,
  'payment.confirmedAt': null,
};

const HOST_PAYMENT: MemberPayment = {
  status: 'not_applicable',
  method: null,
  sentAt: null,
  confirmedAt: null,
  lastRemindedAt: null,
};

const DEMOTED_HOST_PAYMENT: MemberPayment = { ...HOST_PAYMENT, status: 'pending' };

type MemberFields = Readonly<Record<string, unknown>>;

/**
 * `$set` entries for one member addressed by array index. Decisions never rewrite the whole
 * `members` array, so the unversioned payment-reminder write (`lastRemindedAt`) is never
 * overwritten. Indexes are stable under the mutator's version guard: members are only appended.
 */
function memberEntries(index: number, fields: MemberFields): [string, unknown][] {
  return Object.entries(fields).map(([path, value]) => [`members.${String(index)}.${path}`, value]);
}

function memberPaths(index: number, fields: MemberFields): Record<string, unknown> {
  return Object.fromEntries(memberEntries(index, fields));
}

/** Array index of the user's active entry (someone who left and rejoined has two entries). */
function activeIndex(group: Group, userId: Types.ObjectId): number {
  const index = group.members.findIndex((m) => m.state === 'active' && m.userId.equals(userId));
  if (index < 0) throw notFound();
  return index;
}

/** What changes for one member when a new host takes over (state-machines §3, §4). */
function hostChangeFields(member: GroupMemberDoc, isNewHost: boolean): MemberFields {
  if (isNewHost) return { role: 'host', payment: HOST_PAYMENT };
  if (member.role === 'host') return { role: 'joiner', payment: DEMOTED_HOST_PAYMENT };
  if (member.state === 'active' && RESETTABLE.includes(member.payment.status)) {
    return PAYMENT_RESET_FIELDS;
  }
  return {};
}

/**
 * Become host (state-machines §3): allowed in `host_needed` (→ `open`) or in `open` when no
 * joiner has paid the current host (`HOST_CHANGE_LOCKED`). Re-pins `hostUpiId`. The new host's
 * payment becomes `not_applicable`; every other active member's `sent` / `cash_proposed` /
 * `confirmed` / `cash_agreed` payment goes back to `pending` (it was with the previous host).
 */
export function decideBecomeHost(
  group: Group,
  userId: Types.ObjectId,
  hostUpiId: string | null,
): GroupWrite | null {
  requireActiveMember(group, userId);
  requireStatus(group, ['host_needed', 'open']);
  if (group.status === 'open') {
    if (group.hostId !== null && group.hostId.equals(userId)) return null;
    if (isHostChangeLocked(group)) {
      throw new AppException(
        'HOST_CHANGE_LOCKED',
        'Host cannot change after a payment has been sent',
        HttpStatus.CONFLICT,
      );
    }
  }

  const newHostIndex = activeIndex(group, userId);
  const memberSets = Object.fromEntries(
    group.members.flatMap((m, i) => memberEntries(i, hostChangeFields(m, i === newHostIndex))),
  );
  return {
    update: {
      $set: {
        status: 'open',
        hostId: userId,
        hostUpiId,
        hostNeededSince: null,
        hostNudgeSentAt: null,
        ...memberSets,
      },
    },
    change: { kind: 'host_changed', actorId: userId },
  };
}

/**
 * Any active member sets the text-only meeting point in every live status. Re-sending the same
 * label and note is a no-op (no write, no event, no system message).
 */
export function decideSetMeetingPoint(
  group: Group,
  userId: Types.ObjectId,
  input: { readonly label: string; readonly note?: string | null },
  now: Date,
): GroupWrite | null {
  requireActiveMember(group, userId);
  requireStatus(group, ['host_needed', 'open', 'ordered']);
  const label = input.label.trim();
  const trimmedNote = input.note?.trim() ?? '';
  const note = trimmedNote.length > 0 ? trimmedNote : null;
  const current = group.meetingPoint;
  if (current !== null && current.label === label && current.note === note) return null;
  return {
    update: { $set: { meetingPoint: { label, note, setBy: userId, setAt: now } } },
    change: { kind: 'meeting_point', actorId: userId },
  };
}

/** `PUT …/members/me/items`: the write, and whether a share the others already saw changed. */
export interface MyItemsDecision {
  readonly write: GroupWrite;
  /** A share that was already set changed (never the first entry): post `share_changed`. */
  readonly shareChanged: boolean;
}

/**
 * Replaces the caller's items and `shareInr` (default: the sum of item amounts; ADR 0034 #3) and
 * clears `itemUnavailable`. A changed share puts an in-flight or settled payment back to `pending`
 * (state-machines §4); the difference is settled outside the app. Allowed in `host_needed` or `open`.
 */
export function decideSetMyItems(
  group: Group,
  userId: Types.ObjectId,
  items: readonly GroupItem[],
  shareInrOverride?: number,
): MyItemsDecision {
  const me = requireActiveMember(group, userId);
  requireStatus(group, ['host_needed', 'open']);

  const computedShare = items.reduce((sum, item) => sum + (item.amountInr ?? 0), 0);
  const nextShare = shareInrOverride ?? computedShare;
  if (nextShare > MAX_SHARE_INR) {
    throw new AppException(
      'VALIDATION_FAILED',
      `shareInr cannot exceed ${MAX_SHARE_INR}`,
      HttpStatus.BAD_REQUEST,
    );
  }

  const paymentReset = nextShare !== me.shareInr && RESETTABLE.includes(me.payment.status);
  const fields: MemberFields = {
    items: [...items],
    shareInr: nextShare,
    itemUnavailable: false,
    ...(paymentReset ? PAYMENT_RESET_FIELDS : {}),
  };
  return {
    write: {
      update: { $set: memberPaths(activeIndex(group, userId), fields) },
      change: { kind: 'items_changed', actorId: userId },
    },
    shareChanged: me.shareInr > 0 && nextShare !== me.shareInr,
  };
}

/** Host marks an active joiner's item as unavailable in `open` (ADR 0034 #11). */
export function decideMarkItemUnavailable(
  group: Group,
  hostId: Types.ObjectId,
  targetId: Types.ObjectId,
): GroupWrite | null {
  requireStatus(group, ['open']);
  requireHost(group, hostId);
  const target = requireActiveTarget(group, targetId);
  if (target.role !== 'joiner') {
    throw new AppException('NOT_FOUND', 'Joiner not found', HttpStatus.NOT_FOUND);
  }
  if (target.itemUnavailable) return null;
  return {
    update: { $set: memberPaths(activeIndex(group, targetId), { itemUnavailable: true }) },
    change: { kind: 'item_unavailable', actorId: hostId, targetId },
  };
}

/** Host marks order placed (`open` → `ordered`) after `assertReadyToOrder`. */
export function decideMarkOrderPlaced(group: Group, hostId: Types.ObjectId, now: Date): GroupWrite {
  requireStatus(group, ['open']);
  requireHost(group, hostId);
  assertReadyToOrder(group);
  return {
    update: { $set: { status: 'ordered', orderPlacedAt: now, remindersSent: 0 } },
    change: { kind: 'order_placed', actorId: hostId },
  };
}

/** Active member marks their order received in `ordered` (state-machines §3). */
export function decideMarkReceived(group: Group, userId: Types.ObjectId, now: Date): GroupWrite {
  const me = requireActiveMember(group, userId);
  requireStatus(group, ['ordered'], 'GROUP_NOT_ORDERED');
  if (me.receivedAt !== null) {
    throw new AppException(
      'ALREADY_RECEIVED',
      'You already marked this order received',
      HttpStatus.CONFLICT,
    );
  }
  return {
    update: { $set: memberPaths(activeIndex(group, userId), { receivedAt: now }) },
    change: { kind: 'received', actorId: userId },
  };
}

/**
 * A suspended or deleted member of an `ordered` group counts as received, so the others can still
 * close it (ADR 0036). Their UPI ID leaves the snapshot: every payment was settled before the order.
 * `null` when there is nothing to change.
 */
export function decideSettleClosedAccount(
  group: Group,
  userId: Types.ObjectId,
  now: Date,
): GroupWrite | null {
  const me = requireActiveMember(group, userId);
  if (group.status !== 'ordered' || me.receivedAt !== null) return null;
  const wasHost = group.hostId?.equals(userId) === true;
  return {
    update: {
      $set: {
        ...memberPaths(activeIndex(group, userId), { receivedAt: now }),
        ...(wasHost ? { hostUpiId: null } : {}),
      },
    },
    change: { kind: 'received', actorId: userId },
  };
}
