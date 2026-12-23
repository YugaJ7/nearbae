import { ApiProperty } from '@nestjs/swagger';

import { PLATFORMS, type Platform } from '../app-config/app-config.dto';
import { type NearbyAuthor, PublicUserDto, toPublicUserDto } from '../nearby/nearby.mapper';
import {
  type Group,
  GROUP_STATUSES,
  type GroupMemberDoc,
  type GroupStatus,
  MEMBER_ROLES,
  MEMBER_STATES,
  type MemberRole,
  type MemberState,
  PAYMENT_STATUSES,
  type PaymentStatus,
} from './group.schema';

/** OpenAPI `GroupItem`: one line of a member's list (ADR 0034 #2). */
export class GroupItemDto {
  @ApiProperty({ minLength: 1, maxLength: 60, example: 'Amul milk 500 ml' })
  readonly name!: string;

  @ApiProperty({ minimum: 1, maximum: 99, example: 1 })
  readonly quantity!: number;

  @ApiProperty({ type: Number, nullable: true, minimum: 0, example: 34 })
  readonly amountInr!: number | null;
}

/** OpenAPI `MemberPayment`. */
export class MemberPaymentDto {
  @ApiProperty({ type: String, nullable: true, enum: ['upi', 'cash'], example: null })
  readonly method!: 'upi' | 'cash' | null;

  @ApiProperty({ enum: PAYMENT_STATUSES, enumName: 'PaymentStatus', example: 'pending' })
  readonly status!: PaymentStatus;

  @ApiProperty({ type: String, format: 'date-time', nullable: true, example: null })
  readonly sentAt!: string | null;

  @ApiProperty({ type: String, format: 'date-time', nullable: true, example: null })
  readonly confirmedAt!: string | null;
}

/** OpenAPI `GroupMember`. */
export class GroupMemberDto {
  @ApiProperty({ type: PublicUserDto })
  readonly user!: PublicUserDto;

  @ApiProperty({ enum: MEMBER_ROLES, enumName: 'MemberRole', example: 'joiner' })
  readonly role!: MemberRole;

  @ApiProperty({ enum: MEMBER_STATES, enumName: 'MemberState', example: 'active' })
  readonly state!: MemberState;

  @ApiProperty({ type: [GroupItemDto] })
  readonly items!: GroupItemDto[];

  @ApiProperty({ minimum: 0, example: 34 })
  readonly shareInr!: number;

  @ApiProperty({ minimum: 0, example: 120 })
  readonly cartValueInr!: number;

  @ApiProperty({ minimum: 0, example: 79 })
  readonly gapInr!: number;

  @ApiProperty({ type: MemberPaymentDto })
  readonly payment!: MemberPaymentDto;

  @ApiProperty({ example: false })
  readonly itemUnavailable!: boolean;

  @ApiProperty({ type: String, format: 'date-time', nullable: true, example: null })
  readonly receivedAt!: string | null;

  @ApiProperty({ format: 'date-time', example: '2026-12-08T21:04:10.000Z' })
  readonly joinedAt!: string;

  @ApiProperty({ type: String, format: 'date-time', nullable: true, example: null })
  readonly leftAt!: string | null;
}

/** OpenAPI `MeetingPoint`. */
export class MeetingPointDto {
  @ApiProperty({ maxLength: 60, example: 'Block C lobby' })
  readonly label!: string;

  @ApiProperty({ type: String, maxLength: 120, nullable: true, example: null })
  readonly note!: string | null;

  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e5f7' })
  readonly setBy!: string;

  @ApiProperty({ format: 'date-time', example: '2026-12-08T21:05:00.000Z' })
  readonly setAt!: string;
}

/** OpenAPI `Group` snapshot served only to current active members (deleted at close, ADR 0034 #1). */
export class GroupDto {
  @ApiProperty({ example: '65a1f0c2e4b0a1b2c3d4e5f8' })
  readonly id!: string;

  @ApiProperty({ minimum: 1, example: 1 })
  readonly version!: number;

  @ApiProperty({ enum: ['match', 'run'], enumName: 'GroupOrigin', example: 'match' })
  readonly origin!: 'match' | 'run';

  @ApiProperty({ type: String, nullable: true, example: null })
  readonly runId!: string | null;

  @ApiProperty({ enum: PLATFORMS, enumName: 'Platform', example: 'blinkit' })
  readonly platform!: Platform;

  @ApiProperty({ enum: GROUP_STATUSES, enumName: 'GroupStatus', example: 'open' })
  readonly status!: GroupStatus;

  @ApiProperty({ type: String, nullable: true, example: null })
  readonly closeReason!: string | null;

  @ApiProperty({ type: String, nullable: true, example: '65a1f0c2e4b0a1b2c3d4e5f7' })
  readonly hostId!: string | null;

  @ApiProperty({ type: String, nullable: true, example: 'neha@oksbi' })
  readonly hostUpiId!: string | null;

  @ApiProperty({ type: [GroupMemberDto] })
  readonly members!: GroupMemberDto[];

  @ApiProperty({ type: MeetingPointDto, nullable: true })
  readonly meetingPoint!: MeetingPointDto | null;

  @ApiProperty({ type: Number, nullable: true, example: 199 })
  readonly freeDeliveryThresholdInr!: number | null;

  @ApiProperty({ minimum: 0, example: 174 })
  readonly totalInr!: number;

  @ApiProperty({ minimum: 0, example: 240 })
  readonly cartValueInr!: number;

  @ApiProperty({ minimum: 0, example: 0 })
  readonly remainingGapInr!: number;

  @ApiProperty({ type: String, format: 'date-time', nullable: true, example: null })
  readonly hostNeededSince!: string | null;

  @ApiProperty({ type: String, format: 'date-time', nullable: true, example: null })
  readonly orderPlacedAt!: string | null;

  @ApiProperty({ type: String, format: 'date-time', nullable: true, example: null })
  readonly closedAt!: string | null;

  @ApiProperty({ format: 'date-time', example: '2026-12-08T21:04:10.000Z' })
  readonly createdAt!: string;
}

function isoOrNull(value: Date | null | undefined): string | null {
  return value != null ? value.toISOString() : null;
}

function fallbackAuthor(userId: string): NearbyAuthor {
  return {
    _id: userId as unknown as NearbyAuthor['_id'],
    name: 'Deleted user',
    avatar: { type: 'initial', value: 'blue' },
    stats: { ratingUp: 0, ratingDown: 0, ordersPooled: 0, feesSavedInr: 0 },
  };
}

function toGroupMemberDto(
  member: GroupMemberDoc,
  authorsById: ReadonlyMap<string, NearbyAuthor>,
): GroupMemberDto {
  const userId = member.userId.toString();
  const author = authorsById.get(userId) ?? fallbackAuthor(userId);
  return {
    user: toPublicUserDto(author),
    role: member.role,
    state: member.state,
    items: member.items.map((i) => ({
      name: i.name,
      quantity: i.quantity,
      amountInr: i.amountInr,
    })),
    shareInr: member.shareInr,
    cartValueInr: member.cartValueInr,
    gapInr: member.gapInr,
    payment: {
      method: member.payment.method,
      status: member.payment.status,
      sentAt: isoOrNull(member.payment.sentAt),
      confirmedAt: isoOrNull(member.payment.confirmedAt),
    },
    itemUnavailable: member.itemUnavailable,
    receivedAt: member.receivedAt !== null ? member.receivedAt.toISOString() : null,
    joinedAt: member.joinedAt.toISOString(),
    leftAt: member.leftAt !== null ? member.leftAt.toISOString() : null,
  };
}

/**
 * Maps a `Group` document to OpenAPI `Group`.
 * `hostUpiId` is included because only current active members can read a group.
 */
export function toGroupDto(group: Group, authorsById: ReadonlyMap<string, NearbyAuthor>): GroupDto {
  const active = group.members.filter((m) => m.state === 'active');
  const totalInr = active.reduce((sum, m) => sum + m.shareInr, 0);
  const cartValueInr = active.reduce((sum, m) => sum + m.cartValueInr, 0);
  const threshold = group.freeDeliveryThresholdInr ?? cartValueInr;

  return {
    id: group._id.toString(),
    version: group.version,
    origin: group.origin,
    runId: null,
    platform: group.platform,
    status: group.status,
    closeReason: group.closeReason,
    hostId: group.hostId !== null ? group.hostId.toString() : null,
    hostUpiId: group.hostUpiId,
    members: group.members.map((m) => toGroupMemberDto(m, authorsById)),
    meetingPoint:
      group.meetingPoint !== null
        ? {
            label: group.meetingPoint.label,
            note: group.meetingPoint.note,
            setBy: group.meetingPoint.setBy.toString(),
            setAt: group.meetingPoint.setAt.toISOString(),
          }
        : null,
    freeDeliveryThresholdInr: group.freeDeliveryThresholdInr,
    totalInr,
    cartValueInr,
    remainingGapInr: Math.max(0, threshold - cartValueInr),
    hostNeededSince: isoOrNull(group.hostNeededSince),
    orderPlacedAt: isoOrNull(group.orderPlacedAt),
    closedAt: null,
    createdAt: group.createdAt.toISOString(),
  };
}
