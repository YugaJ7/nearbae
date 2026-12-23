import { HttpStatus } from '@nestjs/common';
import type { Types } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import {
  activeMembers,
  requireActiveTarget,
  requireHost,
  requireJoiner,
  requireStatus,
} from '../access/group-access';
import type { GroupWrite } from '../group-mutator';
import type { Group, GroupMemberDoc, PaymentMethod, PaymentStatus } from '../group.schema';

/**
 * Member payment rules (state-machines §4, SPEC §13 UPI, ADR 0011, 0019 #7–8, 0034 #3, #7, #8).
 * Pure: every function returns the next members array / a decision, or throws `AppException`.
 * The server never marks a payment confirmed on the joiner's word: only the host's confirm does.
 */

export const REMIND_INTERVAL_MS = 5 * 60_000;
const SETTLED: readonly PaymentStatus[] = ['confirmed', 'cash_agreed'];
const PAID_TO_HOST: readonly PaymentStatus[] = ['sent', 'confirmed', 'cash_agreed'];

function invalid(from: PaymentStatus): AppException {
  return new AppException(
    'PAYMENT_STATE_INVALID',
    `Payment cannot change from ${from}`,
    HttpStatus.CONFLICT,
  );
}

/** Replaces the active entry only: someone who left and rejoined also has an old `left` entry. */
function replaceMember(group: Group, next: GroupMemberDoc): GroupMemberDoc[] {
  return group.members.map((m) =>
    m.state === 'active' && m.userId.equals(next.userId) ? next : m,
  );
}

function paymentWrite(group: Group, next: GroupMemberDoc, actorId: Types.ObjectId): GroupWrite {
  return {
    update: { $set: { members: replaceMember(group, next) } },
    change: { kind: 'payment', actorId, targetId: next.userId },
  };
}

/** Joiner: "I paid" by UPI (`sent`) or "I'll pay cash" (`cash_proposed`). Idempotent. */
export function markPayment(
  group: Group,
  userId: Types.ObjectId,
  method: PaymentMethod,
  now: Date,
): GroupWrite | null {
  requireStatus(group, ['open']);
  const me = requireJoiner(group, userId);
  if (me.shareInr < 1) {
    throw new AppException('SHARE_REQUIRED', 'Add your share first', HttpStatus.CONFLICT);
  }
  const from = me.payment.status;
  if (method === 'upi') {
    if (group.hostUpiId === null) {
      throw new AppException(
        'HOST_HAS_NO_UPI',
        'The host has no UPI ID, pay in cash',
        HttpStatus.CONFLICT,
      );
    }
    if (from === 'sent') return null;
    if (from !== 'pending' && from !== 'cash_proposed') throw invalid(from);
    return paymentWrite(
      group,
      { ...me, payment: { ...me.payment, status: 'sent', method: 'upi', sentAt: now } },
      userId,
    );
  }
  if (from === 'cash_proposed') return null;
  if (from !== 'pending' && from !== 'sent') throw invalid(from);
  return paymentWrite(
    group,
    { ...me, payment: { ...me.payment, status: 'cash_proposed', method: 'cash', sentAt: now } },
    userId,
  );
}

/** Host: confirm a UPI payment (`sent → confirmed`) or agree to cash (`cash_proposed → cash_agreed`). */
export function confirmPayment(
  group: Group,
  hostId: Types.ObjectId,
  targetId: Types.ObjectId,
  now: Date,
): GroupWrite | null {
  requireStatus(group, ['open']);
  requireHost(group, hostId);
  const target = requireJoinerTarget(group, targetId);
  const from = target.payment.status;
  if (SETTLED.includes(from)) return null;
  const to: PaymentStatus | null =
    from === 'sent' ? 'confirmed' : from === 'cash_proposed' ? 'cash_agreed' : null;
  if (to === null) throw invalid(from);
  return paymentWrite(
    group,
    { ...target, payment: { ...target.payment, status: to, confirmedAt: now } },
    hostId,
  );
}

/** Host: "not received" (`sent → pending`) or reject cash (`cash_proposed → pending`). */
export function rejectPayment(
  group: Group,
  hostId: Types.ObjectId,
  targetId: Types.ObjectId,
): GroupWrite | null {
  requireStatus(group, ['open']);
  requireHost(group, hostId);
  const target = requireJoinerTarget(group, targetId);
  const from = target.payment.status;
  if (from === 'pending') return null;
  if (from !== 'sent' && from !== 'cash_proposed') throw invalid(from);
  return paymentWrite(
    group,
    {
      ...target,
      payment: {
        ...target.payment,
        status: 'pending',
        method: null,
        sentAt: null,
        confirmedAt: null,
      },
    },
    hostId,
  );
}

/**
 * Host: payment reminder (ADR 0034 #8). Returns the members array with `lastRemindedAt` set; the
 * caller writes it **without** a version bump (not snapshot-visible) and sends the push.
 */
export function remindPayment(
  group: Group,
  hostId: Types.ObjectId,
  targetId: Types.ObjectId,
  now: Date,
): GroupMemberDoc[] {
  requireStatus(group, ['open']);
  requireHost(group, hostId);
  const target = requireJoinerTarget(group, targetId);
  const from = target.payment.status;
  if (from !== 'pending' && from !== 'cash_proposed') throw invalid(from);
  const last = target.payment.lastRemindedAt;
  if (last !== null && now.getTime() - last.getTime() < REMIND_INTERVAL_MS) {
    throw new AppException(
      'REMIND_TOO_SOON',
      'You reminded them a moment ago',
      HttpStatus.TOO_MANY_REQUESTS,
    );
  }
  return replaceMember(group, { ...target, payment: { ...target.payment, lastRemindedAt: now } });
}

/** ADR 0019 #7: the host can change only while no joiner has paid this host. */
export function isHostChangeLocked(group: Group): boolean {
  return activeMembers(group).some(
    (m) => m.role === 'joiner' && PAID_TO_HOST.includes(m.payment.status),
  );
}

/**
 * Guards for "Order placed" (SPEC §13, state-machines §3, ADR 0034 #4): ≥ 2 active members, every
 * active joiner has items, no unresolved unavailable item, every joiner settled.
 */
export function assertReadyToOrder(group: Group): void {
  const active = activeMembers(group);
  if (active.length < 2) {
    throw new AppException('NOT_ENOUGH_MEMBERS', 'Wait for someone to join', HttpStatus.CONFLICT);
  }
  const joiners = active.filter((m) => m.role === 'joiner');
  if (joiners.some((m) => m.items.length === 0)) {
    throw new AppException(
      'ITEMS_MISSING',
      'Everyone needs to add their items',
      HttpStatus.CONFLICT,
    );
  }
  if (joiners.some((m) => m.itemUnavailable)) {
    throw new AppException(
      'ITEM_UNAVAILABLE_UNRESOLVED',
      'An unavailable item is not resolved yet',
      HttpStatus.CONFLICT,
    );
  }
  if (joiners.some((m) => !SETTLED.includes(m.payment.status))) {
    throw new AppException(
      'PAYMENTS_NOT_SETTLED',
      'Every payment must be confirmed first',
      HttpStatus.CONFLICT,
    );
  }
}

function requireJoinerTarget(group: Group, targetId: Types.ObjectId): GroupMemberDoc {
  const target = requireActiveTarget(group, targetId);
  if (target.role !== 'joiner') throw invalid(target.payment.status);
  return target;
}
