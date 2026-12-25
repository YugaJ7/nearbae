import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { ClientSession, Model } from 'mongoose';

import {
  ACCOUNT_TOMBSTONE_MODEL,
  ACCOUNT_TOMBSTONE_TTL_MS,
  type AccountTombstone,
  hashEmail,
} from './account-tombstone.schema';

/** Remembers suspended users who deleted their account, for a year (ADR 0025). */
@Injectable()
export class AccountTombstones {
  constructor(
    @InjectModel(ACCOUNT_TOMBSTONE_MODEL) private readonly tombstones: Model<AccountTombstone>,
  ) {}

  async isBarred(firebaseUid: string, email: string): Promise<boolean> {
    const found = await this.tombstones
      .exists({ $or: [{ firebaseUid }, { emailHash: hashEmail(email) }] })
      .exec();
    return found !== null;
  }

  async add(firebaseUid: string, email: string, now: Date, session: ClientSession): Promise<void> {
    await this.tombstones.create(
      [
        {
          firebaseUid,
          emailHash: hashEmail(email),
          reason: 'suspended',
          expiresAt: new Date(now.getTime() + ACCOUNT_TOMBSTONE_TTL_MS),
        },
      ],
      { session },
    );
  }
}
