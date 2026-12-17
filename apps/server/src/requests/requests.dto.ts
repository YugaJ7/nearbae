import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsIn, IsOptional, Matches } from 'class-validator';

import { PLATFORMS, type Platform } from '../app-config/app-config.dto';
import { GroupDto } from '../groups/groups.mapper';
import { INTENT_MODES, type IntentMode } from '../intents/intent.schema';
import { PublicUserDto } from '../nearby/nearby.mapper';
import {
  REQUEST_CANCEL_REASONS,
  REQUEST_STATUSES,
  type RequestCancelReason,
  type RequestStatus,
} from './request.schema';

const OBJECT_ID_REGEX = /^[a-f0-9]{24}$/;

/** OpenAPI `RequestCreateRequest`: body for `POST /v1/requests`. */
export class RequestCreateRequestDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e5f6' })
  @Matches(OBJECT_ID_REGEX, { message: 'toIntentId must be a 24-character hex ObjectId' })
  readonly toIntentId!: string;
}

/** Query parameters for `GET /v1/requests`. */
export class ListRequestsQueryDto {
  @ApiProperty({ enum: ['in', 'out'], example: 'in' })
  @IsIn(['in', 'out'])
  readonly direction!: 'in' | 'out';

  @ApiPropertyOptional({ enum: REQUEST_STATUSES, enumName: 'RequestStatus' })
  @IsOptional()
  @IsIn(REQUEST_STATUSES)
  readonly status?: RequestStatus;
}

/** OpenAPI `Request`. Never exposes `fromIntentId`, `toIntentId`, emails, UPI IDs, or coordinates. */
export class RequestDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e601' })
  readonly id!: string;

  @ApiProperty({ type: PublicUserDto })
  readonly from!: PublicUserDto;

  @ApiProperty({ type: PublicUserDto })
  readonly to!: PublicUserDto;

  @ApiProperty({ enum: INTENT_MODES, enumName: 'IntentMode', example: 'need_item' })
  readonly fromMode!: IntentMode;

  @ApiProperty({ enum: INTENT_MODES, enumName: 'IntentMode', example: 'ordering' })
  readonly toMode!: IntentMode;

  @ApiProperty({ enum: PLATFORMS, enumName: 'Platform', example: 'blinkit' })
  readonly platform!: Platform;

  @ApiProperty({ minimum: 1, maximum: 5000, example: 34 })
  readonly amountInr!: number;

  @ApiProperty({ minimum: 5, example: 30 })
  readonly distanceM!: number;

  @ApiProperty({ type: Number, nullable: true, example: 170 })
  readonly cartBeforeInr!: number | null;

  @ApiProperty({ type: Number, nullable: true, example: 204 })
  readonly cartAfterInr!: number | null;

  @ApiProperty({ type: Number, nullable: true, example: 5 })
  readonly overFreeDeliveryInr!: number | null;

  @ApiProperty({ type: String, nullable: true, example: null })
  readonly groupId!: string | null;

  @ApiProperty({ enum: REQUEST_STATUSES, enumName: 'RequestStatus', example: 'pending' })
  readonly status!: RequestStatus;

  @ApiProperty({
    type: String,
    nullable: true,
    enum: REQUEST_CANCEL_REASONS,
    enumName: 'RequestCancelReason',
    example: null,
  })
  readonly cancelReason!: RequestCancelReason | null;

  @ApiProperty({ format: 'date-time', example: '2026-12-08T21:05:00.000Z' })
  readonly expiresAt!: string;

  @ApiProperty({ type: String, format: 'date-time', nullable: true, example: null })
  readonly respondedAt!: string | null;

  @ApiProperty({ format: 'date-time', example: '2026-12-08T21:04:00.000Z' })
  readonly createdAt!: string;
}

/** OpenAPI response for `GET /v1/requests`. */
export class RequestListResponseDto {
  @ApiProperty({ type: [RequestDto] })
  readonly items!: RequestDto[];
}

/** OpenAPI `RequestAccepted`: response for `POST /v1/requests/{requestId}/accept`. */
export class RequestAcceptedDto {
  @ApiProperty({ type: RequestDto })
  readonly request!: RequestDto;

  @ApiProperty({ type: GroupDto })
  readonly group!: GroupDto;
}
