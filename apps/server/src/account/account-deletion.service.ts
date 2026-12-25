import { Inject, Injectable, Logger } from '@nestjs/common';
import { InjectConnection, InjectModel } from '@nestjs/mongoose';
import type { ClientSession, Connection, Model, Types } from 'mongoose';

import { DEVICE_MODEL, type Device } from '../devices/device.schema';
import { FIREBASE_ACCOUNTS, type FirebaseAccounts } from '../firebase/firebase-accounts';
import { firstNameOf } from '../nearby/nearby.mapper';
import { type InboxNotification, NOTIFICATION_MODEL } from '../notifications/notification.schema';
import { ORDER_HISTORY_MODEL, type OrderHistory } from '../orders/order-history.schema';
import { RATING_PROMPT_MODEL, type RatingPrompt } from '../ratings/rating-prompt.schema';
import { RealtimeEmitter } from '../realtime/realtime-emitter';
import { AccountTombstones } from '../users/account-tombstones';
import { normalizeEmail } from '../users/user.constants';
import { USER_MODEL, type User } from '../users/user.schema';
import { userNotFound } from '../safety/blocks.service';
import { ModerationService } from '../safety/moderation.service';
import { REPORT_MODEL, type Report } from '../safety/report.schema';
import { ReturnBarService } from '../safety/return-bar.service';
import { AccountDetacher } from './account-detacher';

export const DELETED_USER_NAME = 'Deleted user';

/** What a deleted user document keeps until the purge: nothing that says who it was. */
const ANONYMOUS_PROFILE = {
  emailDomain: 'deleted',
  avatar: { type: 'initial', value: 'neutral' },
  stats: { ratingUp: 0, ratingDown: 0, ordersPooled: 0, feesSavedInr: 0 },
} as const;

/**
 * Deletes an account (state-machines §6, ADR 0036). One transaction removes the personal data and
 * hides the person; leaving the group and deleting the Firebase user follow. If one of those fails,
 * the deletion still counts and `AccountSweeper` finishes it: `firebaseUid` stays on the document
 * until Firebase confirms, so the sign-in is never forgotten.
 */
@Injectable()
export class AccountDeletionService {
  private readonly logger = new Logger(AccountDeletionService.name);

  constructor(
    @InjectConnection() private readonly connection: Connection,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @InjectModel(DEVICE_MODEL) private readonly devices: Model<Device>,
    @InjectModel(NOTIFICATION_MODEL) private readonly inbox: Model<InboxNotification>,
    @InjectModel(RATING_PROMPT_MODEL) private readonly prompts: Model<RatingPrompt>,
    @InjectModel(ORDER_HISTORY_MODEL) private readonly history: Model<OrderHistory>,
    @Inject(FIREBASE_ACCOUNTS) private readonly firebase: FirebaseAccounts,
    @InjectModel(REPORT_MODEL) private readonly reports: Model<Report>,
    private readonly moderation: ModerationService,
    private readonly tombstones: AccountTombstones,
    private readonly returnBar: ReturnBarService,
    private readonly detacher: AccountDetacher,
    private readonly emitter: RealtimeEmitter,
  ) {}

  async delete(userId: Types.ObjectId, now: Date = new Date()): Promise<void> {
    const session = await this.connection.startSession();
    try {
      await session.withTransaction(() => this.eraseInSession(userId, now, session));
    } finally {
      await session.endSession();
    }
    this.logger.log({ userId: userId.toHexString() }, 'Account deleted');
    await this.finish(userId, now);
    // Last, so that the phone that asked is about to get its answer when it is signed out. Every call
    // and new socket has been refused since the transaction.
    this.emitter.revokeSessions(userId.toHexString(), 'deleted');
  }

  async deleteByEmail(rawEmail: string, now: Date = new Date()): Promise<void> {
    const email = normalizeEmail(rawEmail)?.email;
    const user =
      email === undefined ? null : await this.users.findOne({ email }).lean<User>().exec();
    if (user === null) throw userNotFound();
    await this.delete(user._id, now);
  }

  /** The steps outside the transaction. Repeatable; failures are logged and retried by the sweeper. */
  async finish(userId: Types.ObjectId, now: Date = new Date()): Promise<void> {
    await this.attempt('detach', userId, () => this.detacher.detach(userId, now));
    await this.attempt('recount', userId, () => this.recountReported(userId, now));
    await this.attempt('firebase', userId, () => this.deleteFirebaseUser(userId));
  }

  /** The people this account reported: its reports stopped counting in `eraseInSession`. */
  private async recountReported(userId: Types.ObjectId, now: Date): Promise<void> {
    const filed = await this.reports
      .find({ reporterId: userId, status: 'open' }, { targetUserId: 1 })
      .lean<Pick<Report, 'targetUserId'>[]>()
      .exec();
    for (const { targetUserId } of filed) await this.moderation.recount(targetUserId, now);
  }

  private async deleteFirebaseUser(userId: Types.ObjectId): Promise<void> {
    const user = await this.users.findById(userId, { firebaseUid: 1 }).lean<User>().exec();
    if (user?.firebaseUid === undefined) return;
    await this.firebase.deleteUser(user.firebaseUid);
    await this.users.updateOne({ _id: userId }, { $unset: { firebaseUid: 1 } }).exec();
  }

  private async attempt(
    step: string,
    userId: Types.ObjectId,
    work: () => Promise<void>,
  ): Promise<void> {
    try {
      await work();
    } catch (error: unknown) {
      this.logger.warn(
        {
          userId: userId.toHexString(),
          step,
          err: error instanceof Error ? error.name : 'unknown',
        },
        'Account deletion step failed; the sweeper retries it',
      );
    }
  }

  private async eraseInSession(
    userId: Types.ObjectId,
    now: Date,
    session: ClientSession,
  ): Promise<void> {
    const before = await this.users
      .findOneAndUpdate(
        { _id: userId, status: { $ne: 'deleted' } },
        {
          $set: { status: 'deleted', deletedAt: now, ...ANONYMOUS_PROFILE },
          $unset: { name: 1, email: 1, gender: 1, upiId: 1, suspension: 1 },
        },
        { session, returnDocument: 'before' },
      )
      .lean<User>()
      .exec();
    if (before === null) return;

    await this.barFromReturning(before, now, session);
    await this.devices.deleteMany({ userId }, { session }).exec();
    await this.inbox.deleteMany({ userId }, { session }).exec();
    await this.prompts.deleteMany({ userId }, { session }).exec();
    // Otherwise one person could delete, sign up again and count three times towards auto-hide.
    await this.reports
      .updateMany(
        { reporterId: userId, status: 'open', qualifies: true },
        { $set: { qualifies: false } },
        { session },
      )
      .exec();
    await this.forgetInHistories(before, session);
  }

  /** Deleting the account must not wipe a suspension, or reports nobody has looked at yet. */
  private async barFromReturning(user: User, now: Date, session: ClientSession): Promise<void> {
    const { _id: userId, firebaseUid, email } = user;
    if (firebaseUid === undefined || email === undefined) return;
    const reason = await this.returnBar.reasonFor(user, session);
    if (reason === null) return;
    await this.tombstones.add({ userId, firebaseUid, email, reason }, now, session);
  }

  /**
   * Other people's order history shows first names: replace this one. Found by id, because the name
   * may have changed since the order; rows from before `coMemberIds` fall back to the name.
   */
  private async forgetInHistories(user: User, session: ClientSession): Promise<void> {
    const own = await this.history
      .find({ userId: user._id }, { groupRef: 1 })
      .session(session)
      .lean<Pick<OrderHistory, 'groupRef'>[]>()
      .exec();
    const shared = await this.history
      .find(
        { groupRef: { $in: own.map((row) => row.groupRef) }, userId: { $ne: user._id } },
        { coMembers: 1, coMemberIds: 1 },
      )
      .session(session)
      .lean<Pick<OrderHistory, '_id' | 'coMembers' | 'coMemberIds'>[]>()
      .exec();
    for (const row of shared) {
      const index = positionIn(row, user);
      if (index < 0) continue;
      await this.history
        .updateOne(
          { _id: row._id },
          { $set: { [`coMembers.${index}`]: DELETED_USER_NAME } },
          { session },
        )
        .exec();
    }
  }
}

function positionIn(row: Pick<OrderHistory, 'coMembers' | 'coMemberIds'>, user: User): number {
  if (row.coMemberIds !== undefined && row.coMemberIds.length > 0) {
    return row.coMemberIds.findIndex((id) => id.equals(user._id));
  }
  return user.name === undefined ? -1 : row.coMembers.indexOf(firstNameOf(user.name));
}
