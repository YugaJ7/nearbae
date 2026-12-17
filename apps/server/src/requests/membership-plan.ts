import { HttpStatus } from '@nestjs/common';
import type { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { Intent } from '../intents/intent.schema';

/** Who joins whom when a request is accepted (ADR 0032 #2–#4). Pure, so the rules are unit-testable. */
export type MembershipPlan =
  | {
      readonly kind: 'create';
      /** `from` / `to` side whose intent is `ordering`; `null` when both are `need_item` (host_needed). */
      readonly hostSide: 'from' | 'to' | null;
    }
  | {
      readonly kind: 'join';
      readonly groupId: Types.ObjectId;
      /** The side that joins the other side's open group. */
      readonly joinerSide: 'from' | 'to';
    };

export interface PlanParty {
  readonly activeGroupId?: Types.ObjectId | null;
  readonly intent: Pick<Intent, 'mode' | 'groupId'>;
}

export function alreadyInGroup(): AppException {
  return new AppException('ALREADY_IN_GROUP', "You're already in a group", HttpStatus.CONFLICT);
}

/** True when this party hosts `groupId` with a live recruiting intent (only hosts' intents carry `groupId`). */
function hostsOwnGroup(party: PlanParty): party is PlanParty & { activeGroupId: Types.ObjectId } {
  const groupId = party.activeGroupId;
  return groupId != null && party.intent.groupId != null && party.intent.groupId.equals(groupId);
}

/**
 * - Nobody in a group → create one. The `ordering` side hosts (the receiver if both order); two
 *   `need_item` intents start `host_needed`.
 * - One side hosts an open group with room → the other side joins it.
 * - Both in groups, or one in a group it does not host → `ALREADY_IN_GROUP`.
 */
export function planMembership(from: PlanParty, to: PlanParty): MembershipPlan {
  const fromInGroup = from.activeGroupId != null;
  const toInGroup = to.activeGroupId != null;
  if (fromInGroup && toInGroup) throw alreadyInGroup();
  if (toInGroup) {
    if (!hostsOwnGroup(to)) throw alreadyInGroup();
    return { kind: 'join', groupId: to.activeGroupId, joinerSide: 'from' };
  }
  if (fromInGroup) {
    if (!hostsOwnGroup(from)) throw alreadyInGroup();
    return { kind: 'join', groupId: from.activeGroupId, joinerSide: 'to' };
  }
  if (to.intent.mode === 'ordering') return { kind: 'create', hostSide: 'to' };
  if (from.intent.mode === 'ordering') return { kind: 'create', hostSide: 'from' };
  return { kind: 'create', hostSide: null };
}
