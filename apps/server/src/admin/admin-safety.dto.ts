import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import {
  IsEmail,
  IsIn,
  IsInt,
  IsMongoId,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
  MinLength,
} from 'class-validator';

import {
  type Report,
  REPORT_ACTIONS,
  REPORT_REASONS,
  REPORT_STATUSES,
  type ReportAction,
  type ReportReason,
  type ReportStatus,
} from '../safety/report.schema';
import {
  ADMIN_NOTE_MAX_LENGTH,
  SUSPEND_REASON_MAX_LENGTH,
  SUSPEND_REASON_MIN_LENGTH,
} from '../safety/safety.constants';
import { EMAIL_MAX_LENGTH } from '../users/user.constants';

export const REPORT_PAGE_LIMIT_DEFAULT = 20;
const REPORT_PAGE_LIMIT_MAX = 50;

const trimmed = ({ value }: { value: unknown }): unknown =>
  typeof value === 'string' ? value.trim() : value;

/** Query parameters for `GET /v1/admin/reports`. */
export class ListReportsQueryDto {
  @ApiPropertyOptional({ enum: REPORT_STATUSES, enumName: 'ReportStatus' })
  @IsOptional()
  @IsIn(REPORT_STATUSES)
  readonly status?: ReportStatus;

  @ApiPropertyOptional({ description: 'Cursor from the previous page `nextBefore`.' })
  @IsOptional()
  @IsMongoId()
  readonly before?: string;

  @ApiPropertyOptional({ minimum: 1, maximum: REPORT_PAGE_LIMIT_MAX, default: 20 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(REPORT_PAGE_LIMIT_MAX)
  readonly limit?: number;
}

/** OpenAPI `AdminReportUpdate`. */
export class AdminReportUpdateDto {
  @ApiProperty({ enum: ['actioned', 'dismissed'] })
  @IsIn(['actioned', 'dismissed'])
  readonly status!: 'actioned' | 'dismissed';

  @ApiProperty({ enum: REPORT_ACTIONS, enumName: 'ReportAction' })
  @IsIn(REPORT_ACTIONS)
  readonly action!: ReportAction;

  @ApiPropertyOptional({ maxLength: ADMIN_NOTE_MAX_LENGTH })
  @IsOptional()
  @Transform(trimmed)
  @IsString()
  @MaxLength(ADMIN_NOTE_MAX_LENGTH)
  readonly note?: string;
}

/** OpenAPI `AdminSuspendRequest`. */
export class AdminSuspendRequestDto {
  @ApiProperty({ minLength: SUSPEND_REASON_MIN_LENGTH, maxLength: SUSPEND_REASON_MAX_LENGTH })
  @Transform(trimmed)
  @IsString()
  @MinLength(SUSPEND_REASON_MIN_LENGTH)
  @MaxLength(SUSPEND_REASON_MAX_LENGTH)
  readonly reason!: string;
}

/** OpenAPI `AdminDeleteUserRequest`. */
export class AdminDeleteUserRequestDto {
  @ApiProperty({ format: 'email', maxLength: EMAIL_MAX_LENGTH })
  @Transform(trimmed)
  @IsEmail()
  @MaxLength(EMAIL_MAX_LENGTH)
  readonly email!: string;
}

class EvidenceMessageDto {
  @ApiProperty()
  readonly senderId!: string;

  @ApiProperty()
  readonly body!: string;

  @ApiProperty({ format: 'date-time' })
  readonly createdAt!: string;
}

class EvidenceDto {
  @ApiProperty({ type: [EvidenceMessageDto] })
  readonly messages!: EvidenceMessageDto[];
}

class ResolutionDto {
  @ApiProperty({ enum: REPORT_ACTIONS, enumName: 'ReportAction' })
  readonly action!: ReportAction;

  @ApiPropertyOptional()
  readonly note?: string;

  @ApiProperty()
  readonly adminId!: string;

  @ApiProperty({ format: 'date-time' })
  readonly resolvedAt!: string;
}

/** OpenAPI `AdminReport`. */
export class AdminReportDto {
  @ApiProperty()
  readonly id!: string;

  @ApiProperty()
  readonly reporterId!: string;

  @ApiProperty()
  readonly targetUserId!: string;

  @ApiProperty({ type: String, nullable: true })
  readonly groupId!: string | null;

  @ApiProperty({ enum: REPORT_REASONS, enumName: 'ReportReason' })
  readonly reason!: ReportReason;

  @ApiProperty({ type: String, nullable: true })
  readonly details!: string | null;

  @ApiProperty({ type: EvidenceDto, nullable: true })
  readonly evidence!: EvidenceDto | null;

  @ApiProperty({ minimum: 0 })
  readonly targetOpenReportCount!: number;

  @ApiProperty({ enum: REPORT_STATUSES, enumName: 'ReportStatus' })
  readonly status!: ReportStatus;

  @ApiProperty({ type: ResolutionDto, nullable: true })
  readonly resolution!: ResolutionDto | null;

  @ApiProperty({ format: 'date-time' })
  readonly createdAt!: string;
}

/** OpenAPI `AdminReportPage`. */
export class AdminReportPageDto {
  @ApiProperty({ type: [AdminReportDto] })
  readonly items!: AdminReportDto[];

  @ApiProperty({ type: String, nullable: true })
  readonly nextBefore!: string | null;
}

export function toAdminReportDto(
  report: Report,
  openCounts: ReadonlyMap<string, number>,
): AdminReportDto {
  const { resolution, evidence } = report;
  const targetUserId = report.targetUserId.toHexString();
  return {
    id: report._id.toHexString(),
    reporterId: report.reporterId.toHexString(),
    targetUserId,
    groupId: report.groupId?.toHexString() ?? null,
    reason: report.reason,
    details: report.details ?? null,
    evidence:
      evidence === undefined
        ? null
        : {
            messages: evidence.messages.map((message) => ({
              senderId: message.senderId.toHexString(),
              body: message.body,
              createdAt: message.createdAt.toISOString(),
            })),
          },
    targetOpenReportCount: openCounts.get(targetUserId) ?? 0,
    status: report.status,
    resolution:
      resolution === undefined
        ? null
        : {
            action: resolution.action,
            ...(resolution.note === undefined ? {} : { note: resolution.note }),
            adminId: resolution.adminId.toHexString(),
            resolvedAt: resolution.resolvedAt.toISOString(),
          },
    createdAt: report.createdAt.toISOString(),
  };
}
