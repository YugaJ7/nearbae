import { ApiProperty } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import {
  IsIn,
  IsObject,
  IsString,
  MaxLength,
  MinLength,
  ValidateIf,
  ValidateNested,
} from 'class-validator';

import {
  AVATAR_COLOR_IDS,
  AVATAR_TYPES,
  AVATAR_VALUE_MAX_LENGTH,
  GENDERS,
  NAME_MAX_LENGTH,
  UPI_ID_MAX_LENGTH,
  UPI_ID_PATTERN,
  type AvatarColorId,
  type Gender,
} from '../users/user.constants';

function trimIfString({ value }: { value: unknown }): unknown {
  return typeof value === 'string' ? value.trim() : value;
}

/** OpenAPI `Avatar` subset accepted on `PATCH /v1/me` (`preset` is reserved, ADR 0028 item 6). */
export class UpdateAvatarDto {
  @ApiProperty({ enum: AVATAR_TYPES, enumName: 'AvatarType', example: 'initial' })
  @IsIn(['initial'])
  readonly type!: 'initial';

  @ApiProperty({ enum: AVATAR_COLOR_IDS, maxLength: AVATAR_VALUE_MAX_LENGTH, example: 'blue' })
  @IsString()
  @IsIn(AVATAR_COLOR_IDS)
  readonly value!: AvatarColorId;
}

/** OpenAPI `UpdateMeRequest`: body for `PATCH /v1/me`. All fields optional; at least one required. */
export class UpdateMeRequestDto {
  @ApiProperty({ required: false, minLength: 1, maxLength: NAME_MAX_LENGTH, example: 'Aditi' })
  @ValidateIf((dto: UpdateMeRequestDto) => dto.name !== undefined)
  @Transform(trimIfString)
  @IsString()
  @MinLength(1)
  @MaxLength(NAME_MAX_LENGTH)
  readonly name?: string;

  @ApiProperty({ required: false, type: UpdateAvatarDto })
  @ValidateIf((dto: UpdateMeRequestDto) => dto.avatar !== undefined)
  @IsObject()
  @ValidateNested()
  @Type(() => UpdateAvatarDto)
  readonly avatar?: UpdateAvatarDto;

  @ApiProperty({ required: false, enum: GENDERS, enumName: 'Gender' })
  @ValidateIf((dto: UpdateMeRequestDto) => dto.gender !== undefined)
  @IsIn(GENDERS)
  readonly gender?: Gender;

  @ApiProperty({
    required: false,
    type: String,
    nullable: true,
    maxLength: UPI_ID_MAX_LENGTH,
    pattern: UPI_ID_PATTERN.source,
    example: 'aditi@okicici',
  })
  @ValidateIf((dto: UpdateMeRequestDto) => dto.upiId !== undefined && dto.upiId !== null)
  @Transform(trimIfString)
  @IsString()
  readonly upiId?: string | null;
}
