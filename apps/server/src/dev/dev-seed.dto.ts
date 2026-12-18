import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  IsArray,
  IsBoolean,
  IsIn,
  IsInt,
  IsNumber,
  IsObject,
  IsOptional,
  Max,
  Min,
  ValidateNested,
} from 'class-validator';

import { PLATFORMS, type Platform } from '../app-config/app-config.dto';
import { RADIUS_STEPS_M, type RadiusM } from '../intents/intent.schema';

export const SEED_COUNT_MIN = 1;
export const SEED_COUNT_MAX = 30;

/** OpenAPI `DevSeedRequest.autoRespond`: configures delayed auto-accept/decline for seed users. */
export class DevAutoRespondDto {
  @ApiPropertyOptional({ default: true })
  @IsOptional()
  @IsBoolean()
  readonly enabled?: boolean;

  @ApiPropertyOptional({ minimum: 0, maximum: 59, default: 5 })
  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(59)
  readonly minDelayS?: number;

  @ApiPropertyOptional({ minimum: 1, maximum: 59, default: 40 })
  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(59)
  readonly maxDelayS?: number;

  @ApiPropertyOptional({ minimum: 0, maximum: 1, default: 0.5 })
  @IsOptional()
  @IsNumber({ allowNaN: false, allowInfinity: false })
  @Min(0)
  @Max(1)
  readonly acceptRatio?: number;
}

/** OpenAPI `DevSeedRequest`: body for `POST /v1/dev/seed`. */
export class DevSeedRequestDto {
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

  @ApiProperty({ minimum: SEED_COUNT_MIN, maximum: SEED_COUNT_MAX, example: 8 })
  @IsInt()
  @Min(SEED_COUNT_MIN)
  @Max(SEED_COUNT_MAX)
  readonly count!: number;

  @ApiPropertyOptional({ enum: RADIUS_STEPS_M, enumName: 'RadiusM' })
  @IsOptional()
  @IsIn(RADIUS_STEPS_M)
  readonly radiusM?: RadiusM;

  @ApiPropertyOptional({ type: [String], enum: PLATFORMS, enumName: 'Platform' })
  @IsOptional()
  @IsArray()
  @IsIn(PLATFORMS, { each: true })
  readonly platforms?: readonly Platform[];

  @ApiPropertyOptional({ type: DevAutoRespondDto })
  @IsOptional()
  @IsObject()
  @ValidateNested()
  @Type(() => DevAutoRespondDto)
  readonly autoRespond?: DevAutoRespondDto;
}

/** OpenAPI `DevSeedResponse`: response for `POST /v1/dev/seed`. */
export class DevSeedResponseDto {
  @ApiProperty({ type: [String], example: ['65a1f0c2e4b0a1b2c3d4e700'] })
  readonly userIds!: readonly string[];

  @ApiProperty({ type: [String], example: ['65a1f0c2e4b0a1b2c3d4e701'] })
  readonly intentIds!: readonly string[];
}
