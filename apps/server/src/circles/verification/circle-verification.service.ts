import { HttpStatus, Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import type { CircleVerification, InviteTarget } from './circle-verification.port';
import { verifiedInstitutionalDomain } from './email-domain';
import { generateInviteCode, inviteCodesMatch, normalizeInviteCode } from './invite-code';
import {
  CIRCLE_CREATION_MODEL,
  type CircleCreation,
  INVITE_ATTEMPT_MODEL,
  type InviteAttempt,
} from './verification.schemas';

export const MAX_INVITE_FAILURES_PER_HOUR = 10;
export const MAX_CIRCLES_PER_DAY = 3;
const HOUR_MS = 60 * 60 * 1000;
const DAY_MS = 24 * HOUR_MS;

@Injectable()
export class CircleVerificationService implements CircleVerification {
  constructor(
    @InjectModel(INVITE_ATTEMPT_MODEL) private readonly attempts: Model<InviteAttempt>,
    @InjectModel(CIRCLE_CREATION_MODEL) private readonly creations: Model<CircleCreation>,
  ) {}

  generateInviteCode(): string {
    return generateInviteCode();
  }

  normalizeInviteCode(raw: string): string | null {
    return normalizeInviteCode(raw);
  }

  async checkInviteCode(
    userId: string,
    circle: InviteTarget | null,
    providedCode: string,
  ): Promise<void> {
    const window = Math.floor(new Date().getTime() / HOUR_MS);
    const key = { userId, window };
    // Reserve a slot atomically first, so parallel requests cannot exceed the limit (ADR 0025 #11).
    const reserved = await this.attempts
      .findOneAndUpdate(
        key,
        { $inc: { failures: 1 }, $setOnInsert: { expiresAt: new Date((window + 1) * HOUR_MS) } },
        { upsert: true, returnDocument: 'after', lean: true },
      )
      .exec();
    if ((reserved?.failures ?? 0) > MAX_INVITE_FAILURES_PER_HOUR) {
      await this.attempts.updateOne(key, { $inc: { failures: -1 } }).exec();
      throw lockedError(window);
    }

    const normalized = normalizeInviteCode(providedCode);
    if (circle && normalized && inviteCodesMatch(normalized, circle.inviteCode)) {
      // A correct code is not a failure: give the slot back.
      await this.attempts.updateOne(key, { $inc: { failures: -1 } }).exec();
      return;
    }
    throw new AppException('CIRCLE_CODE_INVALID', 'Invite code not valid', HttpStatus.NOT_FOUND);
  }

  assertCanJoin(gender: string | null | undefined, circle: { readonly womenOnly: boolean }): void {
    if (circle.womenOnly && gender !== 'female') {
      throw new AppException(
        'WOMEN_ONLY_NOT_ALLOWED',
        'This circle is for women only',
        HttpStatus.FORBIDDEN,
      );
    }
  }

  /**
   * Counts attempts, not successes: a failed create still uses one of the 3 daily slots. The attempt is recorded
   * before counting, so parallel requests cannot exceed the limit (ADR 0030 #6).
   */
  async assertCanCreateCircle(userId: string): Promise<void> {
    const now = new Date();
    const attempt = await this.creations.create({ userId, createdAt: now });
    const recent = await this.creations
      .countDocuments({ userId, createdAt: { $gt: new Date(now.getTime() - DAY_MS) } })
      .exec();
    if (recent > MAX_CIRCLES_PER_DAY) {
      await this.creations.deleteOne({ _id: attempt._id }).exec();
      throw new AppException(
        'THROTTLED',
        'Circle creation limit reached',
        HttpStatus.TOO_MANY_REQUESTS,
        {
          retryAfterSeconds: DAY_MS / 1000,
        },
      );
    }
  }

  verifiedEmailDomain(
    email: string | null | undefined,
    emailVerified: boolean,
  ): Promise<string | null> {
    return Promise.resolve(verifiedInstitutionalDomain(email, emailVerified));
  }
}

function lockedError(window: number): AppException {
  return new AppException(
    'INVITE_ATTEMPTS_LOCKED',
    'Too many wrong invite codes; try again later',
    HttpStatus.TOO_MANY_REQUESTS,
    { lockedUntil: new Date((window + 1) * HOUR_MS).toISOString() },
  );
}
