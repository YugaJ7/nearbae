import { ApiProperty } from '@nestjs/swagger';

import { PLATFORMS, type Platform } from '../app-config/app-config.dto';
import type { Intent } from '../intents/intent.schema';
import { IntentDto } from '../intents/intents.dto';
import { AvatarDto } from '../users/me.dto';
import type { User } from '../users/user.schema';
import type { VisibleIntent } from './visibility/nearby-visibility.service';

/** Subset of `User` needed to build `PublicUser` for nearby results. */
export type NearbyAuthor = Pick<User, '_id' | 'name' | 'avatar' | 'stats'>;

/** OpenAPI `PublicUser`: what other users may see. Never includes email, UPI ID, gender, or uid. */
export class PublicUserDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e5f7' })
  readonly id!: string;

  @ApiProperty({ example: 'Neha' })
  readonly name!: string;

  @ApiProperty({ type: AvatarDto })
  readonly avatar!: AvatarDto;

  @ApiProperty({ minimum: 0, example: 5 })
  readonly ratingUp!: number;

  @ApiProperty({ minimum: 0, example: 0 })
  readonly ratingDown!: number;

  @ApiProperty({ type: String, nullable: true, example: null })
  readonly verifiedCircleName!: string | null;
}

export const NEARBY_KINDS = ['person', 'group'] as const;
export type NearbyKind = (typeof NEARBY_KINDS)[number];
/** First names shown on a group blip ("Riya + 2"). */
export const GROUP_FIRST_NAMES_MAX = 3;

/**
 * OpenAPI `NearbyPerson`: one Nearby entry, a person's live intent or an open group (ADR 0033 #4).
 * Never includes coordinates or `rawDistanceM`.
 */
export class NearbyPersonDto {
  @ApiProperty({ enum: NEARBY_KINDS, enumName: 'NearbyPersonKind', example: 'person' })
  readonly kind!: NearbyKind;

  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e5f9' })
  readonly intentId!: string;

  @ApiProperty({ enum: PLATFORMS, enumName: 'Platform', example: 'blinkit' })
  readonly platform!: Platform;

  @ApiProperty({ minimum: 0, example: 60 })
  readonly cartValueInr!: number;

  @ApiProperty({ minimum: 0, example: 139 })
  readonly freeDeliveryGapInr!: number;

  @ApiProperty({ example: false })
  readonly closesMyGap!: boolean;

  @ApiProperty({ minimum: 5, example: 35 })
  readonly distanceM!: number;

  @ApiProperty({ type: PublicUserDto, nullable: true })
  readonly user!: PublicUserDto | null;

  @ApiProperty({ type: String, nullable: true, example: 'Block C lobby' })
  readonly landmark!: string | null;

  @ApiProperty({ type: String, nullable: true, example: null })
  readonly circleName!: string | null;

  @ApiProperty({ type: String, nullable: true, example: null })
  readonly groupId!: string | null;

  @ApiProperty({ type: Number, nullable: true, minimum: 1, maximum: 3, example: null })
  readonly memberCount!: number | null;

  @ApiProperty({ type: [String], maxItems: GROUP_FIRST_NAMES_MAX, example: [] })
  readonly memberFirstNames!: string[];

  @ApiProperty({ example: false })
  readonly hasHost!: boolean;

  @ApiProperty({ format: 'date-time', example: '2026-12-08T21:00:00.000Z' })
  readonly postedAt!: string;

  @ApiProperty({ format: 'date-time', example: '2026-12-08T21:30:00.000Z' })
  readonly expiresAt!: string;
}

/** OpenAPI `NearbyResponse`: payload returned by `GET /v1/nearby`. */
export class NearbyResponseDto {
  @ApiProperty({ type: IntentDto })
  readonly myIntent!: IntentDto;

  @ApiProperty({ type: [NearbyPersonDto] })
  readonly items!: NearbyPersonDto[];

  @ApiProperty({ minimum: 0, maximum: 3, example: 0 })
  readonly pendingOutgoing!: number;
}

/** Maps a user document to the public user shape (`verifiedCircleName` is always `null` in v1). */
export function toPublicUserDto(author: NearbyAuthor): PublicUserDto {
  return {
    id: author._id.toString(),
    name: author.name ?? 'Deleted user',
    avatar: {
      type: author.avatar.type,
      value: author.avatar.value,
    },
    ratingUp: author.stats.ratingUp,
    ratingDown: author.stats.ratingDown,
    verifiedCircleName: null,
  };
}

/** First word of a display name, for group blips. */
export function firstNameOf(name: string | undefined): string {
  return (name ?? '').trim().split(/\s+/)[0] || 'Someone';
}

/**
 * Maps a visible intent and its author to a `kind: person` entry. `viewerGapInr` is the viewer's
 * own gap (for `closesMyGap`). Never exposes `rawDistanceM`, `location`, or `coordinates`.
 */
export function toNearbyPersonDto(
  visible: Pick<VisibleIntent, 'intent' | 'distanceM'>,
  author: NearbyAuthor,
  viewerGapInr: number,
): NearbyPersonDto {
  const { intent, distanceM } = visible;
  return {
    kind: 'person',
    intentId: intent._id.toString(),
    platform: intent.platform,
    cartValueInr: intent.cartValueInr,
    freeDeliveryGapInr: intent.freeDeliveryGapInr,
    closesMyGap: intent.cartValueInr >= viewerGapInr,
    distanceM,
    user: toPublicUserDto(author),
    landmark: intent.landmark ?? null,
    circleName: null,
    groupId: null,
    memberCount: null,
    memberFirstNames: [],
    hasHost: false,
    postedAt: intent.createdAt.toISOString(),
    expiresAt: intent.expiresAt.toISOString(),
  };
}

/** What a group blip shows, before the viewer-specific fields (ADR 0033 #4). */
export interface NearbyGroupSummary {
  readonly groupId: string;
  readonly memberCount: number;
  readonly memberFirstNames: readonly string[];
  readonly combinedCartInr: number;
  readonly remainingGapInr: number;
  readonly hasHost: boolean;
}

/**
 * Maps an open group to a `kind: group` entry. `anchor` is the member intent a request targets;
 * `distanceM` is the closest visible member.
 */
export function toNearbyGroupDto(
  summary: NearbyGroupSummary,
  anchor: Pick<Intent, '_id' | 'platform' | 'createdAt' | 'expiresAt'>,
  distanceM: number,
  viewerGapInr: number,
): NearbyPersonDto {
  return {
    kind: 'group',
    intentId: anchor._id.toString(),
    platform: anchor.platform,
    cartValueInr: summary.combinedCartInr,
    freeDeliveryGapInr: summary.remainingGapInr,
    closesMyGap: summary.combinedCartInr >= viewerGapInr,
    distanceM,
    user: null,
    landmark: null,
    circleName: null,
    groupId: summary.groupId,
    memberCount: summary.memberCount,
    memberFirstNames: summary.memberFirstNames.slice(0, GROUP_FIRST_NAMES_MAX),
    hasHost: summary.hasHost,
    postedAt: anchor.createdAt.toISOString(),
    expiresAt: anchor.expiresAt.toISOString(),
  };
}
