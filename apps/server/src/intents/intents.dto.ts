import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import {
  IsIn,
  IsInt,
  IsNumber,
  IsObject,
  IsString,
  Max,
  MaxLength,
  Min,
  ValidateIf,
  ValidateNested,
} from 'class-validator';

import { PLATFORMS, type Platform } from '../app-config/app-config.dto';
import {
  INTENT_CART_MAX_INR,
  INTENT_CART_MIN_INR,
  INTENT_GAP_MAX_INR,
  INTENT_GAP_MIN_INR,
  INTENT_LANDMARK_MAX_LENGTH,
  INTENT_STATUSES,
  RADIUS_STEPS_M,
  type IntentStatus,
  type RadiusM,
} from './intent.schema';

function trimIfString({ value }: { value: unknown }): unknown {
  return typeof value === 'string' ? value.trim() : value;
}

/** OpenAPI `GeoPointInput`: caller's own position, accepted on write only and never returned. */
export class IntentLocationInputDto {
  @ApiProperty({ minimum: -90, maximum: 90, example: 28.6331 })
  @IsNumber({ allowNaN: false, allowInfinity: false })
  @Min(-90)
  @Max(90)
  readonly lat!: number;

  @ApiProperty({ minimum: -180, maximum: 180, example: 77.4465 })
  @IsNumber({ allowNaN: false, allowInfinity: false })
  @Min(-180)
  @Max(180)
  readonly lng!: number;
}

/** OpenAPI `IntentCreateRequest`: body for `POST /v1/intents`. */
export class IntentCreateRequestDto {
  @ApiProperty({ enum: PLATFORMS, enumName: 'Platform', example: 'blinkit' })
  @IsIn(PLATFORMS)
  readonly platform!: Platform;

  @ApiProperty({ minimum: INTENT_CART_MIN_INR, maximum: INTENT_CART_MAX_INR, example: 80 })
  @IsInt()
  @Min(INTENT_CART_MIN_INR)
  @Max(INTENT_CART_MAX_INR)
  readonly cartValueInr!: number;

  @ApiProperty({ minimum: INTENT_GAP_MIN_INR, maximum: INTENT_GAP_MAX_INR, example: 119 })
  @IsInt()
  @Min(INTENT_GAP_MIN_INR)
  @Max(INTENT_GAP_MAX_INR)
  readonly freeDeliveryGapInr!: number;

  @ApiProperty({ enum: RADIUS_STEPS_M, example: 50 })
  @IsIn(RADIUS_STEPS_M)
  readonly radiusM!: RadiusM;

  @ApiProperty({ type: IntentLocationInputDto })
  @IsObject()
  @ValidateNested()
  @Type(() => IntentLocationInputDto)
  readonly location!: IntentLocationInputDto;

  @ApiPropertyOptional({ maxLength: INTENT_LANDMARK_MAX_LENGTH, example: 'Block C lobby' })
  @ValidateIf((dto: IntentCreateRequestDto) => dto.landmark !== undefined)
  @Transform(trimIfString)
  @IsString()
  @MaxLength(INTENT_LANDMARK_MAX_LENGTH)
  readonly landmark?: string;
}

/** OpenAPI `IntentUpdateRequest`: body for `PATCH /v1/intents/{intentId}`. */
export class IntentUpdateRequestDto {
  @ApiPropertyOptional({ enum: PLATFORMS, enumName: 'Platform' })
  @ValidateIf((dto: IntentUpdateRequestDto) => dto.platform !== undefined)
  @IsIn(PLATFORMS)
  readonly platform?: Platform;

  @ApiPropertyOptional({ minimum: INTENT_CART_MIN_INR, maximum: INTENT_CART_MAX_INR })
  @ValidateIf((dto: IntentUpdateRequestDto) => dto.cartValueInr !== undefined)
  @IsInt()
  @Min(INTENT_CART_MIN_INR)
  @Max(INTENT_CART_MAX_INR)
  readonly cartValueInr?: number;

  @ApiPropertyOptional({ minimum: INTENT_GAP_MIN_INR, maximum: INTENT_GAP_MAX_INR })
  @ValidateIf((dto: IntentUpdateRequestDto) => dto.freeDeliveryGapInr !== undefined)
  @IsInt()
  @Min(INTENT_GAP_MIN_INR)
  @Max(INTENT_GAP_MAX_INR)
  readonly freeDeliveryGapInr?: number;

  @ApiPropertyOptional({ enum: RADIUS_STEPS_M })
  @ValidateIf((dto: IntentUpdateRequestDto) => dto.radiusM !== undefined)
  @IsIn(RADIUS_STEPS_M)
  readonly radiusM?: RadiusM;

  @ApiPropertyOptional({ type: IntentLocationInputDto })
  @ValidateIf((dto: IntentUpdateRequestDto) => dto.location !== undefined)
  @IsObject()
  @ValidateNested()
  @Type(() => IntentLocationInputDto)
  readonly location?: IntentLocationInputDto;

  @ApiPropertyOptional({ maxLength: INTENT_LANDMARK_MAX_LENGTH })
  @ValidateIf((dto: IntentUpdateRequestDto) => dto.landmark !== undefined)
  @Transform(trimIfString)
  @IsString()
  @MaxLength(INTENT_LANDMARK_MAX_LENGTH)
  readonly landmark?: string;
}

/** OpenAPI `Intent`: the owner's view of an intent. Coordinates are never included. */
export class IntentDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e5f6' })
  readonly id!: string;

  @ApiProperty({ type: String, nullable: true, example: null })
  readonly groupId!: string | null;

  @ApiProperty({ enum: PLATFORMS, enumName: 'Platform', example: 'blinkit' })
  readonly platform!: Platform;

  @ApiProperty({ minimum: INTENT_CART_MIN_INR, maximum: INTENT_CART_MAX_INR, example: 80 })
  readonly cartValueInr!: number;

  @ApiProperty({ minimum: INTENT_GAP_MIN_INR, maximum: INTENT_GAP_MAX_INR, example: 119 })
  readonly freeDeliveryGapInr!: number;

  @ApiProperty({ enum: RADIUS_STEPS_M, example: 50 })
  readonly radiusM!: RadiusM;

  @ApiProperty({ type: String, nullable: true, example: 'Block C lobby' })
  readonly landmark!: string | null;

  @ApiProperty({ enum: INTENT_STATUSES, enumName: 'IntentStatus', example: 'active' })
  readonly status!: IntentStatus;

  @ApiProperty({ minimum: 0, example: 0 })
  readonly renewCount!: number;

  @ApiProperty({ format: 'date-time', example: '2026-12-08T21:30:00.000Z' })
  readonly expiresAt!: string;

  @ApiProperty({ format: 'date-time', example: '2026-12-08T21:00:00.000Z' })
  readonly createdAt!: string;
}
