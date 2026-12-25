import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { ClientSession, Model, Types } from 'mongoose';

import {
  ACCOUNT_TOMBSTONE_MODEL,
  ACCOUNT_TOMBSTONE_TTL_MS,
  type AccountTombstone,
  hashEmail,
  type TombstoneReason,
} from './account-tombstone.schema';

export interface NewTombstone {
  readonly userId: Types.ObjectId;
  readonly firebaseUid: string;
  readonly email: string;
  readonly reason: TombstoneReason;
}

/** Remembers suspended and hidden users who deleted their account, for a year (ADR 0025, ADR 0037). */
@Injectable()
export class AccountTombstones {
  constructor(
    @InjectModel(ACCOUNT_TOMBSTONE_MODEL) private readonly tombstones: Model<AccountTombstone>,
  ) {}

  async isBarred(firebaseUid: string, email: string): Promise<boolean> {
    const found = await this.tombstones
      .exists({
        reason: { $ne: 'lifted' },
        $or: [{ firebaseUid }, { emailHash: hashEmail(email) }],
      })
      .exec();
    return found !== null;
  }

  async add(
    { userId, firebaseUid, email, reason }: NewTombstone,
    now: Date,
    session: ClientSession,
  ): Promise<void> {
    await this.tombstones.create(
      [
        {
          userId,
          firebaseUid,
          emailHash: hashEmail(email),
          reason,
          expiresAt: new Date(now.getTime() + ACCOUNT_TOMBSTONE_TTL_MS),
        },
      ],
      { session },
    );
  }

  /** An admin upheld a report about someone who is already gone: the bar stays for its full year. */
  async confirm(userId: Types.ObjectId, session: ClientSession): Promise<void> {
    await this.replaceReason(userId, ['hidden', 'lifted'], 'upheld', session);
  }

  /** The admin took that decision back: the bar depends on the open reports again. */
  async withdraw(userId: Types.ObjectId, session: ClientSession): Promise<void> {
    await this.replaceReason(userId, ['upheld'], 'hidden', session);
  }

  /** Too few reports still stand, so signing up again is fine. The row waits for the other reports. */
  async lift(userId: Types.ObjectId, session: ClientSession): Promise<void> {
    await this.replaceReason(userId, ['hidden'], 'lifted', session);
  }

  /** Every report is decided and none was upheld: there is no reason left to remember the person. */
  async forget(userId: Types.ObjectId, session: ClientSession): Promise<void> {
    await this.tombstones
      .deleteMany({ userId, reason: { $in: ['hidden', 'lifted'] } }, { session })
      .exec();
  }

  private async replaceReason(
    userId: Types.ObjectId,
    from: readonly TombstoneReason[],
    to: TombstoneReason,
    session: ClientSession,
  ): Promise<void> {
    await this.tombstones
      .updateMany({ userId, reason: { $in: from } }, { $set: { reason: to } }, { session })
      .exec();
  }
}
