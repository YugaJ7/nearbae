import { HttpStatus } from '@nestjs/common';
import type { Types } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import type { ErrorCode } from '../../common/errors/error-code';
import type { Group, GroupMemberDoc, GroupStatus } from '../group.schema';

/**
 * Pure authorization guards for group actions (ADR 0025, ADR 0034). A caller who is not an active
 * member always gets 404, never 403, so group ids cannot be probed. Role errors are only raised for
 * active members.
 */

export function notFound(): AppException {
  return new AppException('NOT_FOUND', 'Group not found', HttpStatus.NOT_FOUND);
}

/** The caller's active member entry, or 404. */
export function requireActiveMember(group: Group, userId: Types.ObjectId): GroupMemberDoc {
  const member = group.members.find((m) => m.state === 'active' && m.userId.equals(userId));
  if (member === undefined) throw notFound();
  return member;
}

/** The caller must be the current host (`NOT_HOST`, 403). */
export function requireHost(group: Group, userId: Types.ObjectId): GroupMemberDoc {
  const member = requireActiveMember(group, userId);
  if (group.hostId === null || !group.hostId.equals(userId) || member.role !== 'host') {
    throw new AppException('NOT_HOST', 'Only the host can do this', HttpStatus.FORBIDDEN);
  }
  return member;
}

/** The caller must be an active joiner, not the host (`NOT_JOINER`, 403). */
export function requireJoiner(group: Group, userId: Types.ObjectId): GroupMemberDoc {
  const member = requireActiveMember(group, userId);
  if (member.role !== 'joiner') {
    throw new AppException('NOT_JOINER', 'Only a joiner can do this', HttpStatus.FORBIDDEN);
  }
  return member;
}

/** Another active member addressed by a host action (404 when absent or left). */
export function requireActiveTarget(group: Group, targetId: Types.ObjectId): GroupMemberDoc {
  const member = group.members.find((m) => m.state === 'active' && m.userId.equals(targetId));
  if (member === undefined) throw notFound();
  return member;
}

/** The group must be in one of `allowed`; otherwise `code` (409). */
export function requireStatus(
  group: Group,
  allowed: readonly GroupStatus[],
  code: ErrorCode = 'GROUP_NOT_OPEN',
): void {
  if (!allowed.includes(group.status)) {
    throw new AppException(code, `Group is ${group.status}`, HttpStatus.CONFLICT);
  }
}

/** Active members, in join order. */
export function activeMembers(group: Group): GroupMemberDoc[] {
  return group.members.filter((m) => m.state === 'active');
}
