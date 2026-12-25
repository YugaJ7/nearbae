import { HttpStatus, Inject, Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { type Model, type QueryFilter, Types } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import { INTENT_MODEL, type Intent } from '../../intents/intent.schema';
import { firstNameOf } from '../../nearby/nearby.mapper';
import { copy, PUSH_TITLE } from '../../notifications/copy.en';
import { PUSH_SENDER, type PushSender } from '../../notifications/push-sender';
import { NearbyFanout } from '../../realtime/nearby-fanout';
import type { User } from '../../users/user.schema';
import { activeMembers, notFound } from '../access/group-access';
import { GroupCloser } from '../close/group-closer';
import { GroupMutator } from '../group-mutator';
import {
  GROUP_MODEL,
  type Group,
  type GroupItem,
  type PaymentMethod,
  type PaymentStatus,
} from '../group.schema';
import { hasPaidHost } from '../lifecycle/decisions';
import { GroupTimers } from '../lifecycle/group-timers';
import {
  confirmPayment,
  markPayment,
  rejectPayment,
  REMIND_INTERVAL_MS,
  remindPayment,
} from '../payments/payment-rules';
import {
  decideBecomeHost,
  decideMarkItemUnavailable,
  decideMarkOrderPlaced,
  decideMarkReceived,
  decideSetMeetingPoint,
  decideSetMyItems,
  decideSettleClosedAccount,
} from './decisions';
import { GroupActionMessages } from './group-action-messages';
import type { MeetingPointRequestDto, MyItemsRequestDto } from './group-actions.dto';

const REMIND_MAX_ATTEMPTS = 2;
/** ADR 0034 #8: a reminder is allowed only while the target has not paid. */
const REMINDABLE: readonly PaymentStatus[] = ['pending', 'cash_proposed'];

@Injectable()
export class GroupActionsService {
  private readonly logger = new Logger(GroupActionsService.name);

  constructor(
    private readonly mutator: GroupMutator,
    private readonly closer: GroupCloser,
    @InjectModel(GROUP_MODEL) private readonly groups: Model<Group>,
    @InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>,
    @Inject(PUSH_SENDER) private readonly push: PushSender,
    private readonly fanout: NearbyFanout,
    private readonly messages: GroupActionMessages,
    private readonly timers: GroupTimers,
  ) {}

  async becomeHost(user: User, groupId: Types.ObjectId): Promise<Group> {
    const hostUpiId = user.upiId ?? null;
    const { group, changed } = await this.mutator.mutate(groupId, user._id, (g) =>
      decideBecomeHost(g, user._id, hostUpiId),
    );
    if (changed) {
      this.timers.disarm(groupId.toHexString());
      await this.messages.post(groupId, 'host_changed', { name: firstNameOf(user.name) });
    }
    return group;
  }

  async setMeetingPoint(
    user: User,
    groupId: Types.ObjectId,
    dto: MeetingPointRequestDto,
  ): Promise<Group> {
    const { group, changed } = await this.mutator.mutate(groupId, user._id, (g) =>
      decideSetMeetingPoint(g, user._id, dto, new Date()),
    );
    if (changed && group.meetingPoint !== null) {
      await this.messages.post(groupId, 'meeting_point_set', { label: group.meetingPoint.label });
    }
    return group;
  }

  async setMyItems(user: User, groupId: Types.ObjectId, dto: MyItemsRequestDto): Promise<Group> {
    const items: GroupItem[] = dto.items.map((item) => ({
      name: item.name.trim(),
      quantity: item.quantity,
      amountInr: item.amountInr ?? null,
    }));
    // The mutator may re-decide on a race; the last decision is the one that was written.
    const outcome: { shareChanged: boolean } = { shareChanged: false };
    const { group } = await this.mutator.mutate(groupId, user._id, (g) => {
      const decision = decideSetMyItems(g, user._id, items, dto.shareInr);
      outcome.shareChanged = decision.shareChanged;
      return decision.write;
    });
    if (outcome.shareChanged) {
      await this.messages.post(groupId, 'share_changed', { name: firstNameOf(user.name) });
    }
    return group;
  }

  /** Joiner: UPI sent or cash proposed. No system message: the host gets a push instead. */
  async markMyPayment(user: User, groupId: Types.ObjectId, method: PaymentMethod): Promise<Group> {
    const { group } = await this.mutator.mutate(groupId, user._id, (g) =>
      markPayment(g, user._id, method, new Date()),
    );
    return group;
  }

  async confirmPayment(
    user: User,
    groupId: Types.ObjectId,
    targetId: Types.ObjectId,
  ): Promise<Group> {
    const { group, changed } = await this.mutator.mutate(groupId, user._id, (g) =>
      confirmPayment(g, user._id, targetId, new Date()),
    );
    if (changed) await this.messages.postWithMemberName(groupId, 'payment_confirmed', targetId);
    return group;
  }

  /** Host: "not received" / cash rejected. No system message: the joiner gets a push instead. */
  async rejectPayment(
    user: User,
    groupId: Types.ObjectId,
    targetId: Types.ObjectId,
  ): Promise<Group> {
    const { group } = await this.mutator.mutate(groupId, user._id, (g) =>
      rejectPayment(g, user._id, targetId),
    );
    return group;
  }

  /** Host: payment reminder push (ADR 0034 #8). No `version` bump, no system message. */
  async remindPayment(
    user: User,
    groupId: Types.ObjectId,
    targetId: Types.ObjectId,
  ): Promise<void> {
    await this.recordReminder(user, groupId, targetId, new Date());
    try {
      await this.push.send({
        userId: targetId,
        category: 'order_updates',
        type: 'payment_reminder',
        route: `/groups/${groupId.toHexString()}`,
        eventId: new Types.ObjectId().toHexString(),
        title: PUSH_TITLE,
        body: copy.notif_payment_reminder_body(user.name),
        channelId: 'order_updates',
      });
    } catch (error: unknown) {
      this.logger.warn(
        {
          groupId: groupId.toHexString(),
          targetId: targetId.toHexString(),
          err: errorName(error),
        },
        'payment reminder push failed',
      );
    }
  }

  /**
   * Writes the target's `lastRemindedAt` alone (positional `$set`, guarded by the same rules in
   * the filter), so it never rewrites the members array of a concurrent write. `remindPayment`
   * re-checks the rules on fresh state to return the right error when the guard no longer matches.
   */
  private async recordReminder(
    user: User,
    groupId: Types.ObjectId,
    targetId: Types.ObjectId,
    now: Date,
  ): Promise<void> {
    for (let attempt = 1; attempt <= REMIND_MAX_ATTEMPTS; attempt += 1) {
      const current = await this.groups.findById(groupId).lean<Group>().exec();
      if (current === null) throw notFound();
      remindPayment(current, user._id, targetId, now); // validation only; its array is not written
      const result = await this.groups
        .updateOne(
          reminderFilter(groupId, user._id, targetId, now),
          { $set: { 'members.$[target].payment.lastRemindedAt': now } },
          { arrayFilters: [{ 'target.userId': targetId, 'target.state': 'active' }] },
        )
        .exec();
      if (result.matchedCount === 1) return;
    }
    throw new AppException(
      'SERVICE_UNAVAILABLE',
      'The group is busy, try again',
      HttpStatus.SERVICE_UNAVAILABLE,
    );
  }

  async markItemUnavailable(
    user: User,
    groupId: Types.ObjectId,
    targetId: Types.ObjectId,
  ): Promise<Group> {
    const { group, changed } = await this.mutator.mutate(groupId, user._id, (g) =>
      decideMarkItemUnavailable(g, user._id, targetId),
    );
    if (changed) {
      await this.messages.postWithMemberName(groupId, 'item_unavailable', targetId);
      const target = activeMembers(group).find((m) => m.userId.equals(targetId));
      if (target !== undefined && hasPaidHost(target)) {
        await this.messages.postWithMemberName(groupId, 'refund_item_unavailable', targetId);
      }
    }
    return group;
  }

  async markOrderPlaced(user: User, groupId: Types.ObjectId): Promise<Group> {
    const now = new Date();
    const { group } = await this.mutator.mutate(groupId, user._id, (g) =>
      decideMarkOrderPlaced(g, user._id, now),
    );
    this.timers.armDeliveryReminders(groupId.toHexString(), group.orderPlacedAt ?? now);
    await this.messages.post(groupId, 'order_placed', { name: firstNameOf(user.name) });
    await this.endGroupIntents(groupId, now);
    return group;
  }

  /**
   * After "Order placed" every intent linked to the group ends (`matched`) and viewers get a
   * nearby `removed`. Best effort: the order write is already committed, so failures only log.
   */
  private async endGroupIntents(groupId: Types.ObjectId, now: Date): Promise<void> {
    try {
      const live = await this.intents.find({ groupId, status: 'active' }).lean<Intent[]>().exec();
      if (live.length === 0) return;
      await this.intents
        .updateMany(
          { _id: { $in: live.map((i) => i._id) }, status: 'active' },
          { $set: { status: 'matched', expiresAt: now }, $unset: { location: 1 } },
        )
        .exec();
      for (const intent of live) await this.fanout.onIntentMatched(intent);
    } catch (error: unknown) {
      this.logger.warn(
        { groupId: groupId.toHexString(), err: errorName(error) },
        'ending group intents after order placed failed',
      );
    }
  }

  async markReceived(user: User, groupId: Types.ObjectId): Promise<Group> {
    const now = new Date();
    const group = await this.recordReceived(user, groupId, now);
    if (everyoneReceived(group)) await this.closeCompleted(groupId, now);
    return group;
  }

  /** A suspended or deleted member stops holding up an `ordered` group (ADR 0036). */
  async settleClosedAccount(
    userId: Types.ObjectId,
    groupId: Types.ObjectId,
    now: Date,
  ): Promise<void> {
    const { group } = await this.mutator.mutate(groupId, userId, (g) =>
      decideSettleClosedAccount(g, userId, now),
    );
    if (everyoneReceived(group)) await this.closeCompleted(groupId, now);
  }

  private async recordReceived(user: User, groupId: Types.ObjectId, now: Date): Promise<Group> {
    try {
      const { group } = await this.mutator.mutate(groupId, user._id, (g) =>
        decideMarkReceived(g, user._id, now),
      );
      return group;
    } catch (error: unknown) {
      // A retry after a failed close: the caller already received; finish the close if due.
      if (!(error instanceof AppException) || error.code !== 'ALREADY_RECEIVED') throw error;
      const current = await this.groups.findById(groupId).lean<Group>().exec();
      if (current === null || !everyoneReceived(current)) throw error;
      return current;
    }
  }

  /**
   * The last "received" closes the group `completed`. The received write is already committed, so
   * a failed close only logs: the group sweeper (or a retried "received") completes it later.
   */
  private async closeCompleted(groupId: Types.ObjectId, now: Date): Promise<void> {
    try {
      // Guard on state, not version: a concurrent meeting-point edit must not block the close.
      const closed = await this.closer.close(
        groupId,
        'completed',
        {
          status: 'ordered',
          members: { $not: { $elemMatch: { state: 'active', receivedAt: null } } },
        },
        now,
      );
      if (closed !== null) this.timers.disarm(groupId.toHexString());
    } catch (error: unknown) {
      this.logger.warn(
        { groupId: groupId.toHexString(), err: errorName(error) },
        'completed close failed after the last received; left for the sweeper',
      );
    }
  }
}

function everyoneReceived(group: Group): boolean {
  return group.status === 'ordered' && activeMembers(group).every((m) => m.receivedAt !== null);
}

/** The `remindPayment` rules as an atomic filter: open, caller is host, target remindable now. */
function reminderFilter(
  groupId: Types.ObjectId,
  hostId: Types.ObjectId,
  targetId: Types.ObjectId,
  now: Date,
): QueryFilter<Group> {
  const remindableBefore = new Date(now.getTime() - REMIND_INTERVAL_MS);
  return {
    _id: groupId,
    status: 'open',
    hostId,
    members: {
      $elemMatch: {
        userId: targetId,
        state: 'active',
        role: 'joiner',
        'payment.status': { $in: REMINDABLE },
        $or: [
          { 'payment.lastRemindedAt': null },
          { 'payment.lastRemindedAt': { $lte: remindableBefore } },
        ],
      },
    },
  };
}

function errorName(error: unknown): string {
  return error instanceof Error ? error.name : 'unknown';
}
