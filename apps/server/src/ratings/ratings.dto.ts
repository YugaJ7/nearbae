import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  ArrayMinSize,
  ArrayUnique,
  IsArray,
  IsBoolean,
  IsIn,
  IsOptional,
  IsString,
  Matches,
  ValidateNested,
} from 'class-validator';

import { PLATFORMS, type Platform } from '../app-config/app-config.dto';
import { AvatarDto } from '../users/me.dto';
import { RATING_TAGS, type RatingTag } from './rating.schema';

export const OBJECT_ID_PATTERN = /^[a-f0-9]{24}$/;
export const RATINGS_MIN_ITEMS = 1;
export const RATINGS_MAX_ITEMS = 3;

/** OpenAPI `RatingPromptTarget`: one co-member eligible to be rated. */
export class RatingPromptTargetDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e5f7' })
  readonly userId!: string;

  @ApiProperty({ example: 'Neha' })
  readonly firstName!: string;

  @ApiProperty({ type: AvatarDto })
  readonly avatar!: AvatarDto;
}

/** OpenAPI `RatingPrompt`: open 24 h post-order rating prompt (ADR 0034 #6). */
export class RatingPromptDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e620' })
  readonly id!: string;

  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e5f8' })
  readonly orderRef!: string;

  @ApiProperty({ enum: PLATFORMS, enumName: 'Platform', example: 'blinkit' })
  readonly platform!: Platform;

  @ApiProperty({ format: 'date-time', example: '2026-12-07T18:40:00.000Z' })
  readonly closedAt!: string;

  @ApiProperty({ format: 'date-time', example: '2026-12-08T18:40:00.000Z' })
  readonly expiresAt!: string;

  @ApiProperty({ type: [RatingPromptTargetDto] })
  readonly targets!: RatingPromptTargetDto[];
}

/** OpenAPI response wrapper for `GET /v1/me/rating-prompts`. */
export class RatingPromptListDto {
  @ApiProperty({ type: [RatingPromptDto] })
  readonly items!: RatingPromptDto[];
}

/** Single target rating inside `RatingsRequest`. */
export class RatingEntryDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e5f7' })
  @IsString()
  @Matches(OBJECT_ID_PATTERN)
  readonly toUserId!: string;

  @ApiProperty({ example: true })
  @IsBoolean()
  readonly positive!: boolean;

  @ApiPropertyOptional({
    type: [String],
    enum: RATING_TAGS,
    enumName: 'RatingTag',
    example: ['paid_on_time', 'friendly'],
  })
  @IsOptional()
  @IsArray()
  @ArrayUnique()
  @IsIn(RATING_TAGS, { each: true })
  readonly tags?: RatingTag[];
}

/** OpenAPI `RatingsRequest`: body for `POST /v1/me/rating-prompts/{promptId}`. */
export class RatingsRequestDto {
  @ApiProperty({ type: [RatingEntryDto], minItems: RATINGS_MIN_ITEMS, maxItems: RATINGS_MAX_ITEMS })
  @IsArray()
  @ArrayMinSize(RATINGS_MIN_ITEMS)
  @ArrayMaxSize(RATINGS_MAX_ITEMS)
  @ValidateNested({ each: true })
  @Type(() => RatingEntryDto)
  readonly ratings!: RatingEntryDto[];
}
