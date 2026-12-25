import { HttpStatus, Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { InjectModel } from '@nestjs/mongoose';
import { type ClientSession, type Model, Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { Env } from '../config/env.validation';
import {
  GROUP_MODEL,
  type Group,
  type GroupMemberDoc,
  MAX_GROUP_MEMBERS,
} from '../groups/group.schema';
import { INTENT_MODEL, type Intent, thresholdOf } from '../intents/intent.schema';
import { USER_MODEL, type User } from '../users/user.schema';
import { alreadyInGroup, groupFull, HostAssignedError } from './membership-plan';
import { REQUEST_MODEL, REQUEST_PURGE_AFTER_MS, type Request } from './request.schema';

/** Extra atomic guards on {@link GroupMembershipWriter.join}. */
export interface JoinOptions {
  /** Immediate join: the group must still have no host (`hostId: null` in the filter). */
  readonly requireHostless?: boolean;
  /** Accept: the group's host must still be this user (only a host accepts for a hosted group). */
  readonly requireHostId?: Types.ObjectId;
}

export interface Party {
  readonly user: User;
  readonly intent: Intent;
}

/** What a membership write changed, for the fan-out. */
export interface MembershipChange {
  readonly group: Group;
  /** Member intents that became `matched` because the group filled (snapshots with location). */
  readonly endedIntents: Intent[];
}

/**
 * Group membership writes shared by accept and the immediate join (ADR 0033 #3–#5). Every call
 * runs inside the caller's transaction. Member intents stay `active` with `groupId` while the
 * group has room; at 4 members they all become `matched`.
 */
@Injectable()
export class GroupMembershipWriter {
  constructor(
    @InjectModel(GROUP_MODEL) private readonly groups: Model<Group>,
    @InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @InjectModel(REQUEST_MODEL) private readonly requests: Model<Request>,
    private readonly config: ConfigService<Env, true>,
  ) {}

  /** A new `host_needed` group of two (origin `match`). */
  async create(
    parties: readonly [Party, Party],
    now: Date,
    session: ClientSession,
  ): Promise<MembershipChange> {
    const groupId = new Types.ObjectId();
    for (const party of parties) await this.claimSlot(party.user._id, groupId, session);
    const members = parties.map((p) => this.member(p, now));
    const [created] = await this.groups.create(
      [
        {
          _id: groupId,
          origin: 'match',
          platform: parties[0].intent.platform,
          hostId: null,
          hostUpiId: null,
          members,
          activeCount: members.length,
          status: 'host_needed',
          version: 1,
          freeDeliveryThresholdInr: Math.max(...parties.map((p) => thresholdOf(p.intent))),
          hostNeededSince: now,
        },
      ],
      { session },
    );
    if (created === undefined) throw new Error('group insert returned nothing');
    await this.intents
      .updateMany(
        { _id: { $in: parties.map((p) => p.intent._id) }, status: 'active' },
        { $set: { groupId } },
        { session },
      )
      .exec();
    return { group: created.toObject<Group>(), endedIntents: [] };
  }

  /**
   * Adds `joiner` to an open group with room; `GROUP_FULL` otherwise. With `requireHostless`, a
   * group that has gained a host throws {@link HostAssignedError}; with `requireHostId`, a group
   * whose host is someone else throws `TARGET_NOT_AVAILABLE`.
   */
  async join(
    groupId: Types.ObjectId,
    joiner: Party,
    now: Date,
    session: ClientSession,
    options: JoinOptions = {},
  ): Promise<MembershipChange> {
    await this.claimSlot(joiner.user._id, groupId, session);
    const filter: Record<string, unknown> = {
      _id: groupId,
      status: { $in: ['open', 'host_needed'] },
      activeCount: { $lt: MAX_GROUP_MEMBERS },
    };
    if (options.requireHostless === true) filter.hostId = null;
    if (options.requireHostId !== undefined) filter.hostId = options.requireHostId;
    const group = await this.groups
      .findOneAndUpdate(
        filter,
        {
          $push: { members: this.member(joiner, now) },
          $inc: { activeCount: 1, version: 1 },
          $max: { freeDeliveryThresholdInr: thresholdOf(joiner.intent) },
        },
        { returnDocument: 'after', session },
      )
      .lean<Group>()
      .exec();
    if (group === null) throw await this.joinFailure(groupId, options, session);
    await this.intents
      .updateOne({ _id: joiner.intent._id, status: 'active' }, { $set: { groupId } }, { session })
      .exec();
    const endedIntents =
      group.activeCount >= MAX_GROUP_MEMBERS ? await this.matchAll(groupId, session) : [];
    return { group, endedIntents };
  }

  /**
   * Joiners' other pending requests → `group_joined`; when the group is full, everything pending to
   * or from any member → `group_full`. `keep` is the request being resolved.
   */
  async cancelOthers(
    group: Group,
    joinerIds: readonly Types.ObjectId[],
    keep: Types.ObjectId | null,
    now: Date,
    session: ClientSession,
  ): Promise<Request[]> {
    const cancelled = await this.cancelWhere(
      { $or: [{ fromUserId: { $in: joinerIds } }, { toUserId: { $in: joinerIds } }] },
      'group_joined',
      keep,
      now,
      session,
    );
    if (group.activeCount >= MAX_GROUP_MEMBERS) {
      const memberIds = group.members.filter((m) => m.state === 'active').map((m) => m.userId);
      cancelled.push(
        ...(await this.cancelWhere(
          { $or: [{ fromUserId: { $in: memberIds } }, { toUserId: { $in: memberIds } }] },
          'group_full',
          keep,
          now,
          session,
        )),
      );
    }
    return cancelled;
  }

  /** Why the guarded join matched nothing: full, a new host, or someone else hosts now. */
  private async joinFailure(
    groupId: Types.ObjectId,
    options: JoinOptions,
    session: ClientSession,
  ): Promise<Error> {
    const current = await this.groups
      .findOne(
        {
          _id: groupId,
          status: { $in: ['open', 'host_needed'] },
          activeCount: { $lt: MAX_GROUP_MEMBERS },
        },
        { hostId: 1 },
      )
      .session(session)
      .lean<Pick<Group, 'hostId'>>()
      .exec();
    if (current === null) return groupFull();
    if (options.requireHostless === true && current.hostId !== null) {
      return new HostAssignedError(current.hostId);
    }
    return new AppException(
      'TARGET_NOT_AVAILABLE',
      'This person is no longer available',
      HttpStatus.CONFLICT,
    );
  }

  /**
   * The user's `activeGroupId` must still be empty: this write is the "one group per user" lock. An
   * account suspended or deleted a moment ago cannot join either.
   */
  private async claimSlot(
    userId: Types.ObjectId,
    groupId: Types.ObjectId,
    session: ClientSession,
  ): Promise<void> {
    const claimed = await this.users
      .updateOne(
        { _id: userId, activeGroupId: null, status: 'active' },
        { $set: { activeGroupId: groupId } },
        { session },
      )
      .exec();
    if (claimed.modifiedCount !== 1) throw alreadyInGroup();
  }

  private member(party: Party, now: Date): GroupMemberDoc {
    return {
      userId: party.user._id,
      role: 'joiner',
      state: 'active',
      items: [],
      shareInr: 0,
      cartValueInr: party.intent.cartValueInr,
      gapInr: party.intent.freeDeliveryGapInr,
      feeSavedInr: this.config.get('DEFAULT_FEE_SAVED_INR', { infer: true }),
      payment: {
        status: 'pending',
        method: null,
        sentAt: null,
        confirmedAt: null,
        lastRemindedAt: null,
      },
      itemUnavailable: false,
      receivedAt: null,
      joinedAt: now,
      leftAt: null,
    };
  }

  /** Every live member intent `active → matched`, location removed; returns pre-update snapshots. */
  private async matchAll(groupId: Types.ObjectId, session: ClientSession): Promise<Intent[]> {
    const live = await this.intents
      .find({ groupId, status: 'active' })
      .session(session)
      .lean<Intent[]>()
      .exec();
    if (live.length === 0) return [];
    await this.intents
      .updateMany(
        { _id: { $in: live.map((i) => i._id) }, status: 'active' },
        { $set: { status: 'matched' }, $unset: { location: 1 } },
        { session },
      )
      .exec();
    return live;
  }

  private async cancelWhere(
    filter: Record<string, unknown>,
    reason: 'group_joined' | 'group_full',
    keep: Types.ObjectId | null,
    now: Date,
    session: ClientSession,
  ): Promise<Request[]> {
    const pending = await this.requests
      .find({ ...filter, status: 'pending', ...(keep !== null ? { _id: { $ne: keep } } : {}) })
      .session(session)
      .lean<Request[]>()
      .exec();
    if (pending.length === 0) return [];
    const set = {
      status: 'cancelled' as const,
      cancelReason: reason,
      respondedAt: now,
      purgeAt: new Date(now.getTime() + REQUEST_PURGE_AFTER_MS),
    };
    await this.requests
      .updateMany(
        { _id: { $in: pending.map((r) => r._id) }, status: 'pending' },
        { $set: set },
        { session },
      )
      .exec();
    return pending.map((r) => ({ ...r, ...set }));
  }
}
