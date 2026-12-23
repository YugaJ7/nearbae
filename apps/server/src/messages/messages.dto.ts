import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import { IsInt, IsOptional, IsString, Length, Matches, Max, Min } from 'class-validator';

import { MESSAGE_MAX_LENGTH, MESSAGE_TYPES, type MessageType } from './message.schema';

export const MESSAGE_PAGE_LIMIT_DEFAULT = 30;
export const MESSAGE_PAGE_LIMIT_MAX = 50;
export const CLIENT_MESSAGE_ID_PATTERN = /^[A-Za-z0-9_-]{8,64}$/;
export const OBJECT_ID_PATTERN = /^[a-f0-9]{24}$/;

function trimIfString({ value }: { value: unknown }): unknown {
  return typeof value === 'string' ? value.trim() : value;
}

/** Query parameters for `GET /v1/groups/:groupId/messages`. */
export class ListMessagesQueryDto {
  @ApiPropertyOptional({
    description: 'Message id cursor from the previous page `nextBefore`.',
    maxLength: 64,
  })
  @IsOptional()
  @IsString()
  @Matches(OBJECT_ID_PATTERN)
  readonly before?: string;

  @ApiPropertyOptional({
    minimum: 1,
    maximum: MESSAGE_PAGE_LIMIT_MAX,
    default: MESSAGE_PAGE_LIMIT_DEFAULT,
  })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(MESSAGE_PAGE_LIMIT_MAX)
  readonly limit?: number;
}

/** Request body for `POST /v1/groups/:groupId/messages`. */
export class SendMessageRequestDto {
  @ApiProperty({
    description: 'Client-generated id for idempotent sends (8–64 chars, `[A-Za-z0-9_-]`).',
    example: '3f2b8c1e-6a2d-4f7e-9b1a-0c4d5e6f7a8b',
    minLength: 8,
    maxLength: 64,
  })
  @IsString()
  @Matches(CLIENT_MESSAGE_ID_PATTERN)
  readonly clientMessageId!: string;

  @ApiProperty({
    description: 'Trimmed text message body (1–1000 chars).',
    example: "I'm at the gate",
    minLength: 1,
    maxLength: MESSAGE_MAX_LENGTH,
  })
  @Transform(trimIfString)
  @IsString()
  @Length(1, MESSAGE_MAX_LENGTH)
  readonly body!: string;
}

/** OpenAPI `Message`: chat message (text or system). */
export class MessageDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e610' })
  readonly id!: string;

  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e5f8' })
  readonly groupId!: string;

  @ApiProperty({ type: String, nullable: true, example: '65a1f0c2e4b0a1b2c3d4e5f6' })
  readonly senderId!: string | null;

  @ApiProperty({ example: '3f2b8c1e-6a2d-4f7e-9b1a-0c4d5e6f7a8b' })
  readonly clientMessageId!: string;

  @ApiProperty({ enum: MESSAGE_TYPES, enumName: 'MessageType', example: 'text' })
  readonly type!: MessageType;

  @ApiProperty({ type: String, nullable: true, maxLength: MESSAGE_MAX_LENGTH })
  readonly body!: string | null;

  @ApiProperty({ type: String, nullable: true, example: null })
  readonly systemCode!: string | null;

  @ApiProperty({ type: Object, nullable: true, example: null })
  readonly params!: Readonly<Record<string, string>> | null;

  @ApiProperty({ example: '2026-12-08T21:40:00.000Z' })
  readonly createdAt!: string;
}

/** OpenAPI `MessagePage`: newest-first page of chat messages. */
export class MessagePageDto {
  @ApiProperty({ type: [MessageDto] })
  readonly items!: MessageDto[];

  @ApiProperty({ type: String, nullable: true, example: null })
  readonly nextBefore!: string | null;
}
