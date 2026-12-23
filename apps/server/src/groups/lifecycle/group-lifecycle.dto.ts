import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import { IsObject, IsString, MaxLength, ValidateIf, ValidateNested } from 'class-validator';

import { IntentLocationInputDto } from '../../intents/intents.dto';

export const FIND_MORE_LANDMARK_MAX_LENGTH = 60;

function trimIfString({ value }: { value: unknown }): unknown {
  return typeof value === 'string' ? value.trim() : value;
}

/** OpenAPI `FindMoreRequest`: body for `POST /v1/groups/{groupId}/find-more`. */
export class FindMoreRequestDto {
  @ApiProperty({ type: IntentLocationInputDto })
  @IsObject()
  @ValidateNested()
  @Type(() => IntentLocationInputDto)
  readonly location!: IntentLocationInputDto;

  @ApiPropertyOptional({ maxLength: FIND_MORE_LANDMARK_MAX_LENGTH, example: 'Block C lobby' })
  @ValidateIf((dto: FindMoreRequestDto) => dto.landmark !== undefined)
  @Transform(trimIfString)
  @IsString()
  @MaxLength(FIND_MORE_LANDMARK_MAX_LENGTH)
  readonly landmark?: string;
}
