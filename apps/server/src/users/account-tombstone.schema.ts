import { createHash } from 'node:crypto';
import { Schema, type Types } from 'mongoose';

export const ACCOUNT_TOMBSTONE_MODEL = 'AccountTombstone';
export const ACCOUNT_TOMBSTONE_TTL_MS = 365 * 24 * 60 * 60_000;

/**
 * Left behind when a **suspended** user deletes the account, so the same person cannot sign up again
 * (docs/data-model.md §2.17, ADR 0025). Holds no plain email.
 */
export interface AccountTombstone {
  readonly _id: Types.ObjectId;
  readonly firebaseUid: string;
  readonly emailHash: string;
  readonly reason: 'suspended';
  readonly createdAt: Date;
  readonly expiresAt: Date;
}

export const AccountTombstoneSchema = new Schema<AccountTombstone>(
  {
    firebaseUid: { type: String, required: true },
    emailHash: { type: String, required: true },
    reason: { type: String, enum: ['suspended'], required: true },
    expiresAt: { type: Date, required: true },
  },
  {
    collection: 'accountTombstones',
    timestamps: { createdAt: true, updatedAt: false },
    versionKey: false,
    strict: 'throw',
  },
);

AccountTombstoneSchema.index({ firebaseUid: 1 });
AccountTombstoneSchema.index({ emailHash: 1 });
AccountTombstoneSchema.index({ expiresAt: 1 }, { expireAfterSeconds: 0 });

/** SHA-256 hex of an email already normalised by `normalizeEmail`. */
export function hashEmail(normalizedEmail: string): string {
  return createHash('sha256').update(normalizedEmail).digest('hex');
}
