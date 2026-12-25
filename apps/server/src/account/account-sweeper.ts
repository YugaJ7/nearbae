import { Injectable, Logger, type OnModuleDestroy, type OnModuleInit } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model, QueryFilter, Types } from 'mongoose';

import { ReportsService } from '../safety/reports.service';
import { USER_MODEL, type User } from '../users/user.schema';
import { AccountDeletionService } from './account-deletion.service';
import { AccountDetacher } from './account-detacher';
import { AccountPurger } from './account-purger';

const MINUTE_MS = 60_000;
/** The free server sleeps when idle, so the first run comes soon after a start. */
const FIRST_SWEEP_DELAY_MS = MINUTE_MS;
const SWEEP_INTERVAL_MS = 10 * MINUTE_MS;
/**
 * The privacy policy promises full deletion **within** 7 days. Purging after 6 leaves a day for a
 * sleeping server.
 */
export const PURGE_AFTER_MS = 6 * 24 * 60 * MINUTE_MS;
const BATCH = 50;

/**
 * Finishes account deletions, purges old ones and drops old report evidence. It works from database
 * state, so a restart loses nothing and a repeated run changes nothing (ADR 0034 #13, ADR 0036).
 */
@Injectable()
export class AccountSweeper implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(AccountSweeper.name);
  private readonly timers: NodeJS.Timeout[] = [];
  private sweeping = false;

  constructor(
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    private readonly deletion: AccountDeletionService,
    private readonly detacher: AccountDetacher,
    private readonly purger: AccountPurger,
    private readonly reports: ReportsService,
  ) {}

  onModuleInit(): void {
    if (process.env.NODE_ENV === 'test') return;
    const run = (): void => void this.sweep();
    this.timers.push(setTimeout(run, FIRST_SWEEP_DELAY_MS), setInterval(run, SWEEP_INTERVAL_MS));
    for (const timer of this.timers) timer.unref();
  }

  onModuleDestroy(): void {
    for (const timer of this.timers) clearTimeout(timer);
  }

  /** Never throws; one failing account or step does not stop the others. */
  async sweep(now: Date = new Date()): Promise<void> {
    if (this.sweeping) return;
    this.sweeping = true;
    try {
      await this.step('finish_deletions', () => this.finishDeletions(now));
      await this.step('detach_suspended', () => this.detachSuspended(now));
      await this.step('purge', () => this.purgeOld(now));
      await this.step('evidence', () => this.reports.dropOldEvidence(now));
      await this.step('old_reports', () => this.reports.dropOldOpenReports(now));
    } finally {
      this.sweeping = false;
    }
  }

  private async finishDeletions(now: Date): Promise<void> {
    const unfinished: QueryFilter<User> = {
      status: 'deleted',
      $or: [{ firebaseUid: { $type: 'string' } }, { activeGroupId: { $ne: null } }],
    };
    await this.forEach(unfinished, (id) => this.deletion.finish(id, now));
  }

  private async detachSuspended(now: Date): Promise<void> {
    await this.forEach({ status: 'suspended', activeGroupId: { $ne: null } }, (id) =>
      this.step('detach_suspended', () => this.detacher.detach(id, now)),
    );
  }

  private async purgeOld(now: Date): Promise<void> {
    const due: QueryFilter<User> = {
      status: 'deleted',
      deletedAt: { $lte: new Date(now.getTime() - PURGE_AFTER_MS) },
      firebaseUid: { $exists: false },
    };
    await this.forEach(due, (id) => this.step('purge', () => this.purger.purge(id)));
  }

  /**
   * Every matching user, a batch at a time. It moves on by id, so people who keep matching (a
   * settled member of a group that is still open) cannot crowd out the others.
   */
  private async forEach(
    filter: QueryFilter<User>,
    work: (id: Types.ObjectId) => Promise<void>,
  ): Promise<void> {
    let last: Types.ObjectId | undefined;
    for (;;) {
      const rows = await this.users
        .find(last === undefined ? filter : { $and: [filter, { _id: { $gt: last } }] }, { _id: 1 })
        .sort({ _id: 1 })
        .limit(BATCH)
        .lean<Pick<User, '_id'>[]>()
        .exec();
      for (const row of rows) await work(row._id);
      last = rows.at(-1)?._id;
      if (rows.length < BATCH) return;
    }
  }

  private async step(name: string, work: () => Promise<unknown>): Promise<void> {
    try {
      await work();
    } catch (error: unknown) {
      this.logger.warn(
        { step: name, err: error instanceof Error ? error.name : 'unknown' },
        'account sweep step failed',
      );
    }
  }
}
