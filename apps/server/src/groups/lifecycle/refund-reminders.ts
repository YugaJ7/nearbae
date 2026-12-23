import { randomUUID } from 'node:crypto';

import { Inject, Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model, Types } from 'mongoose';

import { copy, PUSH_TITLE } from '../../notifications/copy.en';
import { PUSH_SENDER, type PushSender } from '../../notifications/push-sender';
import { USER_MODEL, type User } from '../../users/user.schema';
import type { RefundsDue } from './decisions';

const PUSH_TTL_S = 60 * 60;
const HOME_ROUTE = '/';

type UserName = Pick<User, '_id' | 'name'>;

/**
 * Tells the person holding the money whom to refund, and how much, outside the app (SPEC §13;
 * ADR 0034 decisions 2026-12-23). A push, because the host may have left the group or the group
 * (and its chat) may be gone. Best effort: a failure is logged with ids only and never thrown.
 */
@Injectable()
export class RefundReminders {
  private readonly logger = new Logger(RefundReminders.name);

  constructor(
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @Inject(PUSH_SENDER) private readonly push: PushSender,
  ) {}

  /** `canOpenGroup`: the host is still an active member of a live group. */
  async remindHost(
    groupId: Types.ObjectId,
    refunds: RefundsDue,
    canOpenGroup: boolean,
  ): Promise<void> {
    const gid = groupId.toHexString();
    try {
      const names = await this.namesOf(refunds.payers.map((p) => p.userId));
      await this.push.send({
        userId: refunds.hostId,
        category: 'order_updates',
        channelId: 'order_updates',
        type: 'refund_due',
        route: canOpenGroup ? `/groups/${gid}` : HOME_ROUTE,
        eventId: randomUUID(),
        title: PUSH_TITLE,
        body: copy.notif_refund_due_body(
          refunds.payers.map((p) => ({
            name: names.get(p.userId.toHexString()),
            amountInr: p.amountInr,
          })),
        ),
        highPriority: true,
        ttlSeconds: PUSH_TTL_S,
        // No `tag`: a later refund must never replace an earlier one the host has not handled yet.
      });
    } catch (error: unknown) {
      this.logger.warn(
        { groupId: gid, err: error instanceof Error ? error.name : 'unknown' },
        'refund reminder push failed',
      );
    }
  }

  private async namesOf(ids: readonly Types.ObjectId[]): Promise<Map<string, string | undefined>> {
    const found = await this.users
      .find({ _id: { $in: [...ids] } }, { name: 1 })
      .lean<UserName[]>()
      .exec();
    return new Map(found.map((u) => [u._id.toHexString(), u.name]));
  }
}
