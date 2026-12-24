import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  ArrayMinSize,
  IsArray,
  IsBoolean,
  IsInt,
  IsMongoId,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
} from 'class-validator';

import { NOTIFICATION_CATEGORIES, type NotificationCategory } from '../users/user.constants';
import {
  type InboxNotification,
  NOTIFICATION_TYPES,
  type NotificationType,
} from './notification.schema';

export const INBOX_PAGE_LIMIT_DEFAULT = 20;
export const INBOX_PAGE_LIMIT_MAX = 50;
export const INBOX_CURSOR_MAX_LENGTH = 64;
export const MARK_READ_IDS_MAX = 100;

/** Query parameters for `GET /v1/notifications`. */
export class ListNotificationsQueryDto {
  @ApiPropertyOptional({
    description: 'Opaque cursor from the previous page `nextBefore`.',
    maxLength: INBOX_CURSOR_MAX_LENGTH,
  })
  @IsOptional()
  @IsString()
  @MaxLength(INBOX_CURSOR_MAX_LENGTH)
  readonly before?: string;

  @ApiPropertyOptional({
    minimum: 1,
    maximum: INBOX_PAGE_LIMIT_MAX,
    default: INBOX_PAGE_LIMIT_DEFAULT,
  })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(INBOX_PAGE_LIMIT_MAX)
  readonly limit?: number;
}

/** OpenAPI `MarkReadRequest`: either `ids` or `all: true`. */
export class MarkReadRequestDto {
  @ApiPropertyOptional({ type: [String], maxItems: MARK_READ_IDS_MAX })
  @IsOptional()
  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(MARK_READ_IDS_MAX)
  @IsMongoId({ each: true })
  readonly ids?: string[];

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  readonly all?: boolean;
}

/** OpenAPI `NotificationData`. */
export class NotificationDataDto {
  @ApiProperty({ example: '/groups/65a1f0c2e4b0a1b2c3d4e5f8' })
  readonly route!: string;

  @ApiPropertyOptional()
  readonly groupId?: string;

  @ApiPropertyOptional()
  readonly requestId?: string;

  @ApiPropertyOptional()
  readonly intentId?: string;
}

/** OpenAPI `Notification`: one inbox row. */
export class NotificationDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e630' })
  readonly id!: string;

  @ApiProperty({ enum: NOTIFICATION_TYPES, enumName: 'NotificationType' })
  readonly type!: NotificationType;

  @ApiProperty({ enum: NOTIFICATION_CATEGORIES, enumName: 'NotificationCategory' })
  readonly category!: NotificationCategory;

  @ApiProperty({ maxLength: 80 })
  readonly title!: string;

  @ApiProperty({ maxLength: 200 })
  readonly body!: string;

  @ApiProperty({ type: NotificationDataDto })
  readonly data!: NotificationDataDto;

  @ApiProperty({ type: String, format: 'date-time', nullable: true })
  readonly readAt!: string | null;

  @ApiProperty({ format: 'date-time' })
  readonly createdAt!: string;
}

/** OpenAPI `NotificationPage`. */
export class NotificationPageDto {
  @ApiProperty({ type: [NotificationDto] })
  readonly items!: NotificationDto[];

  @ApiProperty({ type: String, nullable: true })
  readonly nextBefore!: string | null;

  @ApiProperty({ minimum: 0 })
  readonly unreadCount!: number;
}

export function toNotificationDto(row: InboxNotification): NotificationDto {
  const { route, groupId, requestId, intentId } = row.data;
  return {
    id: row._id.toHexString(),
    type: row.type,
    category: row.category,
    title: row.title,
    body: row.body,
    data: {
      route,
      ...(groupId !== undefined ? { groupId } : {}),
      ...(requestId !== undefined ? { requestId } : {}),
      ...(intentId !== undefined ? { intentId } : {}),
    },
    readAt: row.readAt?.toISOString() ?? null,
    createdAt: row.createdAt.toISOString(),
  };
}
