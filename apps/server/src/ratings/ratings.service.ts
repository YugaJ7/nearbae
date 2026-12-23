import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { InjectConnection, InjectModel } from '@nestjs/mongoose';
import { type Connection, type Model, Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { USER_MODEL, type User } from '../users/user.schema';
import { RATING_PROMPT_MODEL, type RatingPrompt } from './rating-prompt.schema';
import { RATING_MODEL, type Rating } from './rating.schema';
import type { RatingEntryDto, RatingPromptListDto } from './ratings.dto';
import { toRatingPromptDto } from './ratings.mapper';

function isDuplicateKeyError(err: unknown): boolean {
  return typeof err === 'object' && err !== null && 'code' in err && err.code === 11000;
}

/** Manages post-order rating prompts and rating submissions (ADR 0034 #6). */
@Injectable()
export class RatingsService {
  private readonly logger = new Logger(RatingsService.name);

  constructor(
    @InjectConnection() private readonly connection: Connection,
    @InjectModel(RATING_PROMPT_MODEL) private readonly prompts: Model<RatingPrompt>,
    @InjectModel(RATING_MODEL) private readonly ratings: Model<Rating>,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
  ) {}

  /** Lists the caller's open (unexpired) rating prompts, newest first. */
  async listPrompts(user: User, now: Date = new Date()): Promise<RatingPromptListDto> {
    const docs = await this.prompts
      .find({ userId: user._id, expiresAt: { $gt: now } })
      .sort({ closedAt: -1, _id: -1 })
      .lean<RatingPrompt[]>()
      .exec();
    return { items: docs.map(toRatingPromptDto) };
  }

  /**
   * Submits ratings for any subset of a prompt's targets, increments target user stats, and
   * deletes the prompt in one transaction. A duplicate-key race on `ratings` is a 204 no-op.
   */
  async submit(
    user: User,
    promptId: Types.ObjectId,
    entries: readonly RatingEntryDto[],
    now: Date = new Date(),
  ): Promise<void> {
    const seenTargets = new Set<string>();
    for (const entry of entries) {
      if (seenTargets.has(entry.toUserId)) {
        throw new AppException(
          'VALIDATION_FAILED',
          'Duplicate toUserId in ratings',
          HttpStatus.BAD_REQUEST,
        );
      }
      seenTargets.add(entry.toUserId);

      if (!entry.positive && (entry.tags?.length ?? 0) > 0) {
        throw new AppException(
          'VALIDATION_FAILED',
          'Tags are only allowed on positive ratings',
          HttpStatus.BAD_REQUEST,
        );
      }
    }

    const session = await this.connection.startSession();
    try {
      await session.withTransaction(async () => {
        const prompt = await this.prompts
          .findOne({ _id: promptId, userId: user._id, expiresAt: { $gt: now } })
          .session(session)
          .lean<RatingPrompt>()
          .exec();
        if (prompt === null) {
          throw new AppException('NOT_FOUND', 'Rating prompt not found', HttpStatus.NOT_FOUND);
        }

        const allowedTargets = new Set(prompt.targets.map((t) => t.userId.toHexString()));
        for (const entry of entries) {
          if (!allowedTargets.has(entry.toUserId)) {
            throw new AppException(
              'RATING_NOT_ALLOWED',
              'Target user is not part of this order',
              HttpStatus.FORBIDDEN,
            );
          }
        }

        await this.ratings.insertMany(
          entries.map((entry) => ({
            orderRef: prompt.orderRef,
            fromUserId: user._id,
            toUserId: new Types.ObjectId(entry.toUserId),
            positive: entry.positive,
            tags: entry.positive ? (entry.tags ?? []) : [],
          })),
          { session },
        );

        // Sequential: parallel operations on one transaction session are unsupported.
        for (const entry of entries) {
          await this.users
            .updateOne(
              { _id: new Types.ObjectId(entry.toUserId) },
              { $inc: entry.positive ? { 'stats.ratingUp': 1 } : { 'stats.ratingDown': 1 } },
              { session },
            )
            .exec();
        }

        await this.prompts.deleteOne({ _id: prompt._id }, { session }).exec();
      });

      this.logger.debug(
        `Submitted ${entries.length} rating(s) for prompt ${promptId.toHexString()} by user ${user._id.toHexString()}`,
      );
    } catch (err: unknown) {
      if (isDuplicateKeyError(err)) {
        // Already rated (race): the aborted transaction kept the prompt, so remove it now.
        await this.prompts.deleteOne({ _id: promptId, userId: user._id }).exec();
        this.logger.debug(
          `Duplicate rating ignored for prompt ${promptId.toHexString()} by user ${user._id.toHexString()}`,
        );
        return;
      }
      throw err;
    } finally {
      await session.endSession();
    }
  }

  /** Dismisses one of the caller's rating prompts; missing prompts are a 204 no-op. */
  async skip(user: User, promptId: Types.ObjectId): Promise<void> {
    await this.prompts.deleteOne({ _id: promptId, userId: user._id }).exec();
  }
}
