import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { ClientSession, Model, QueryFilter, Types } from 'mongoose';

import type { TombstoneReason } from '../users/account-tombstone.schema';
import { AccountTombstones } from '../users/account-tombstones';
import { USER_MODEL, type User } from '../users/user.schema';
import { openQualifying, REPORT_MODEL, type Report, UPHELD_ACTIONS } from './report.schema';
import { AUTO_HIDE_REPORTS } from './safety.constants';

/**
 * Decides whether someone who deletes the account may sign up again (ADR 0037 #1). Only the deletion
 * and an admin's decision change that: a reporter who leaves, or a report that gets too old, does not.
 */
@Injectable()
export class ReturnBarService {
  constructor(
    @InjectModel(REPORT_MODEL) private readonly reports: Model<Report>,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    private readonly tombstones: AccountTombstones,
  ) {}

  /** Why this person, who is deleting the account now, may not come back. `null` when they may. */
  async reasonFor(user: User, session: ClientSession): Promise<TombstoneReason | null> {
    if (user.status === 'suspended') return 'suspended';
    const upheld = await this.reports.exists(upheldReports(user)).session(session).exec();
    if (upheld !== null) return 'upheld';
    const open = await this.reports
      .countDocuments(openQualifying(user._id))
      .session(session)
      .exec();
    return open >= AUTO_HIDE_REPORTS ? 'hidden' : null;
  }

  /**
   * Call in the transaction that stores the decision: a retry could not tell what was decided before,
   * and a deletion or another decision at the same moment must not miss this one.
   */
  async onDecision(before: Report, after: Report, session: ClientSession): Promise<void> {
    const { targetUserId } = after;
    if (isUpheld(after)) {
      await this.tombstones.confirm(targetUserId, session);
      return;
    }
    const target = await this.users
      .findById(targetUserId, { reinstatedAt: 1 })
      .session(session)
      .lean<User>()
      .exec();
    const upheld = await this.reports
      .exists(upheldReports({ _id: targetUserId, reinstatedAt: target?.reinstatedAt }))
      .session(session)
      .exec();
    if (upheld !== null) return;
    if (isUpheld(before)) await this.tombstones.withdraw(targetUserId, session);
    const stillOpen = await this.reports
      .exists({ targetUserId, status: 'open' })
      .session(session)
      .exec();
    if (stillOpen === null) {
      await this.tombstones.forget(targetUserId, session);
      return;
    }
    const open = await this.reports
      .countDocuments(openQualifying(targetUserId))
      .session(session)
      .exec();
    if (open < AUTO_HIDE_REPORTS) await this.tombstones.lift(targetUserId, session);
  }
}

function isUpheld({ status, resolution }: Report): boolean {
  return status === 'actioned' && UPHELD_ACTIONS.some((action) => action === resolution?.action);
}

/** An admin who reinstated the person has closed the matter of the reports upheld before that. */
function upheldReports({
  _id,
  reinstatedAt,
}: {
  readonly _id: Types.ObjectId;
  readonly reinstatedAt?: Date | undefined;
}): QueryFilter<Report> {
  return {
    targetUserId: _id,
    status: 'actioned',
    'resolution.action': { $in: UPHELD_ACTIONS },
    ...(reinstatedAt === undefined ? {} : { 'resolution.resolvedAt': { $gt: reinstatedAt } }),
  };
}
