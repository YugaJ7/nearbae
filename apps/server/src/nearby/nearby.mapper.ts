import { ApiProperty } from '@nestjs/swagger';

import { PLATFORMS, type Platform } from '../app-config/app-config.dto';
import { INTENT_MODES, type IntentMode } from '../intents/intent.schema';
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

/** OpenAPI `NearbyPerson`: one visible live intent. Never includes coordinates or `rawDistanceM`. */
export class NearbyPersonDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e5f9' })
  readonly intentId!: string;

  @ApiProperty({ type: PublicUserDto })
  readonly user!: PublicUserDto;

  @ApiProperty({ enum: INTENT_MODES, enumName: 'IntentMode', example: 'ordering' })
  readonly mode!: IntentMode;

  @ApiProperty({ enum: PLATFORMS, enumName: 'Platform', example: 'blinkit' })
  readonly platform!: Platform;

  @ApiProperty({ example: true })
  readonly samePlatform!: boolean;

  @ApiProperty({ example: 'Order at ₹140' })
  readonly itemName!: string;

  @ApiProperty({ example: 140 })
  readonly amountInr!: number;

  @ApiProperty({ type: Number, nullable: true, example: 140 })
  readonly cartValueInr!: number | null;

  @ApiProperty({ type: Number, nullable: true, example: 59 })
  readonly freeDeliveryGapInr!: number | null;

  @ApiProperty({ minimum: 5, example: 35 })
  readonly distanceM!: number;

  @ApiProperty({ type: String, nullable: true, example: 'Block C lobby' })
  readonly landmark!: string | null;

  @ApiProperty({ type: String, nullable: true, example: null })
  readonly circleName!: string | null;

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

/**
 * Computes `freeDeliveryThresholdInr - cartValueInr` when both are set and the gap is > 0;
 * otherwise `null` (ADR 0026).
 */
export function computeFreeDeliveryGapInr(
  thresholdInr: number | null | undefined,
  cartValueInr: number | null | undefined,
): number | null {
  if (
    thresholdInr === undefined ||
    thresholdInr === null ||
    cartValueInr === undefined ||
    cartValueInr === null
  ) {
    return null;
  }
  const gap = thresholdInr - cartValueInr;
  return gap > 0 ? gap : null;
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

/**
 * Maps a visible intent and its author to `NearbyPersonDto`.
 * Never exposes `rawDistanceM`, `location`, or `coordinates`.
 */
export function toNearbyPersonDto(visible: VisibleIntent, author: NearbyAuthor): NearbyPersonDto {
  const { intent, distanceM, samePlatform } = visible;
  return {
    intentId: intent._id.toString(),
    user: toPublicUserDto(author),
    mode: intent.mode,
    platform: intent.platform,
    samePlatform,
    itemName: intent.itemName,
    amountInr: intent.amountInr,
    cartValueInr: intent.cartValueInr ?? null,
    freeDeliveryGapInr: computeFreeDeliveryGapInr(
      intent.freeDeliveryThresholdInr,
      intent.cartValueInr,
    ),
    distanceM,
    landmark: intent.landmark ?? null,
    circleName: null,
    postedAt: intent.createdAt.toISOString(),
    expiresAt: intent.expiresAt.toISOString(),
  };
}
