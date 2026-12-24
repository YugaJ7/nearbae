import { randomUUID } from 'node:crypto';

import {
  Inject,
  Injectable,
  Logger,
  Optional,
  type OnModuleDestroy,
  type OnModuleInit,
} from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model, QueryFilter } from 'mongoose';

import { copy, PUSH_TITLE } from '../../notifications/copy.en';
import type { NotificationType } from '../../notifications/notification.schema';
import { PUSH_SENDER, type PushSender } from '../../notifications/push-sender';
import { activeMembers } from '../access/group-access';
import { GroupCloser } from '../close/group-closer';
import { GROUP_MODEL, type Group, type GroupCloseReason } from '../group.schema';

/** Sweeper cadence for host-dropout and delivery reminders (ADR 0034 #13). */
export const GROUP_SWEEP_INTERVAL_MS = 30_000;
export const HOST_NUDGE_DELAY_MS = 5 * 60_000;
export const HOST_CLOSE_DELAY_MS = 10 * 60_000;
export const DELIVERY_REMINDER_INTERVAL_MS = 30 * 60_000;
export const MAX_DELIVERY_REMINDERS = 3;

const TIMER_SLACK_MS = 50;
const PUSH_TTL_S = 15 * 60;

/** An `ordered` group whose active members have all marked received (the completed-close guard). */
const EVERYONE_RECEIVED: QueryFilter<Group> = {
  status: 'ordered',
  members: { $not: { $elemMatch: { state: 'active', receivedAt: null } } },
};

export const GROUP_TIMER_CLOCK = Symbol('GROUP_TIMER_CLOCK');
export const GROUP_SWEEPER_ENABLED_IN_TEST = Symbol('GROUP_SWEEPER_ENABLED_IN_TEST');

/** How many delivery reminders are due `now` for an order placed at `orderPlacedAt` (0..3). */
export function remindersDueBy(orderPlacedAt: Date, now: Date): number {
  const elapsedMs = now.getTime() - orderPlacedAt.getTime();
  return Math.max(
    0,
    Math.min(MAX_DELIVERY_REMINDERS, Math.floor(elapsedMs / DELIVERY_REMINDER_INTERVAL_MS)),
  );
}

/**
 * In-process timers + 30 s state-derived sweeper for host-dropout (+5 min nudge, +10 min close)
 * and delivery reminders (+30/+60/+90 min, max 3) (ADR 0034 #10, #13). The sweeper also recovers
 * `ordered` groups whose completed close failed after everyone marked received.
 *
 * Every transition is guarded in MongoDB so overlapping timer fires and sweeps are idempotent.
 */
@Injectable()
export class GroupTimers implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(GroupTimers.name);
  private readonly timers = new Map<string, NodeJS.Timeout[]>();
  private sweeper: NodeJS.Timeout | null = null;
  private sweeping = false;
  private readonly nowFn: () => Date;
  private readonly enableSweeperInTest: boolean;

  constructor(
    @InjectModel(GROUP_MODEL) private readonly groups: Model<Group>,
    private readonly closer: GroupCloser,
    @Inject(PUSH_SENDER) private readonly push: PushSender,
    @Optional() @Inject(GROUP_TIMER_CLOCK) nowFn?: () => Date,
    @Optional() @Inject(GROUP_SWEEPER_ENABLED_IN_TEST) enableSweeperInTest?: boolean,
  ) {
    this.nowFn = nowFn ?? (() => new Date());
    this.enableSweeperInTest = enableSweeperInTest ?? false;
  }

  onModuleInit(): void {
    if (process.env.NODE_ENV === 'test' && !this.enableSweeperInTest) {
      return;
    }
    this.sweeper = setInterval(() => {
      void this.sweep();
    }, GROUP_SWEEP_INTERVAL_MS);
    this.sweeper.unref();
  }

  onModuleDestroy(): void {
    if (this.sweeper !== null) clearInterval(this.sweeper);
    this.sweeper = null;
    for (const groupTimers of this.timers.values()) {
      for (const timer of groupTimers) clearTimeout(timer);
    }
    this.timers.clear();
  }

  /** Arms +5 min nudge and +10 min close timers for a `host_needed` group. */
  armHostDropout(groupId: string, hostNeededSince: Date): void {
    this.disarm(groupId);
    const nowMs = this.nowFn().getTime();
    const nudgeDelay =
      Math.max(0, hostNeededSince.getTime() + HOST_NUDGE_DELAY_MS - nowMs) + TIMER_SLACK_MS;
    const closeDelay =
      Math.max(0, hostNeededSince.getTime() + HOST_CLOSE_DELAY_MS - nowMs) + TIMER_SLACK_MS;

    const nudgeTimer = setTimeout(() => {
      void this.sweep();
    }, nudgeDelay);
    nudgeTimer.unref();

    const closeTimer = setTimeout(() => {
      this.timers.delete(groupId);
      void this.sweep();
    }, closeDelay);
    closeTimer.unref();

    this.timers.set(groupId, [nudgeTimer, closeTimer]);
  }

  /** Arms +30, +60, +90 min delivery reminder timers for an `ordered` group. */
  armDeliveryReminders(groupId: string, orderPlacedAt: Date): void {
    this.disarm(groupId);
    const nowMs = this.nowFn().getTime();
    const armed: NodeJS.Timeout[] = [];
    for (let n = 1; n <= MAX_DELIVERY_REMINDERS; n += 1) {
      const delay =
        Math.max(0, orderPlacedAt.getTime() + n * DELIVERY_REMINDER_INTERVAL_MS - nowMs) +
        TIMER_SLACK_MS;
      const timer = setTimeout(() => {
        if (n === MAX_DELIVERY_REMINDERS) this.timers.delete(groupId);
        void this.sweep();
      }, delay);
      timer.unref();
      armed.push(timer);
    }
    this.timers.set(groupId, armed);
  }

  /** Cancels any pending in-process timers for `groupId` (on host claimed or group closed). */
  disarm(groupId: string): void {
    const existing = this.timers.get(groupId);
    if (existing === undefined) return;
    for (const timer of existing) clearTimeout(timer);
    this.timers.delete(groupId);
  }

  /**
   * Recomputes due host-dropout actions, completed-close recovery and delivery reminders from DB
   * state; never throws. Each step is isolated, so one failing query does not skip the others.
   */
  async sweep(now: Date = this.nowFn()): Promise<void> {
    if (this.sweeping) return;
    this.sweeping = true;
    try {
      await this.step('host_close', () => this.sweepHostClose(now));
      await this.step('host_nudge', () => this.sweepHostNudge(now));
      await this.step('completed_close', () => this.sweepCompletedOrders(now));
      await this.step('delivery_reminder', () => this.sweepDeliveryReminders(now));
    } finally {
      this.sweeping = false;
    }
  }

  private async step(name: string, work: () => Promise<void>): Promise<void> {
    try {
      await work();
    } catch (error: unknown) {
      this.logger.warn(
        { step: name, err: error instanceof Error ? error.name : 'unknown' },
        'group timers sweep failed',
      );
    }
  }

  private async sweepHostClose(now: Date): Promise<void> {
    const closeCutoff = new Date(now.getTime() - HOST_CLOSE_DELAY_MS);
    const dueToClose = await this.groups
      .find({ status: 'host_needed', hostNeededSince: { $ne: null, $lte: closeCutoff } })
      .lean<Group[]>()
      .exec();
    for (const group of dueToClose) {
      if (group.hostNeededSince === null) continue;
      await this.closeDue(
        group._id,
        'host_left',
        { status: 'host_needed', hostNeededSince: group.hostNeededSince },
        now,
      );
    }
  }

  /** Closes one due group; a failure is logged and never stops the sweep from reaching the rest. */
  private async closeDue(
    id: Group['_id'],
    reason: GroupCloseReason,
    guard: QueryFilter<Group>,
    now: Date,
  ): Promise<boolean> {
    const groupId = id.toHexString();
    try {
      const closed = await this.closer.close(id, reason, guard, now);
      if (closed === null) return false;
      this.disarm(groupId);
      return true;
    } catch (error: unknown) {
      this.logger.warn(
        { groupId, reason, err: error instanceof Error ? error.name : 'unknown' },
        'group sweep close failed',
      );
      return false;
    }
  }

  private async sweepHostNudge(now: Date): Promise<void> {
    const nudgeCutoff = new Date(now.getTime() - HOST_NUDGE_DELAY_MS);
    const closeCutoff = new Date(now.getTime() - HOST_CLOSE_DELAY_MS);
    const dueToNudge = await this.groups
      .find({
        status: 'host_needed',
        hostNudgeSentAt: null,
        hostNeededSince: { $ne: null, $lte: nudgeCutoff, $gt: closeCutoff },
      })
      .lean<Group[]>()
      .exec();

    for (const group of dueToNudge) {
      if (group.hostNeededSince === null) continue;
      const claimed = await this.groups
        .findOneAndUpdate(
          {
            _id: group._id,
            status: 'host_needed',
            hostNeededSince: group.hostNeededSince,
            hostNudgeSentAt: null,
          },
          { $set: { hostNudgeSentAt: now } },
          { returnDocument: 'after' },
        )
        .lean<Group>()
        .exec();
      if (claimed === null) continue;

      const groupId = claimed._id.toHexString();
      await this.sendPushToMembers(
        activeMembers(claimed).map((m) => m.userId),
        {
          type: 'host_nudge',
          route: `/groups/${groupId}`,
          body: copy.notif_host_nudge_body(),
          tag: `group:${groupId}:host_nudge`,
        },
      );
    }
  }

  /**
   * Recovery (ADR 0034 implementation notes 2026-12-23): everyone marked received but the
   * completed close failed (crash, network). Same guard as the last `received`, so it is
   * idempotent against a concurrent close.
   */
  private async sweepCompletedOrders(now: Date): Promise<void> {
    const completed = await this.groups.find(EVERYONE_RECEIVED).lean<Group[]>().exec();
    for (const group of completed) {
      if (!(await this.closeDue(group._id, 'completed', EVERYONE_RECEIVED, now))) continue;
      this.logger.log({ groupId: group._id.toHexString() }, 'Recovered a completed group close');
    }
  }

  /**
   * At most one push per group per sweep. After the server slept past several reminder times, the
   * claim jumps `remindersSent` to every reminder due by now, so members never get back-to-back
   * pushes on wake-up.
   */
  private async sweepDeliveryReminders(now: Date): Promise<void> {
    const firstCutoff = new Date(now.getTime() - DELIVERY_REMINDER_INTERVAL_MS);
    const candidates = await this.groups
      .find({
        status: 'ordered',
        remindersSent: { $lt: MAX_DELIVERY_REMINDERS },
        orderPlacedAt: { $ne: null, $lte: firstCutoff },
      })
      .lean<Group[]>()
      .exec();

    for (const group of candidates) {
      if (group.orderPlacedAt === null) continue;
      const dueCount = remindersDueBy(group.orderPlacedAt, now);
      if (group.remindersSent >= dueCount) continue;

      const claimed = await this.groups
        .findOneAndUpdate(
          { _id: group._id, status: 'ordered', remindersSent: group.remindersSent },
          { $set: { remindersSent: dueCount } },
          { returnDocument: 'after' },
        )
        .lean<Group>()
        .exec();
      if (claimed === null) continue;

      const groupId = claimed._id.toHexString();
      const unreceived = activeMembers(claimed)
        .filter((m) => m.receivedAt === null)
        .map((m) => m.userId);
      await this.sendPushToMembers(unreceived, {
        type: 'delivery_reminder',
        route: `/groups/${groupId}`,
        body: copy.notif_delivery_reminder_body(),
        tag: `group:${groupId}:delivery_reminder`,
      });
    }
  }

  private async sendPushToMembers(
    userIds: readonly Group['members'][number]['userId'][],
    message: { type: NotificationType; route: string; body: string; tag: string },
  ): Promise<void> {
    await Promise.allSettled(
      userIds.map((userId) =>
        this.push.send({
          userId,
          category: 'order_updates',
          channelId: 'order_updates',
          type: message.type,
          route: message.route,
          eventId: randomUUID(),
          title: PUSH_TITLE,
          body: message.body,
          ttlSeconds: PUSH_TTL_S,
          tag: message.tag,
        }),
      ),
    );
  }
}
