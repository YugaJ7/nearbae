import type { Group } from '../../groups/group.schema';
import { MAX_GROUP_MEMBERS } from '../../groups/group.schema';
import type { Intent } from '../../intents/intent.schema';
import { firstNameOf, GROUP_FIRST_NAMES_MAX, type NearbyGroupSummary } from '../nearby.mapper';

/** Group statuses that still recruit, so they show on Nearby (ADR 0033 #4). */
export const RECRUITING_GROUP_STATUSES = ['open', 'host_needed'] as const;

/** Fields of a group the Nearby blip needs. */
export type GroupForNearby = Pick<
  Group,
  '_id' | 'status' | 'activeCount' | 'members' | 'hostId' | 'freeDeliveryThresholdInr'
>;

/** True while the group recruits and has room (a group with 4 members is never shown). */
export function isRecruiting(group: GroupForNearby): boolean {
  return (
    (RECRUITING_GROUP_STATUSES as readonly string[]).includes(group.status) &&
    group.activeCount < MAX_GROUP_MEMBERS
  );
}

export function activeMemberIds(group: Pick<Group, 'members'>): string[] {
  return group.members.filter((m) => m.state === 'active').map((m) => m.userId.toHexString());
}

/** A member's account standing, as far as Nearby cares (`status`, `moderation.hiddenFromNearby`). */
export interface MemberStanding {
  readonly status?: string;
  readonly moderation?: { readonly hiddenFromNearby?: boolean };
}

/** The user projection that carries a {@link MemberStanding}. */
export const MEMBER_STANDING_PROJECTION = { status: 1, moderation: 1 } as const;

/**
 * True when any active member is unknown (deleted), not `active`, or hidden by moderation. Such a
 * group is hidden as a whole from every viewer, so a moderated member never leaks via the blip.
 */
export function hasHiddenMember(
  group: Pick<Group, 'members'>,
  standingById: ReadonlyMap<string, MemberStanding>,
): boolean {
  return activeMemberIds(group).some((id) => {
    const standing = standingById.get(id);
    return (
      standing === undefined ||
      standing.status !== 'active' ||
      standing.moderation?.hiddenFromNearby === true
    );
  });
}

/**
 * Combined cart = sum of the active members' carts; remaining gap = the highest member threshold
 * (cart + gap, kept on the group) minus the combined cart, never below 0 (ADR 0033 #4).
 */
export function summariseGroup(
  group: GroupForNearby,
  namesById: ReadonlyMap<string, string | undefined>,
): NearbyGroupSummary {
  const active = group.members.filter((m) => m.state === 'active');
  const combinedCartInr = active.reduce((sum, m) => sum + m.cartValueInr, 0);
  const threshold = group.freeDeliveryThresholdInr ?? combinedCartInr;
  return {
    groupId: group._id.toHexString(),
    memberCount: active.length,
    memberFirstNames: active
      .slice(0, GROUP_FIRST_NAMES_MAX)
      .map((m) => firstNameOf(namesById.get(m.userId.toHexString()))),
    combinedCartInr,
    remainingGapInr: Math.max(0, threshold - combinedCartInr),
    hasHost: group.hostId !== null,
  };
}

/** One member intent seen from one viewer. */
export interface MemberSighting {
  readonly intent: Intent;
  readonly distanceM: number;
}

/** The group's blip for one viewer: the closest distance and a stable anchor (oldest intent). */
export interface GroupSighting {
  readonly anchor: Intent;
  readonly distanceM: number;
}

/** Folds every visible member intent of one group into one sighting. */
export function foldSightings(sightings: readonly MemberSighting[]): GroupSighting | null {
  let best: GroupSighting | null = null;
  for (const s of sightings) {
    if (best === null) {
      best = { anchor: s.intent, distanceM: s.distanceM };
      continue;
    }
    const anchor: Intent =
      s.intent._id.toHexString() < best.anchor._id.toHexString() ? s.intent : best.anchor;
    best = { anchor, distanceM: Math.min(best.distanceM, s.distanceM) };
  }
  return best;
}
