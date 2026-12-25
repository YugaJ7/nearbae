import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { type Model, type Types, mongo } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { type NearbyAuthor, toPublicUserDto } from '../nearby/nearby.mapper';
import { BLOCK_MODEL, type Block } from '../nearby/visibility/block.schema';
import { NearbyFanout } from '../realtime/nearby-fanout';
import { RequestsService } from '../requests/requests.service';
import { USER_MODEL, type User } from '../users/user.schema';
import { REPORT_MODEL, type Report } from './report.schema';
import { SAFETY_RETENTION_MS } from './safety.constants';
import type { BlockListDto } from './safety.dto';

const MAX_LISTED_BLOCKS = 500;
const DUPLICATE_KEY = 11000;

/** Block, unblock and list (state-machines §8, data-model §2.10, ADR 0036). */
@Injectable()
export class BlocksService {
  private readonly logger = new Logger(BlocksService.name);

  constructor(
    @InjectModel(BLOCK_MODEL) private readonly blocks: Model<Block>,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @InjectModel(REPORT_MODEL) private readonly reports: Model<Report>,
    private readonly requests: RequestsService,
    private readonly fanout: NearbyFanout,
  ) {}

  /** People the user blocked, newest first. Deleted accounts are left out: there is nobody to unblock. */
  async list(userId: Types.ObjectId): Promise<BlockListDto> {
    const rows = await this.blocks
      .find({ userId })
      .sort({ createdAt: -1 })
      .limit(MAX_LISTED_BLOCKS)
      .lean<Block[]>()
      .exec();
    const people = await this.users
      .find(
        { _id: { $in: rows.map((row) => row.blockedUserId) }, status: { $ne: 'deleted' } },
        { name: 1, avatar: 1, stats: 1 },
      )
      .lean<NearbyAuthor[]>()
      .exec();
    const byId = new Map(people.map((person) => [person._id.toString(), person]));
    return {
      items: rows.flatMap((row) => {
        const person = byId.get(row.blockedUserId.toString());
        return person === undefined
          ? []
          : [{ user: toPublicUserDto(person), createdAt: row.createdAt.toISOString() }];
      }),
    };
  }

  /** Idempotent. Pending requests between the two end, and neither sees the other in nearby. */
  async block(userId: Types.ObjectId, targetId: Types.ObjectId, now = new Date()): Promise<void> {
    if (userId.equals(targetId)) {
      throw new AppException(
        'CANNOT_BLOCK_SELF',
        'You cannot block yourself',
        HttpStatus.BAD_REQUEST,
      );
    }
    const target = await this.users.exists({ _id: targetId, status: { $ne: 'deleted' } }).exec();
    if (target === null) throw userNotFound();

    await this.insert(userId, targetId, now);
    await this.syncExpiry(userId, targetId, now);
    await this.requests.cancelBetween(userId, targetId, now);
    this.resyncBoth(userId, targetId);
    this.logger.log('User blocked');
  }

  /** Idempotent: unblocking someone who is not blocked does nothing. */
  async unblock(userId: Types.ObjectId, targetId: Types.ObjectId): Promise<void> {
    const removed = await this.blocks.deleteOne({ userId, blockedUserId: targetId }).exec();
    if (removed.deletedCount > 0) this.resyncBoth(userId, targetId);
  }

  /**
   * Blocks between the pair expire a year after they were made, but never while an open report links
   * the two (data-model §2.10). Call after a block, a new report and a resolved report.
   */
  async syncExpiry(a: Types.ObjectId, b: Types.ObjectId, now: Date = new Date()): Promise<void> {
    const pair = {
      $or: [
        { userId: a, blockedUserId: b },
        { userId: b, blockedUserId: a },
      ],
    };
    const openReport = await this.reports
      .exists({
        status: 'open',
        $or: [
          { reporterId: a, targetUserId: b },
          { reporterId: b, targetUserId: a },
        ],
      })
      .exec();
    if (openReport !== null) {
      await this.blocks.updateMany(pair, { $unset: { expiresAt: 1 } }).exec();
      return;
    }
    const rows = await this.blocks.find(pair).lean<Block[]>().exec();
    for (const row of rows) {
      const yearAfter = row.createdAt.getTime() + SAFETY_RETENTION_MS;
      const expiresAt = new Date(Math.max(now.getTime(), yearAfter));
      await this.blocks.updateOne({ _id: row._id }, { $set: { expiresAt } }).exec();
    }
  }

  private async insert(
    userId: Types.ObjectId,
    blockedUserId: Types.ObjectId,
    now: Date,
  ): Promise<void> {
    try {
      await this.blocks
        .updateOne(
          { userId, blockedUserId },
          { $setOnInsert: { expiresAt: new Date(now.getTime() + SAFETY_RETENTION_MS) } },
          { upsert: true },
        )
        .exec();
    } catch (error: unknown) {
      // A parallel block of the same person won the race: already blocked.
      if (error instanceof mongo.MongoServerError && error.code === DUPLICATE_KEY) return;
      throw error;
    }
  }

  private resyncBoth(a: Types.ObjectId, b: Types.ObjectId): void {
    this.fanout.resync(a.toHexString());
    this.fanout.resync(b.toHexString());
  }
}

export function userNotFound(): AppException {
  return new AppException('NOT_FOUND', 'User not found', HttpStatus.NOT_FOUND);
}
