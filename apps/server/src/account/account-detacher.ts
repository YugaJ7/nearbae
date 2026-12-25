import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model, Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { GroupActionsService } from '../groups/actions/group-actions.service';
import { GroupLifecycleService } from '../groups/lifecycle/group-lifecycle.service';
import { IntentsRepository } from '../intents/intents.repository';
import { IntentsService } from '../intents/intents.service';
import { RequestsService } from '../requests/requests.service';
import { USER_MODEL, type User } from '../users/user.schema';

/**
 * Takes a suspended or deleted person out of everything live (state-machines §6): pending requests
 * end, the intent stops, an open group is left. In an `ordered` group they stay and count as
 * received, so the others are not stuck in a group that can never close (ADR 0036). Every step is
 * safe to repeat.
 */
@Injectable()
export class AccountDetacher {
  constructor(
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    private readonly requests: RequestsService,
    private readonly intentRows: IntentsRepository,
    private readonly intents: IntentsService,
    private readonly lifecycle: GroupLifecycleService,
    private readonly groupActions: GroupActionsService,
  ) {}

  async detach(userId: Types.ObjectId, now: Date = new Date()): Promise<void> {
    const user = await this.users.findById(userId).lean<User>().exec();
    if (user === null) return;
    await this.requests.cancelAllFor(userId, now);
    await this.stopIntent(user, now);
    if (user.activeGroupId != null) await this.leaveOrSettle(user, user.activeGroupId, now);
  }

  private async stopIntent(user: User, now: Date): Promise<void> {
    const intent = await this.intentRows.findActiveByUserId(user._id, now);
    if (intent === null) return;
    await ignoring(['INTENT_NOT_ACTIVE'], () => this.intents.stop(user, intent._id.toHexString()));
  }

  private async leaveOrSettle(user: User, groupId: Types.ObjectId, now: Date): Promise<void> {
    const left = await ignoring(['LEAVE_NOT_ALLOWED', 'NOT_FOUND'], () =>
      this.lifecycle.leaveGroup(user, groupId, now),
    );
    if (left) return;
    await ignoring(['NOT_FOUND'], () =>
      this.groupActions.settleClosedAccount(user._id, groupId, now),
    );
  }
}

/** Runs `work`; `false` when it stopped with one of `codes`, which here mean "already done". */
async function ignoring(codes: readonly string[], work: () => Promise<unknown>): Promise<boolean> {
  try {
    await work();
    return true;
  } catch (error: unknown) {
    if (error instanceof AppException && codes.includes(error.code)) return false;
    throw error;
  }
}
