import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import { IsBoolean, IsIn, IsMongoId, IsOptional, IsString, MaxLength } from 'class-validator';

import { PublicUserDto } from '../nearby/nearby.mapper';
import {
  REPORT_REASONS,
  REPORT_STATUSES,
  type ReportReason,
  type ReportStatus,
} from './report.schema';
import { REPORT_DETAILS_MAX_LENGTH } from './safety.constants';

/** OpenAPI `BlockRequest`. */
export class BlockRequestDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e5f7' })
  @IsMongoId()
  readonly userId!: string;
}

/** OpenAPI `Block`. */
export class BlockDto {
  @ApiProperty({ type: PublicUserDto })
  readonly user!: PublicUserDto;

  @ApiProperty({ format: 'date-time' })
  readonly createdAt!: string;
}

/** Payload of `GET /v1/blocks`. */
export class BlockListDto {
  @ApiProperty({ type: [BlockDto] })
  readonly items!: BlockDto[];
}

/** OpenAPI `ReportRequest`. */
export class ReportRequestDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e5f7' })
  @IsMongoId()
  readonly targetUserId!: string;

  @ApiPropertyOptional({ example: '65a1f0c2e4b0a1b2c3d4e5f8' })
  @IsOptional()
  @IsMongoId()
  readonly groupId?: string | null;

  @ApiProperty({ enum: REPORT_REASONS, enumName: 'ReportReason' })
  @IsIn(REPORT_REASONS)
  readonly reason!: ReportReason;

  @ApiPropertyOptional({ maxLength: REPORT_DETAILS_MAX_LENGTH })
  @IsOptional()
  @Transform(({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim() : value))
  @IsString()
  @MaxLength(REPORT_DETAILS_MAX_LENGTH)
  readonly details?: string | null;

  @ApiPropertyOptional({ default: false })
  @IsOptional()
  @IsBoolean()
  readonly alsoBlock?: boolean;
}

/** OpenAPI `ReportCreated`. */
export class ReportCreatedDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e640' })
  readonly id!: string;

  @ApiProperty({ enum: REPORT_STATUSES, enumName: 'ReportStatus' })
  readonly status!: ReportStatus;
}
