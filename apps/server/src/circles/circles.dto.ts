import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import {
  IsBoolean,
  IsIn,
  IsInt,
  IsNumber,
  IsObject,
  IsOptional,
  IsString,
  Matches,
  Max,
  MaxLength,
  Min,
  MinLength,
  ValidateIf,
  ValidateNested,
} from 'class-validator';

import {
  CIRCLE_CITY_MAX_LENGTH,
  CIRCLE_CITY_MIN_LENGTH,
  CIRCLE_LANDMARK_MAX_LENGTH,
  CIRCLE_NAME_MAX_LENGTH,
  CIRCLE_NAME_MIN_LENGTH,
  CIRCLE_TYPES,
  type CircleType,
} from './circle.schema';
import {
  MEMBERSHIP_ROLES,
  VERIFIED_BY_VALUES,
  type MembershipRole,
  type VerifiedBy,
} from './membership.schema';

export const SEARCH_QUERY_MAX_LENGTH = 60;
export const SEARCH_LIMIT_DEFAULT = 20;
export const SEARCH_LIMIT_MAX = 50;
export const NEAR_PARAM_PATTERN = /^-?\d{1,2}(\.\d+)?,-?\d{1,3}(\.\d+)?$/;
export const INVITE_CODE_INPUT_MAX_LENGTH = 32;

function trimIfString({ value }: { value: unknown }): unknown {
  return typeof value === 'string' ? value.trim() : value;
}

/** OpenAPI `GeoPointInput`: caller's own position, accepted on write only and never returned. */
export class GeoPointInputDto {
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

/** OpenAPI `CircleCreateRequest`: body for `POST /v1/circles`. */
export class CircleCreateRequestDto {
  @ApiProperty({
    minLength: CIRCLE_NAME_MIN_LENGTH,
    maxLength: CIRCLE_NAME_MAX_LENGTH,
    example: 'Sunrise Girls PG',
  })
  @Transform(trimIfString)
  @IsString()
  @MinLength(CIRCLE_NAME_MIN_LENGTH)
  @MaxLength(CIRCLE_NAME_MAX_LENGTH)
  readonly name!: string;

  @ApiProperty({ enum: CIRCLE_TYPES, enumName: 'CircleType', example: 'pg' })
  @IsIn(CIRCLE_TYPES)
  readonly type!: CircleType;

  @ApiProperty({
    minLength: CIRCLE_CITY_MIN_LENGTH,
    maxLength: CIRCLE_CITY_MAX_LENGTH,
    example: 'Ghaziabad',
  })
  @Transform(trimIfString)
  @IsString()
  @MinLength(CIRCLE_CITY_MIN_LENGTH)
  @MaxLength(CIRCLE_CITY_MAX_LENGTH)
  readonly city!: string;

  @ApiProperty({ type: GeoPointInputDto })
  @IsObject()
  @ValidateNested()
  @Type(() => GeoPointInputDto)
  readonly location!: GeoPointInputDto;

  @ApiPropertyOptional({ maxLength: CIRCLE_LANDMARK_MAX_LENGTH, example: 'Near ABES gate 2' })
  @ValidateIf((dto: CircleCreateRequestDto) => dto.landmark !== undefined)
  @Transform(trimIfString)
  @IsString()
  @MaxLength(CIRCLE_LANDMARK_MAX_LENGTH)
  readonly landmark?: string;

  @ApiProperty({ example: false })
  @IsBoolean()
  readonly womenOnly!: boolean;
}

/** Body for `POST /v1/circles/{circleId}/join`. */
export class JoinCircleRequestDto {
  @ApiProperty({ example: '7KQ2M9XR' })
  @Transform(trimIfString)
  @IsString()
  @MinLength(1)
  @MaxLength(INVITE_CODE_INPUT_MAX_LENGTH)
  readonly code!: string;
}

/** Query parameters for `GET /v1/circles`. */
export class SearchCirclesQueryDto {
  @ApiPropertyOptional({ maxLength: SEARCH_QUERY_MAX_LENGTH })
  @IsOptional()
  @Transform(trimIfString)
  @IsString()
  @MaxLength(SEARCH_QUERY_MAX_LENGTH)
  readonly query?: string;

  @ApiPropertyOptional({
    description: '`lat,lng` of the caller, e.g. `28.6331,77.4465`.',
    pattern: NEAR_PARAM_PATTERN.source,
    example: '28.6331,77.4465',
  })
  @IsOptional()
  @IsString()
  @Matches(NEAR_PARAM_PATTERN)
  readonly near?: string;

  @ApiPropertyOptional({ minimum: 1, maximum: SEARCH_LIMIT_MAX, default: SEARCH_LIMIT_DEFAULT })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(SEARCH_LIMIT_MAX)
  readonly limit?: number;
}

/** OpenAPI `Circle`: public circle info (search, invite preview). */
export class CircleDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e5f0' })
  readonly id!: string;

  @ApiProperty({ example: 'ABES Boys Hostel B' })
  readonly name!: string;

  @ApiProperty({ enum: CIRCLE_TYPES, enumName: 'CircleType', example: 'hostel' })
  readonly type!: CircleType;

  @ApiProperty({ example: 'Ghaziabad' })
  readonly city!: string;

  @ApiProperty({ type: String, nullable: true, example: 'Near gate 2' })
  readonly landmark!: string | null;

  @ApiProperty({ example: false })
  readonly womenOnly!: boolean;

  @ApiProperty({ minimum: 0, example: 142 })
  readonly memberCount!: number;

  @ApiProperty({ type: Number, nullable: true, example: 150 })
  readonly approxDistanceM!: number | null;

  @ApiProperty({ example: true })
  readonly joinByEmail!: boolean;

  @ApiProperty({ example: false })
  readonly isMember!: boolean;
}

/** OpenAPI `CircleDetail`: circle as seen by a member; admins also get `inviteCode` and `emailDomains`. */
export class CircleDetailDto extends CircleDto {
  @ApiProperty({ enum: MEMBERSHIP_ROLES, enumName: 'MembershipRole', example: 'member' })
  readonly myRole!: MembershipRole;

  @ApiProperty({ enum: VERIFIED_BY_VALUES, enumName: 'VerifiedBy', example: 'code' })
  readonly verifiedBy!: VerifiedBy;

  @ApiPropertyOptional({ example: '7KQ2M9XR' })
  readonly inviteCode?: string;

  @ApiPropertyOptional({ type: [String], example: ['abes.ac.in'] })
  readonly emailDomains?: string[];
}

export class CircleListResponseDto {
  @ApiProperty({ type: [CircleDto] })
  readonly items!: CircleDto[];
}

export class CircleDetailListResponseDto {
  @ApiProperty({ type: [CircleDetailDto] })
  readonly items!: CircleDetailDto[];
}

export class JoinByEmailResponseDto {
  @ApiProperty({ type: [CircleDetailDto] })
  readonly joined!: CircleDetailDto[];
}

export class InviteLinkDto {
  @ApiProperty({ example: '7KQ2M9XR' })
  readonly code!: string;

  @ApiProperty({ example: 'https://nearbae-in.web.app/join/7KQ2M9XR' })
  readonly url!: string;
}
