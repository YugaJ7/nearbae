import { Injectable, Logger } from '@nestjs/common';
import { InjectConnection, InjectModel } from '@nestjs/mongoose';
import type { ClientSession, Connection, Model, Types } from 'mongoose';

import { CIRCLE_MODEL, type Circle } from '../circles/circle.schema';
import { type Membership, MEMBERSHIP_MODEL } from '../circles/membership.schema';
import { DEVICE_MODEL, type Device } from '../devices/device.schema';
import { GROUP_MODEL, type Group } from '../groups/group.schema';
import { MESSAGE_MODEL, type Message } from '../messages/message.schema';
import { BLOCK_MODEL, type Block } from '../nearby/visibility/block.schema';
import { type InboxNotification, NOTIFICATION_MODEL } from '../notifications/notification.schema';
import { ORDER_HISTORY_MODEL, type OrderHistory } from '../orders/order-history.schema';
import { RATING_PROMPT_MODEL, type RatingPrompt } from '../ratings/rating-prompt.schema';
import { RATING_MODEL, type Rating } from '../ratings/rating.schema';
import { REQUEST_MODEL, type Request } from '../requests/request.schema';
import { ModerationService } from '../safety/moderation.service';
import { REPORT_MODEL, type Report } from '../safety/report.schema';
import { USER_MODEL, type User } from '../users/user.schema';

/**
 * Removes the last rows of a deleted account (state-machines §6 `account.purge`). Open reports about
 * the person stay until an admin resolves them (privacy policy: active safety reports).
 */
@Injectable()
export class AccountPurger {
  private readonly logger = new Logger(AccountPurger.name);

  constructor(
    @InjectConnection() private readonly connection: Connection,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @InjectModel(MEMBERSHIP_MODEL) private readonly memberships: Model<Membership>,
    @InjectModel(CIRCLE_MODEL) private readonly circles: Model<Circle>,
    @InjectModel(BLOCK_MODEL) private readonly blocks: Model<Block>,
    @InjectModel(RATING_MODEL) private readonly ratings: Model<Rating>,
    @InjectModel(ORDER_HISTORY_MODEL) private readonly history: Model<OrderHistory>,
    @InjectModel(NOTIFICATION_MODEL) private readonly inbox: Model<InboxNotification>,
    @InjectModel(REQUEST_MODEL) private readonly requests: Model<Request>,
    @InjectModel(GROUP_MODEL) private readonly groups: Model<Group>,
    @InjectModel(MESSAGE_MODEL) private readonly messages: Model<Message>,
    @InjectModel(REPORT_MODEL) private readonly reports: Model<Report>,
    @InjectModel(DEVICE_MODEL) private readonly devices: Model<Device>,
    @InjectModel(RATING_PROMPT_MODEL) private readonly prompts: Model<RatingPrompt>,
    private readonly moderation: ModerationService,
  ) {}

  async purge(userId: Types.ObjectId): Promise<void> {
    const result: { reported: Types.ObjectId[] } = { reported: [] };
    const session = await this.connection.startSession();
    try {
      await session.withTransaction(async () => {
        result.reported = await this.purgeInSession(userId, session);
      });
    } finally {
      await session.endSession();
    }
    this.logger.log({ userId: userId.toHexString() }, 'Account purged');
    for (const target of result.reported) await this.moderation.recount(target);
  }

  /** Returns the people this account had open reports about; those reports are gone now. */
  private async purgeInSession(
    userId: Types.ObjectId,
    session: ClientSession,
  ): Promise<Types.ObjectId[]> {
    const removed = await this.users
      .deleteOne({ _id: userId, status: 'deleted' }, { session })
      .exec();
    if (removed.deletedCount === 0) return [];

    await this.leaveCircles(userId, session);
    await this.blocks
      .deleteMany({ $or: [{ userId }, { blockedUserId: userId }] }, { session })
      .exec();
    await this.ratings
      .deleteMany({ $or: [{ fromUserId: userId }, { toUserId: userId }] }, { session })
      .exec();
    await this.history.deleteMany({ userId }, { session }).exec();
    // The deletion removed these three already; a call still running at that moment may add one.
    await this.inbox.deleteMany({ userId }, { session }).exec();
    await this.devices.deleteMany({ userId }, { session }).exec();
    await this.prompts.deleteMany({ userId }, { session }).exec();
    await this.requests
      .deleteMany({ $or: [{ fromUserId: userId }, { toUserId: userId }] }, { session })
      .exec();
    await this.deleteMessages(userId, session);

    const filedOpen = await this.reports
      .find({ reporterId: userId, status: 'open' }, { targetUserId: 1 })
      .session(session)
      .lean<Pick<Report, 'targetUserId'>[]>()
      .exec();
    await this.reports
      .deleteMany(
        { $or: [{ reporterId: userId }, { targetUserId: userId, status: { $ne: 'open' } }] },
        { session },
      )
      .exec();
    return filedOpen.map((report) => report.targetUserId);
  }

  private async leaveCircles(userId: Types.ObjectId, session: ClientSession): Promise<void> {
    const joined = await this.memberships
      .find({ userId }, { circleId: 1 })
      .session(session)
      .lean<Pick<Membership, 'circleId'>[]>()
      .exec();
    if (joined.length === 0) return;
    await this.memberships.deleteMany({ userId }, { session }).exec();
    await this.circles
      .updateMany(
        { _id: { $in: joined.map((row) => row.circleId) } },
        { $inc: { memberCount: -1 }, $pull: { adminIds: userId } },
        { session },
      )
      .exec();
  }

  /** Chat in a group that is still open for the others; closed groups have no chat left. */
  private async deleteMessages(userId: Types.ObjectId, session: ClientSession): Promise<void> {
    const live = await this.groups
      .find({ 'members.userId': userId }, { _id: 1 })
      .session(session)
      .lean<Pick<Group, '_id'>[]>()
      .exec();
    if (live.length === 0) return;
    await this.messages
      .deleteMany(
        { groupId: { $in: live.map((group) => group._id) }, senderId: userId },
        { session },
      )
      .exec();
  }
}
