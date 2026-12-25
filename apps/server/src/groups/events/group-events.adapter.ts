import { randomUUID } from 'node:crypto';

import { Inject, Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model, Types } from 'mongoose';

import type { NearbyAuthor } from '../../nearby/nearby.mapper';
import { copy, PUSH_TITLE } from '../../notifications/copy.en';
import type { NotificationType } from '../../notifications/notification.schema';
import { PUSH_SENDER, type PushSender } from '../../notifications/push-sender';
import { NearbyFanout } from '../../realtime/nearby-fanout';
import { RealtimeEmitter } from '../../realtime/realtime-emitter';
import { USER_MODEL, type User } from '../../users/user.schema';
import { activeMembers } from '../access/group-access';
import type { Group } from '../group.schema';
import { toGroupDto } from '../groups.mapper';
import type {
  GroupChange,
  GroupChangeKind,
  GroupClosed,
  GroupEventsPort,
} from './group-events.port';

type RtGroupChangeKind =
  | 'created'
  | 'member_joined'
  | 'member_left'
  | 'host_changed'
  | 'host_needed'
  | 'meeting_point_set'
  | 'items_changed'
  | 'item_unavailable'
  | 'payment_updated'
  | 'order_placed'
  | 'member_received'
  | 'closed';

const WIRE_KIND: Record<GroupChangeKind, RtGroupChangeKind> = {
  created: 'created',
  member_joined: 'member_joined',
  member_left: 'member_left',
  host_changed: 'host_changed',
  host_needed: 'host_needed',
  meeting_point: 'meeting_point_set',
  items_changed: 'items_changed',
  payment: 'payment_updated',
  item_unavailable: 'item_unavailable',
  order_placed: 'order_placed',
  received: 'member_received',
};

const ORDER_UPDATES_TTL_S = 60 * 60;
const AUTHOR_PROJECTION = { name: 1, avatar: 1, stats: 1 } as const;

interface OrderPushInput {
  readonly userId: Types.ObjectId;
  readonly type: NotificationType;
  readonly route: string;
  readonly eventId: string;
  readonly body: string;
  readonly tag: string;
  readonly data: Record<string, string>;
}

/**
 * Realtime + push side effects of group writes (realtime-events §3.5, §3.6; SPEC §14;
 * ADR 0034). Implementations must never throw into callers.
 */
@Injectable()
export class GroupEventsAdapter implements GroupEventsPort {
  private readonly logger = new Logger(GroupEventsAdapter.name);

  constructor(
    private readonly emitter: RealtimeEmitter,
    private readonly fanout: NearbyFanout,
    @Inject(PUSH_SENDER) private readonly push: PushSender,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
  ) {}

  async groupChanged(group: Group, change: GroupChange): Promise<void> {
    const groupId = group._id.toHexString();
    try {
      const authorsById = await this.loadAuthors(group);
      const snapshot = toGroupDto(group, authorsById);
      const wireKind = WIRE_KIND[change.kind];

      // New or joined members' sockets join the room first, so they get this event too (§2.4).
      if (change.kind === 'created' || change.kind === 'member_joined') {
        for (const member of activeMembers(group)) {
          this.emitter.joinGroupRoom(member.userId.toHexString(), groupId);
        }
      }

      const eventId = randomUUID();
      this.emitter.emitToGroup(
        groupId,
        'group.updated',
        {
          groupId,
          version: group.version,
          change: {
            kind: wireKind,
            actorId: change.actorId?.toHexString() ?? null,
            subjectUserId: change.targetId?.toHexString() ?? null,
          },
          group: snapshot,
        },
        eventId,
      );

      if (change.kind === 'member_left') {
        const leaverId = change.targetId ?? change.actorId;
        if (leaverId !== null) {
          this.emitter.leaveGroupRoom(leaverId.toHexString(), groupId);
        }
      }

      await this.dispatchChangedPushes(group, change, wireKind, eventId, authorsById);
    } catch (error: unknown) {
      this.logger.warn(
        { groupId, kind: change.kind, err: errorName(error) },
        'groupChanged side effects failed',
      );
    }
  }

  async groupClosed(closed: GroupClosed): Promise<void> {
    const groupId = closed.group._id.toHexString();
    try {
      const authorsById = await this.loadAuthors(closed.group);
      const snapshot = toGroupDto(closed.group, authorsById);
      const isCompleted = closed.reason === 'completed';

      for (const member of activeMembers(closed.group)) {
        const userId = member.userId.toHexString();
        const ratingPromptId = isCompleted ? (closed.ratingPromptIds.get(userId) ?? null) : null;
        const eventId = randomUUID();

        this.emitter.emitToUser(
          userId,
          'group.updated',
          {
            groupId,
            version: closed.group.version,
            change: { kind: 'closed', actorId: null, subjectUserId: null },
            group: snapshot,
            deleted: true,
            ...(isCompleted ? { ratingPromptId } : {}),
          },
          eventId,
        );

        await this.safely(groupId, async () => {
          if (ratingPromptId !== null) {
            await this.sendOrderPush({
              userId: member.userId,
              type: 'rate_order',
              route: `/ratings/${ratingPromptId}`,
              eventId,
              body: copy.notif_rate_order_body(),
              tag: `group:${groupId}:closed`,
              data: { groupId, ratingPromptId },
            });
          } else if (!isCompleted) {
            // Completed without a prompt: the others deleted their accounts, nobody is left to rate.
            await this.sendOrderPush({
              userId: member.userId,
              type: 'group_closed',
              route: `/groups/${groupId}`,
              eventId,
              body: copy.notif_group_closed_body(),
              tag: `group:${groupId}:closed`,
              data: { groupId },
            });
          }
        });
      }

      for (const intent of closed.endedIntents) {
        await this.safely(groupId, () =>
          isCompleted ? this.fanout.onIntentMatched(intent) : this.fanout.onIntentStopped(intent),
        );
      }
    } catch (error: unknown) {
      this.logger.warn(
        { groupId, reason: closed.reason, err: errorName(error) },
        'groupClosed side effects failed',
      );
    }
  }

  private async dispatchChangedPushes(
    group: Group,
    change: GroupChange,
    wireKind: RtGroupChangeKind,
    eventId: string,
    authorsById: ReadonlyMap<string, NearbyAuthor>,
  ): Promise<void> {
    const groupId = group._id.toHexString();
    const tag = `group:${groupId}:${wireKind}`;
    const route = `/groups/${groupId}`;
    const data = { groupId };
    const actorId = change.actorId;
    const nameOf = (userId: Types.ObjectId | null | undefined): string | undefined =>
      userId == null ? undefined : authorsById.get(userId.toHexString())?.name;

    const pushIfNotActor = async (
      recipientId: Types.ObjectId | null | undefined,
      type: NotificationType,
      body: string,
    ): Promise<void> => {
      if (recipientId == null) return;
      if (actorId !== null && recipientId.equals(actorId)) return;
      await this.safely(groupId, () =>
        this.sendOrderPush({ userId: recipientId, type, route, eventId, body, tag, data }),
      );
    };

    switch (change.kind) {
      case 'payment': {
        const subjectId = change.targetId ?? change.actorId;
        if (subjectId === null) return;
        const member = activeMembers(group).find((m) => m.userId.equals(subjectId));
        if (member === undefined) return;
        if (member.payment.status === 'sent') {
          await pushIfNotActor(
            group.hostId,
            'payment_sent',
            copy.notif_payment_sent_body(nameOf(member.userId), member.shareInr),
          );
        } else if (
          member.payment.status === 'confirmed' ||
          member.payment.status === 'cash_agreed'
        ) {
          await pushIfNotActor(
            member.userId,
            'payment_confirmed',
            copy.notif_payment_confirmed_body(nameOf(group.hostId), member.shareInr),
          );
        } else if (member.payment.status === 'pending') {
          await pushIfNotActor(
            member.userId,
            'payment_rejected',
            copy.notif_payment_rejected_body(nameOf(group.hostId)),
          );
        }
        return;
      }

      case 'order_placed': {
        const body = copy.notif_order_placed_body(nameOf(group.hostId));
        for (const member of activeMembers(group)) {
          if (member.role === 'host') continue;
          await pushIfNotActor(member.userId, 'order_placed', body);
        }
        return;
      }

      case 'item_unavailable': {
        const targetId = change.targetId;
        if (targetId === undefined) return;
        const member = activeMembers(group).find((m) => m.userId.equals(targetId));
        if (member === undefined) return;
        await pushIfNotActor(
          member.userId,
          'item_unavailable',
          copy.notif_item_unavailable_body(member.items[0]?.name),
        );
        return;
      }

      case 'member_left': {
        const leaverId = change.targetId ?? change.actorId;
        const body = copy.notif_member_left_body(nameOf(leaverId));
        for (const member of activeMembers(group)) {
          await pushIfNotActor(member.userId, 'member_left', body);
        }
        return;
      }

      case 'host_needed': {
        const body = copy.notif_host_needed_body();
        for (const member of activeMembers(group)) {
          await pushIfNotActor(member.userId, 'host_needed', body);
        }
        return;
      }

      default:
        return;
    }
  }

  private async loadAuthors(group: Group): Promise<Map<string, NearbyAuthor>> {
    const userIds = group.members.map((m) => m.userId);
    if (userIds.length === 0) return new Map();
    const authors = await this.users
      .find({ _id: { $in: userIds } }, AUTHOR_PROJECTION)
      .lean<NearbyAuthor[]>()
      .exec();
    return new Map(authors.map((a) => [a._id.toString(), a]));
  }

  private async sendOrderPush(input: OrderPushInput): Promise<void> {
    await this.push.send({
      ...input,
      category: 'order_updates',
      channelId: 'order_updates',
      title: PUSH_TITLE,
      highPriority: true,
      ttlSeconds: ORDER_UPDATES_TTL_S,
      data: { v: '1', ...input.data },
    });
  }

  private async safely(groupId: string, work: () => Promise<void>): Promise<void> {
    try {
      await work();
    } catch (error: unknown) {
      this.logger.warn({ groupId, err: errorName(error) }, 'group event dispatch failed');
    }
  }
}

function errorName(error: unknown): string {
  return error instanceof Error ? error.name : 'unknown';
}
