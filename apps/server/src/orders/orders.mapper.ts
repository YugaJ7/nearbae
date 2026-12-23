import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsInt, IsOptional, IsString, Max, MaxLength, Min } from 'class-validator';

import { PLATFORMS, type Platform } from '../app-config/app-config.dto';
import { MEMBER_ROLES, type MemberRole } from '../groups/group.schema';
import type { OrderHistory } from './order-history.schema';

export const ORDER_PAGE_LIMIT_DEFAULT = 20;
export const ORDER_PAGE_LIMIT_MAX = 50;
export const ORDER_CURSOR_MAX_LENGTH = 64;

/** Query parameters for `GET /v1/me/orders`. */
export class ListMyOrdersQueryDto {
  @ApiPropertyOptional({
    description: 'Opaque cursor from the previous page `nextBefore`.',
    maxLength: ORDER_CURSOR_MAX_LENGTH,
  })
  @IsOptional()
  @IsString()
  @MaxLength(ORDER_CURSOR_MAX_LENGTH)
  readonly before?: string;

  @ApiPropertyOptional({
    minimum: 1,
    maximum: ORDER_PAGE_LIMIT_MAX,
    default: ORDER_PAGE_LIMIT_DEFAULT,
  })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(ORDER_PAGE_LIMIT_MAX)
  readonly limit?: number;
}

/** OpenAPI `OrderHistoryItem`: one completed group order for the caller (ADR 0034 #5). */
export class OrderHistoryItemDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e600' })
  readonly id!: string;

  @ApiProperty({ format: 'date-time', example: '2026-12-07T18:40:00.000Z' })
  readonly closedAt!: string;

  @ApiProperty({ enum: PLATFORMS, enumName: 'Platform', example: 'blinkit' })
  readonly platform!: Platform;

  @ApiProperty({ enum: ['match', 'run'], enumName: 'GroupOrigin', example: 'match' })
  readonly origin!: 'match' | 'run';

  @ApiProperty({ minimum: 2, maximum: 4, example: 3 })
  readonly groupSize!: number;

  @ApiProperty({ enum: MEMBER_ROLES, enumName: 'MemberRole', example: 'joiner' })
  readonly role!: MemberRole;

  @ApiProperty({ minimum: 0, example: 80 })
  readonly cartValueInr!: number;

  @ApiProperty({ minimum: 0, example: 34 })
  readonly shareInr!: number;

  @ApiProperty({ minimum: 0, example: 30 })
  readonly feeSavedInr!: number;

  @ApiProperty({
    type: [String],
    description: 'First names of the other members active at close (ADR 0034 #5).',
    example: ['Neha', 'Kunal'],
  })
  readonly coMembers!: string[];
}

/** Aggregate order-history totals from `users.stats`. */
export class OrderHistoryTotalsDto {
  @ApiProperty({ minimum: 0, example: 1 })
  readonly ordersPooled!: number;

  @ApiProperty({ minimum: 0, example: 30 })
  readonly feesSavedInr!: number;
}

/** OpenAPI `OrderHistoryPage`: newest-first page of completed orders plus caller totals. */
export class OrderHistoryPageDto {
  @ApiProperty({ type: [OrderHistoryItemDto] })
  readonly items!: OrderHistoryItemDto[];

  @ApiProperty({ type: String, nullable: true, example: null })
  readonly nextBefore!: string | null;

  @ApiProperty({ type: OrderHistoryTotalsDto })
  readonly totals!: OrderHistoryTotalsDto;
}

/** Maps an `OrderHistory` document to `OrderHistoryItemDto`. */
export function toOrderHistoryItemDto(doc: OrderHistory): OrderHistoryItemDto {
  return {
    id: doc._id.toHexString(),
    closedAt: doc.closedAt.toISOString(),
    platform: doc.platform,
    origin: doc.origin,
    groupSize: doc.groupSize,
    role: doc.role,
    cartValueInr: doc.cartValueInr,
    shareInr: doc.shareInr,
    feeSavedInr: doc.feeSavedInr,
    coMembers: [...doc.coMembers],
  };
}
