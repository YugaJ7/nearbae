import { HttpStatus, Inject, Injectable, Logger } from '@nestjs/common';
import { InjectConnection, InjectModel } from '@nestjs/mongoose';
import type { ClientSession, Connection, Model, Types } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import { INTENT_EVENTS, type IntentEventsPort } from '../../intents/intent-events.port';
import { INTENT_MODEL, type Intent } from '../../intents/intent.schema';
import { type SystemMessageKey, SystemMessages } from '../../messages/system-messages';
import { firstNameOf } from '../../nearby/nearby.mapper';
import { RealtimeEmitter } from '../../realtime/realtime-emitter';
import { USER_MODEL, type User } from '../../users/user.schema';
import { notFound, requireActiveMember, requireStatus } from '../access/group-access';
import { GroupCloser } from '../close/group-closer';
import type { GroupChange } from '../events/group-events.port';
import { GroupMutator } from '../group-mutator';
import { GROUP_MODEL, type Group } from '../group.schema';
import { decideLeave, type LeaveDecision, type RefundsDue } from './decisions';
import { GroupTimers } from './group-timers';
import { RefundReminders } from './refund-reminders';

const MAX_ATTEMPTS = 3;

/** A committed leave that kept the group alive: what the after-commit side effects need. */
interface LeftGroup {
  readonly kind: 'left';
  readonly group: Group;
  readonly change: GroupChange;
  readonly wasHost: boolean;
  readonly refundsDue: RefundsDue | null;
  /** The leaver's intents for this group, ended in the same transaction (pre-update snapshots). */
  readonly endedIntents: readonly Intent[];
}

type LeaveOutcome = LeftGroup | Extract<LeaveDecision, { kind: 'close' }>;

function busy(): AppException {
  return new AppException(
    'SERVICE_UNAVAILABLE',
    'The group is busy, try again',
    HttpStatus.SERVICE_UNAVAILABLE,
  );
}

function errorName(error: unknown): string {
  return error instanceof Error ? error.name : 'unknown';
}

/**
 * Group lifecycle operations: leave and close (`host_needed`) (ADR 0034 #10, #11). Find-more lives
 * in `FindMoreService`.
 */
@Injectable()
export class GroupLifecycleService {
  private readonly logger = new Logger(GroupLifecycleService.name);

  constructor(
    @InjectConnection() private readonly connection: Connection,
    @InjectModel(GROUP_MODEL) private readonly groups: Model<Group>,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>,
    private readonly mutator: GroupMutator,
    private readonly closer: GroupCloser,
    private readonly emitter: RealtimeEmitter,
    private readonly timers: GroupTimers,
    @Inject(INTENT_EVENTS) private readonly intentEvents: IntentEventsPort,
    private readonly systemMessages: SystemMessages,
    private readonly refundReminders: RefundReminders,
  ) {}

  /**
   * `POST /v1/groups/:groupId/leave` (state-machines §3). One transaction writes the group
   * (version-guarded), frees the leaver's `activeGroupId` and ends their intents for this group;
   * `group.updated`, pushes, the host-dropout timer and system messages follow the commit. When
   * the last joiner leaves the host alone, the close procedure runs instead (`not_enough_members`).
   */
  async leaveGroup(user: User, groupId: Types.ObjectId, now: Date = new Date()): Promise<Group> {
    for (let attempt = 1; attempt <= MAX_ATTEMPTS; attempt += 1) {
      const outcome = await this.leaveInTransaction(user._id, groupId, now);
      if (outcome.kind === 'left') {
        await this.afterLeave(user, outcome);
        return outcome.group;
      }

      const closed = await this.closer.close(
        groupId,
        'not_enough_members',
        { version: outcome.version },
        now,
      );
      if (closed !== null) {
        this.timers.disarm(groupId.toHexString());
        this.logger.log(
          { groupId: groupId.toHexString(), closed: true },
          'Member left and closed group',
        );
        if (outcome.refundsDue !== null) {
          await this.refundReminders.remindHost(groupId, outcome.refundsDue, false);
        }
        return closed.group;
      }
    }
    throw busy();
  }

  async closeGroup(user: User, groupId: Types.ObjectId, now: Date = new Date()): Promise<void> {
    for (let attempt = 1; attempt <= MAX_ATTEMPTS; attempt += 1) {
      const group = await this.groups.findById(groupId).lean<Group>().exec();
      if (group === null) throw notFound();
      requireActiveMember(group, user._id);
      requireStatus(group, ['host_needed'], 'GROUP_NOT_HOST_NEEDED');

      const closed = await this.closer.close(groupId, 'host_left', { status: 'host_needed' }, now);
      if (closed !== null) {
        this.timers.disarm(groupId.toHexString());
        this.logger.log({ groupId: groupId.toHexString() }, 'Group closed by member');
        return;
      }
    }
    throw busy();
  }

  private async leaveInTransaction(
    userId: Types.ObjectId,
    groupId: Types.ObjectId,
    now: Date,
  ): Promise<LeaveOutcome> {
    const result: { outcome: LeaveOutcome | null } = { outcome: null };
    const session = await this.connection.startSession();
    try {
      await session.withTransaction(async () => {
        result.outcome = await this.leaveInSession(userId, groupId, now, session);
      });
    } finally {
      await session.endSession();
    }
    if (result.outcome === null) throw new Error('leave transaction produced no outcome');
    return result.outcome;
  }

  private async leaveInSession(
    userId: Types.ObjectId,
    groupId: Types.ObjectId,
    now: Date,
    session: ClientSession,
  ): Promise<LeaveOutcome> {
    const decided: { decision: LeaveDecision | null } = { decision: null };
    const { group } = await this.mutator.mutate(
      groupId,
      userId,
      (current, me) => {
        const decision = decideLeave(current, me, now);
        decided.decision = decision;
        return decision.kind === 'mutate' ? decision.write : null;
      },
      session,
    );
    const decision = decided.decision;
    if (decision === null) throw new Error('leave decision missing');
    if (decision.kind === 'close') return decision;

    await this.users
      .updateOne(
        { _id: userId, activeGroupId: groupId },
        { $set: { activeGroupId: null } },
        { session },
      )
      .exec();
    const endedIntents = await this.endMemberGroupIntents(userId, groupId, now, session);
    return {
      kind: 'left',
      group,
      change: decision.write.change,
      wasHost: decision.wasHost,
      refundsDue: decision.refundsDue,
      endedIntents,
    };
  }

  /** Every side effect of a committed leave; none of them can fail the request. */
  private async afterLeave(user: User, left: LeftGroup): Promise<void> {
    const groupId = left.group._id;
    const gid = groupId.toHexString();
    // The leaver still gets this final `group.updated`, then their sockets leave the room.
    await this.mutator.publish(left.group, left.change);
    this.emitter.leaveGroupRoom(user._id.toHexString(), gid);
    for (const intent of left.endedIntents) {
      await this.safely(() => this.intentEvents.onIntentStopped(intent));
    }
    if (left.group.status === 'host_needed' && left.group.hostNeededSince !== null) {
      this.timers.armHostDropout(gid, left.group.hostNeededSince);
    }

    const name = firstNameOf(user.name);
    await this.postSystem(groupId, 'member_left', { name });
    if (left.refundsDue !== null) {
      await this.postSystem(groupId, left.wasHost ? 'refund_reminder' : 'refund_due', { name });
      await this.refundReminders.remindHost(groupId, left.refundsDue, !left.wasHost);
    }
    this.logger.log({ groupId: gid, closed: false }, 'Member left group');
  }

  /** The leaver's live intents for this group → `cancelled` (location removed), in `session`. */
  private async endMemberGroupIntents(
    userId: Types.ObjectId,
    groupId: Types.ObjectId,
    now: Date,
    session: ClientSession,
  ): Promise<Intent[]> {
    const live = await this.intents
      .find({ userId, groupId, status: 'active' })
      .session(session)
      .lean<Intent[]>()
      .exec();
    if (live.length === 0) return [];

    await this.intents
      .updateMany(
        { _id: { $in: live.map((i) => i._id) }, status: 'active' },
        { $set: { status: 'cancelled', expiresAt: now }, $unset: { location: 1 } },
        { session },
      )
      .exec();
    // Pre-update snapshots keep the location, which the nearby removal fan-out needs.
    return live.map((intent) => ({ ...intent, status: 'cancelled', expiresAt: now }));
  }

  /** System messages never fail the request: the state change is already committed (§3.6). */
  private async postSystem(
    groupId: Types.ObjectId,
    key: SystemMessageKey,
    params: Readonly<Record<string, string>>,
  ): Promise<void> {
    try {
      await this.systemMessages.post(groupId, key, params);
    } catch (error: unknown) {
      this.logger.warn(
        { groupId: groupId.toHexString(), systemCode: key, err: errorName(error) },
        'system message post failed',
      );
    }
  }

  private async safely(fn: () => void | Promise<void>): Promise<void> {
    try {
      await fn();
    } catch (error: unknown) {
      this.logger.warn({ err: errorName(error) }, 'intent event side-effect failed');
    }
  }
}
