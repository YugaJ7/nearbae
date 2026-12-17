import { HttpStatus } from '@nestjs/common';
import type { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { type Group, MAX_GROUP_MEMBERS } from '../groups/group.schema';
import { isRecruiting } from '../nearby/visibility/nearby-entries';

/**
 * Who joins whom when a pending request is accepted (ADR 0033 #3–#5). Pure, so the rules are
 * unit-testable. A new group never has a host; the members pick one in Phase 6.
 */
export type MembershipPlan =
  | { readonly kind: 'create' }
  | {
      readonly kind: 'join';
      readonly groupId: Types.ObjectId;
      /** The side that joins the other side's group. */
      readonly joinerSide: 'from' | 'to';
    };

export interface PlanParty {
  readonly activeGroupId?: Types.ObjectId | null;
  /** True when this party is the host of `activeGroupId`. */
  readonly hostsActiveGroup: boolean;
}

export function alreadyInGroup(): AppException {
  return new AppException('ALREADY_IN_GROUP', "You're already in a group", HttpStatus.CONFLICT);
}

/**
 * Internal signal (never sent to clients): an immediate join lost the race against a host being
 * chosen. The caller falls back to a pending request to that host (ADR 0033 #5).
 */
export class HostAssignedError extends Error {
  constructor(readonly hostId: Types.ObjectId) {
    super('group now has a host');
    this.name = 'HostAssignedError';
  }
}

export function groupFull(): AppException {
  return new AppException('GROUP_FULL', 'That group is full', HttpStatus.CONFLICT, {
    max: MAX_GROUP_MEMBERS,
  });
}

/**
 * - Nobody in a group → create a `host_needed` group.
 * - One side hosts a group → the other side joins it (only a host can accept for a group).
 * - Both in groups, or one in a group it does not host → `ALREADY_IN_GROUP`.
 */
export function planMembership(from: PlanParty, to: PlanParty): MembershipPlan {
  const fromGroup = from.activeGroupId ?? null;
  const toGroup = to.activeGroupId ?? null;
  if (fromGroup !== null && toGroup !== null) throw alreadyInGroup();
  if (toGroup !== null) {
    if (!to.hostsActiveGroup) throw alreadyInGroup();
    return { kind: 'join', groupId: toGroup, joinerSide: 'from' };
  }
  if (fromGroup !== null) {
    if (!from.hostsActiveGroup) throw alreadyInGroup();
    return { kind: 'join', groupId: fromGroup, joinerSide: 'to' };
  }
  return { kind: 'create' };
}

/** How `POST /v1/requests` handles one target (ADR 0033 #5, #6). */
export type SendRoute =
  /** A normal 60 s pending request to the target; `groupId` set when the sender hosts a group. */
  | { readonly kind: 'person'; readonly groupId: Types.ObjectId | null }
  /** The target's group has no host: the sender joins at once. */
  | { readonly kind: 'join'; readonly groupId: Types.ObjectId }
  /** The target's group has a host: a pending request to the host. */
  | { readonly kind: 'host'; readonly groupId: Types.ObjectId; readonly hostId: Types.ObjectId };

export type RoutableGroup = Pick<
  Group,
  '_id' | 'status' | 'activeCount' | 'members' | 'hostId' | 'freeDeliveryThresholdInr'
>;

/**
 * `targetGroup` is the group of the target intent (`null` when it has no `groupId`).
 * - Sender in a group: may only recruit for a group they host, and never into another group.
 * - Target group full or no longer recruiting → `GROUP_FULL`.
 */
export function planSend(sender: PlanParty, targetGroup: RoutableGroup | null): SendRoute {
  const senderGroup = sender.activeGroupId ?? null;
  if (targetGroup === null) {
    if (senderGroup !== null && !sender.hostsActiveGroup) throw alreadyInGroup();
    return { kind: 'person', groupId: senderGroup };
  }
  if (senderGroup !== null) throw alreadyInGroup();
  if (!isRecruiting(targetGroup)) throw groupFull();
  if (targetGroup.hostId === null) return { kind: 'join', groupId: targetGroup._id };
  return { kind: 'host', groupId: targetGroup._id, hostId: targetGroup.hostId };
}
