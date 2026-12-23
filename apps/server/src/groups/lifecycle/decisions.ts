import { HttpStatus } from '@nestjs/common';
import type { Types } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import {
  activeMembers,
  notFound,
  requireActiveMember,
  requireStatus,
} from '../access/group-access';
import type { GroupWrite } from '../group-mutator';
import {
  type Group,
  type GroupMemberDoc,
  MAX_GROUP_MEMBERS,
  type PaymentStatus,
} from '../group.schema';

/** UPI money a (former) host holds for someone who will not be served by them any more. */
export interface RefundsDue {
  readonly hostId: Types.ObjectId;
  readonly payers: readonly { readonly userId: Types.ObjectId; readonly amountInr: number }[];
}

export type LeaveDecision =
  | {
      readonly kind: 'close';
      readonly version: number;
      readonly refundsDue: RefundsDue | null;
    }
  | {
      readonly kind: 'mutate';
      readonly write: GroupWrite;
      /** Whether the leaver was the host. */
      readonly wasHost: boolean;
      readonly refundsDue: RefundsDue | null;
    };

/** Payments made to or agreed with the host; they never carry over to another host (§4). */
const WITH_DEPARTED_HOST: readonly PaymentStatus[] = [
  'sent',
  'cash_proposed',
  'confirmed',
  'cash_agreed',
];
/** UPI money the host already has. Agreed cash changes hands at the handover, so it is not here. */
const MONEY_WITH_HOST: readonly PaymentStatus[] = ['sent', 'confirmed'];

/** Whether the member's UPI payment has already gone to the host. */
export function hasPaidHost(member: GroupMemberDoc): boolean {
  return MONEY_WITH_HOST.includes(member.payment.status);
}

function refundsFor(
  hostId: Types.ObjectId | null,
  members: readonly GroupMemberDoc[],
): RefundsDue | null {
  const payers = members
    .filter(hasPaidHost)
    .map((m) => ({ userId: m.userId, amountInr: m.shareInr }));
  return hostId === null || payers.length === 0 ? null : { hostId, payers };
}

/** Spread over the old payment: resets it but keeps the host reminder throttle `lastRemindedAt`. */
const PENDING_PAYMENT = {
  status: 'pending',
  method: null,
  sentAt: null,
  confirmedAt: null,
} as const;

/**
 * Pure decision for `POST /v1/groups/:groupId/leave` (ADR 0034 #11, state-machines §3, §4).
 * Throws `LEAVE_NOT_ALLOWED` once `ordered`. If the host leaves and anyone remains (even 1 joiner),
 * the group goes to `host_needed`, so they can take over or find more people, and every joiner
 * payment that is `sent`, `cash_proposed`, `confirmed` or `cash_agreed` goes back to `pending`.
 * Otherwise, when fewer than 2 active members would remain, returns `close` so the caller delegates
 * to `GroupCloser.close(..., 'not_enough_members')`. `refundsDue` lists who the host must refund.
 */
export function decideLeave(group: Group, me: GroupMemberDoc, now: Date): LeaveDecision {
  if (group.status === 'ordered') {
    throw new AppException(
      'LEAVE_NOT_ALLOWED',
      'Cannot leave after the order is placed',
      HttpStatus.CONFLICT,
    );
  }
  if (group.status === 'closed') {
    throw notFound();
  }

  const remaining = activeMembers(group).filter((m) => !m.userId.equals(me.userId));
  const wasHost = me.role === 'host' || (group.hostId !== null && group.hostId.equals(me.userId));
  const refundsDue = wasHost ? refundsFor(me.userId, remaining) : refundsFor(group.hostId, [me]);
  const minRemaining = wasHost ? 1 : 2;
  if (remaining.length < minRemaining) {
    return { kind: 'close', version: group.version, refundsDue };
  }

  const nextMembers: GroupMemberDoc[] = group.members.map((member) => {
    if (member.state === 'active' && member.userId.equals(me.userId)) {
      return { ...member, state: 'left', leftAt: now };
    }
    if (
      wasHost &&
      member.state === 'active' &&
      WITH_DEPARTED_HOST.includes(member.payment.status)
    ) {
      return { ...member, payment: { ...member.payment, ...PENDING_PAYMENT } };
    }
    return member;
  });

  if (wasHost) {
    return {
      kind: 'mutate',
      write: {
        update: {
          $set: {
            status: 'host_needed',
            hostId: null,
            hostUpiId: null,
            hostNeededSince: now,
            hostNudgeSentAt: null,
            activeCount: remaining.length,
            members: nextMembers,
          },
        },
        change: { kind: 'host_needed', actorId: me.userId, targetId: me.userId },
      },
      wasHost,
      refundsDue,
    };
  }

  return {
    kind: 'mutate',
    write: {
      update: {
        $set: {
          activeCount: remaining.length,
          members: nextMembers,
        },
      },
      change: { kind: 'member_left', actorId: me.userId, targetId: me.userId },
    },
    wasHost,
    refundsDue,
  };
}

/**
 * Guards of `POST /v1/groups/:groupId/find-more` (ADR 0034 #9): the caller is an active member
 * (404 otherwise, also for a missing group), the group is `host_needed` or `open`
 * (`GROUP_NOT_OPEN`) and has room (`GROUP_FULL`). Returns the caller's member entry.
 */
export function requireFindMoreAllowed(
  group: Group | null,
  userId: Types.ObjectId,
): GroupMemberDoc {
  if (group === null) throw notFound();
  const me = requireActiveMember(group, userId);
  requireStatus(group, ['host_needed', 'open'], 'GROUP_NOT_OPEN');
  if (group.activeCount >= MAX_GROUP_MEMBERS || activeMembers(group).length >= MAX_GROUP_MEMBERS) {
    throw new AppException('GROUP_FULL', 'Group already has 4 members', HttpStatus.CONFLICT);
  }
  return me;
}
