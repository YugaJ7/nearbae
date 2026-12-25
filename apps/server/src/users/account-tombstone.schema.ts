import { createHash } from 'node:crypto';
import { Schema, type Types } from 'mongoose';

export const ACCOUNT_TOMBSTONE_MODEL = 'AccountTombstone';
/**
 * `suspended`: the account was suspended when it was deleted. `upheld`: an admin upheld a report about
 * the person. `hidden`: enough reports to hide the person, not decided yet. `lifted`: may come back, but
 * other reports are still open, and upholding one of those bars the person after all (ADR 0037 #1).
 */
export const TOMBSTONE_REASONS = ['suspended', 'upheld', 'hidden', 'lifted'] as const;
export type TombstoneReason = (typeof TOMBSTONE_REASONS)[number];
export const ACCOUNT_TOMBSTONE_TTL_MS = 365 * 24 * 60 * 60_000;

/**
 * Left behind when a **suspended or hidden** user deletes the account, so the same person cannot
 * sign up again (docs/data-model.md §2.17, ADR 0025, ADR 0037). Holds no plain email.
 */
export interface AccountTombstone {
  readonly _id: Types.ObjectId;
  /** The deleted user. Links the reports about that person; missing on rows from before ADR 0037. */
  readonly userId?: Types.ObjectId;
  readonly firebaseUid: string;
  readonly emailHash: string;
  readonly reason: TombstoneReason;
  readonly createdAt: Date;
  readonly expiresAt: Date;
}

export const AccountTombstoneSchema = new Schema<AccountTombstone>(
  {
    userId: { type: Schema.Types.ObjectId },
    firebaseUid: { type: String, required: true },
    emailHash: { type: String, required: true },
    reason: { type: String, enum: TOMBSTONE_REASONS, required: true },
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
AccountTombstoneSchema.index({ userId: 1 });
AccountTombstoneSchema.index({ expiresAt: 1 }, { expireAfterSeconds: 0 });

/** SHA-256 hex of an email already normalised by `normalizeEmail`. */
export function hashEmail(normalizedEmail: string): string {
  return createHash('sha256').update(normalizedEmail).digest('hex');
}
