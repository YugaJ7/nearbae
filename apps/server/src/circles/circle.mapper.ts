import type { Circle } from './circle.schema';
import type { CircleDetailDto, CircleDto } from './circles.dto';
import type { Membership } from './membership.schema';

const COORD_SCALE = 10_000;
const APPROX_DISTANCE_STEP_M = 50;

/** Rounds a latitude or longitude to 4 decimal places (~10–11 m). */
export function roundCoord(value: number): number {
  return Math.round(value * COORD_SCALE) / COORD_SCALE;
}

/** Rounds a distance in metres to the nearest 50 m for public circle search. */
export function roundApproxDistance(distanceM: number): number {
  return Math.round(distanceM / APPROX_DISTANCE_STEP_M) * APPROX_DISTANCE_STEP_M;
}

export interface ToCircleDtoOptions {
  readonly isMember: boolean;
  readonly approxDistanceM?: number | null;
}

/**
 * Maps a stored circle to the public `Circle` shape. Never exposes coordinates, invite code,
 * email domains, admin IDs, or creator ID.
 */
export function toCircleDto(circle: Circle, options: ToCircleDtoOptions): CircleDto {
  return {
    id: circle._id.toString(),
    name: circle.name,
    type: circle.type,
    city: circle.city,
    landmark: circle.landmark ?? null,
    womenOnly: circle.womenOnly,
    memberCount: circle.memberCount,
    approxDistanceM: options.approxDistanceM ?? null,
    joinByEmail: circle.emailDomains.length > 0,
    isMember: options.isMember,
  };
}

/**
 * Maps a stored circle and the caller's membership to `CircleDetail`. `inviteCode` and
 * `emailDomains` are included only when the caller is an admin of this circle.
 */
export function toCircleDetailDto(circle: Circle, membership: Membership): CircleDetailDto {
  const detail: CircleDetailDto = {
    id: circle._id.toString(),
    name: circle.name,
    type: circle.type,
    city: circle.city,
    landmark: circle.landmark ?? null,
    womenOnly: circle.womenOnly,
    memberCount: circle.memberCount,
    approxDistanceM: null,
    joinByEmail: circle.emailDomains.length > 0,
    isMember: true,
    myRole: membership.role,
    verifiedBy: membership.verifiedBy,
  };
  if (membership.role === 'admin') {
    return {
      id: circle._id.toString(),
      name: circle.name,
      type: circle.type,
      city: circle.city,
      landmark: circle.landmark ?? null,
      womenOnly: circle.womenOnly,
      memberCount: circle.memberCount,
      approxDistanceM: null,
      joinByEmail: circle.emailDomains.length > 0,
      isMember: true,
      myRole: membership.role,
      verifiedBy: membership.verifiedBy,
      inviteCode: circle.inviteCode,
      emailDomains: [...circle.emailDomains],
    };
  }
  return detail;
}
