import { Inject, Injectable, Logger } from '@nestjs/common';
import { InjectConnection, InjectModel } from '@nestjs/mongoose';
import { type ClientSession, type Connection, type QueryFilter, type Model, Types } from 'mongoose';

import { INTENT_MODEL, type Intent } from '../../intents/intent.schema';
import { MESSAGE_MODEL, type Message } from '../../messages/message.schema';
import { firstNameOf } from '../../nearby/nearby.mapper';
import {
  chatCollapseKey,
  type InboxNotification,
  NOTIFICATION_MODEL,
} from '../../notifications/notification.schema';
import { ORDER_HISTORY_MODEL, type OrderHistory } from '../../orders/order-history.schema';
import {
  RATING_PROMPT_MODEL,
  RATING_PROMPT_TTL_MS,
  type RatingPrompt,
} from '../../ratings/rating-prompt.schema';
import { RealtimeEmitter } from '../../realtime/realtime-emitter';
import { REQUEST_MODEL, type Request } from '../../requests/request.schema';
import { USER_MODEL, type User } from '../../users/user.schema';
import { activeMembers } from '../access/group-access';
import { GROUP_EVENTS, type GroupClosed, type GroupEventsPort } from '../events/group-events.port';
import {
  GROUP_MODEL,
  type Group,
  type GroupCloseReason,
  type GroupMemberDoc,
} from '../group.schema';

type MemberUser = Pick<User, '_id' | 'name' | 'avatar' | 'status'>;

const DELETED_USER_NAME = 'Deleted user';

/**
 * The close procedure (state-machines §3, ADR 0034 #1, #5, #6, ADR 0020, 0023). One transaction:
 * delete the group (guarded, so a second close is a no-op), free every member's `activeGroupId`,
 * end every intent linked to the group, delete its messages, their inbox rows and its requests.
 * Only `completed` also credits stats and fees, writes `orderHistory` and creates rating prompts.
 * Events go out after commit; callers never see a half-closed group. Chat written while the
 * transaction ran is invisible to it, so it is swept once more after the commit.
 */
@Injectable()
export class GroupCloser {
  private readonly logger = new Logger(GroupCloser.name);

  constructor(
    @InjectConnection() private readonly connection: Connection,
    @InjectModel(GROUP_MODEL) private readonly groups: Model<Group>,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>,
    @InjectModel(REQUEST_MODEL) private readonly requests: Model<Request>,
    @InjectModel(MESSAGE_MODEL) private readonly messages: Model<Message>,
    @InjectModel(ORDER_HISTORY_MODEL) private readonly history: Model<OrderHistory>,
    @InjectModel(RATING_PROMPT_MODEL) private readonly prompts: Model<RatingPrompt>,
    @InjectModel(NOTIFICATION_MODEL) private readonly inbox: Model<InboxNotification>,
    @Inject(GROUP_EVENTS) private readonly events: GroupEventsPort,
    private readonly emitter: RealtimeEmitter,
  ) {}

  /**
   * Closes and deletes the group when `guard` (merged with `_id`) still matches; returns `null`
   * when it no longer does (already closed, or the state moved on), which callers treat as a no-op.
   */
  async close(
    groupId: Types.ObjectId,
    reason: GroupCloseReason,
    guard: QueryFilter<Group>,
    now: Date = new Date(),
  ): Promise<GroupClosed | null> {
    const result: { closed: GroupClosed | null } = { closed: null };
    const session = await this.connection.startSession();
    try {
      await session.withTransaction(async () => {
        result.closed = await this.closeInSession(groupId, reason, guard, now, session);
      });
    } finally {
      await session.endSession();
    }
    if (result.closed !== null) {
      await this.sweepLateChat(result.closed.group);
      await this.publish(result.closed);
    }
    return result.closed;
  }

  private async closeInSession(
    groupId: Types.ObjectId,
    reason: GroupCloseReason,
    guard: QueryFilter<Group>,
    now: Date,
    session: ClientSession,
  ): Promise<GroupClosed | null> {
    const group = await this.groups
      .findOneAndDelete({ ...guard, _id: groupId }, { session })
      .lean<Group>()
      .exec();
    if (group === null) return null;

    await this.users
      .updateMany({ activeGroupId: groupId }, { $set: { activeGroupId: null } }, { session })
      .exec();
    const endedIntents = await this.endIntents(groupId, reason, now, session);
    await this.deleteChat(group, session);
    await this.requests.deleteMany({ groupId }, { session }).exec();

    const ratingPromptIds =
      reason === 'completed'
        ? await this.recordCompletion(group, now, session)
        : new Map<string, string>();
    return {
      group: { ...group, status: 'closed', closeReason: reason },
      reason,
      ratingPromptIds,
      endedIntents,
    };
  }

  /** The group's messages and their inbox rows (ADR 0034 #1). */
  private async deleteChat(
    group: Pick<Group, '_id' | 'members'>,
    session?: ClientSession,
  ): Promise<void> {
    const options = session === undefined ? {} : { session };
    await this.messages.deleteMany({ groupId: group._id }, options).exec();
    await this.inbox
      .deleteMany(
        {
          userId: { $in: group.members.map((m) => m.userId) },
          collapseKey: chatCollapseKey(group._id),
        },
        options,
      )
      .exec();
  }

  private async sweepLateChat(group: Pick<Group, '_id' | 'members'>): Promise<void> {
    try {
      await this.deleteChat(group);
    } catch (error: unknown) {
      this.logger.warn(
        {
          groupId: group._id.toHexString(),
          err: error instanceof Error ? error.name : 'unknown',
        },
        'late chat clean-up failed',
      );
    }
  }

  /** Every live intent linked to the group ends (`matched` after an order, else `cancelled`). */
  private async endIntents(
    groupId: Types.ObjectId,
    reason: GroupCloseReason,
    now: Date,
    session: ClientSession,
  ): Promise<Intent[]> {
    const live = await this.intents
      .find({ groupId, status: 'active' })
      .session(session)
      .lean<Intent[]>()
      .exec();
    if (live.length === 0) return [];
    await this.intents
      .updateMany(
        { _id: { $in: live.map((i) => i._id) }, status: 'active' },
        {
          $set: { status: reason === 'completed' ? 'matched' : 'cancelled', expiresAt: now },
          $unset: { location: 1 },
        },
        { session },
      )
      .exec();
    return live;
  }

  /** Stats + fees for every active member (host included, ADR 0019 #9), history rows, prompts. */
  private async recordCompletion(
    group: Group,
    now: Date,
    session: ClientSession,
  ): Promise<Map<string, string>> {
    const members = activeMembers(group);
    const users = await this.users
      .find({ _id: { $in: members.map((m) => m.userId) } }, { name: 1, avatar: 1, status: 1 })
      .session(session)
      .lean<MemberUser[]>()
      .exec();
    // A deleted account (or one already purged) gets no stats, history or prompt, and nobody rates it.
    const byId = new Map(
      users.filter((u) => u.status !== 'deleted').map((u) => [u._id.toHexString(), u]),
    );
    const isLive = (member: GroupMemberDoc): boolean => byId.has(member.userId.toHexString());
    const orderRef = group._id.toHexString();
    const promptIds = new Map<string, string>();

    for (const member of members.filter(isLive)) {
      const id = member.userId.toHexString();
      const others = members.filter((m) => !m.userId.equals(member.userId));
      await this.users
        .updateOne(
          { _id: member.userId },
          { $inc: { 'stats.ordersPooled': 1, 'stats.feesSavedInr': member.feeSavedInr } },
          { session },
        )
        .exec();
      await this.history.create(
        [
          {
            userId: member.userId,
            groupRef: orderRef,
            closedAt: now,
            platform: group.platform,
            origin: group.origin,
            groupSize: members.length,
            role: member.role,
            cartValueInr: member.cartValueInr,
            shareInr: member.shareInr,
            feeSavedInr: member.feeSavedInr,
            coMembers: others.map((o) =>
              isLive(o) ? firstNameOf(byId.get(o.userId.toHexString())?.name) : DELETED_USER_NAME,
            ),
            coMemberIds: others.map((o) => o.userId),
          },
        ],
        { session },
      );
      const rateable = others.filter(isLive);
      if (rateable.length === 0) continue;
      const promptId = new Types.ObjectId();
      await this.prompts.create(
        [
          {
            _id: promptId,
            userId: member.userId,
            orderRef,
            platform: group.platform,
            closedAt: now,
            targets: rateable.map((o) => {
              const user = byId.get(o.userId.toHexString());
              return {
                userId: o.userId,
                firstName: firstNameOf(user?.name),
                avatar: user?.avatar ?? { type: 'initial', value: 'blue' },
              };
            }),
            expiresAt: new Date(now.getTime() + RATING_PROMPT_TTL_MS),
          },
        ],
        { session },
      );
      promptIds.set(id, promptId.toHexString());
    }
    return promptIds;
  }

  private async publish(closed: GroupClosed): Promise<void> {
    const groupId = closed.group._id.toHexString();
    try {
      this.emitter.closeGroupRoom(groupId);
      await this.events.groupClosed(closed);
    } catch (error: unknown) {
      this.logger.warn(
        { groupId, reason: closed.reason, err: error instanceof Error ? error.name : 'unknown' },
        'group close publish failed',
      );
    }
  }
}
