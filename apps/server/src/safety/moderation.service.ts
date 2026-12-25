import { Injectable, Logger } from '@nestjs/common';
import { InjectConnection, InjectModel } from '@nestjs/mongoose';
import type { ClientSession, Connection, Model, Types } from 'mongoose';

import { INTENT_MODEL, type Intent } from '../intents/intent.schema';
import { NearbyFanout } from '../realtime/nearby-fanout';
import { USER_MODEL, type User } from '../users/user.schema';
import { REPORT_MODEL, type Report } from './report.schema';
import { AUTO_HIDE_REPORTS } from './safety.constants';

type Visibility = 'hidden' | 'shown' | 'unchanged';

/** Hides people with several open reports from nearby, and shows them again (state-machines §8). */
@Injectable()
export class ModerationService {
  private readonly logger = new Logger(ModerationService.name);

  constructor(
    @InjectConnection() private readonly connection: Connection,
    @InjectModel(REPORT_MODEL) private readonly reports: Model<Report>,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>,
    private readonly fanout: NearbyFanout,
  ) {}

  /**
   * Counts the target's qualifying open reports again and updates `moderation`. Counting instead of
   * adding or subtracting keeps the number right however often this runs.
   */
  async recount(targetId: Types.ObjectId, now: Date = new Date()): Promise<void> {
    const result: { change: Visibility } = { change: 'unchanged' };
    const session = await this.connection.startSession();
    try {
      await session.withTransaction(async () => {
        result.change = await this.recountInSession(targetId, session);
      });
    } finally {
      await session.endSession();
    }
    if (result.change === 'unchanged') return;
    this.logger.log({ change: result.change }, 'Nearby visibility changed by moderation');

    const intent = await this.intents
      .findOne({ userId: targetId, status: 'active', expiresAt: { $gt: now } })
      .lean<Intent>()
      .exec();
    if (intent === null) return;
    if (result.change === 'hidden') await this.fanout.onAuthorHidden(intent);
    else await this.fanout.onIntentCreated(intent);
  }

  private async recountInSession(
    targetId: Types.ObjectId,
    session: ClientSession,
  ): Promise<Visibility> {
    // Writing the user first makes parallel recounts of one person conflict, so the last one wins
    // with a count that includes every committed report.
    const user = await this.users
      .findOneAndUpdate(
        { _id: targetId },
        { $inc: { requestLockSeq: 1 } },
        { session, returnDocument: 'after' },
      )
      .lean<User>()
      .exec();
    if (user === null) return 'unchanged';

    const openReportCount = await this.reports
      .countDocuments({ targetUserId: targetId, status: 'open', qualifies: true })
      .session(session)
      .exec();
    const hiddenFromNearby = openReportCount >= AUTO_HIDE_REPORTS;
    await this.users
      .updateOne(
        { _id: targetId },
        { $set: { moderation: { openReportCount, hiddenFromNearby } } },
        { session },
      )
      .exec();
    if (user.moderation.hiddenFromNearby === hiddenFromNearby) return 'unchanged';
    return hiddenFromNearby ? 'hidden' : 'shown';
  }
}
