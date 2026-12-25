import { Schema, type Types } from 'mongoose';

export const BLOCK_MODEL = 'Block';

/**
 * A `blocks` row (docs/data-model.md §2.10), written by `BlocksService`. Blocks apply in both directions
 * (SPEC §13).
 */
export interface Block {
  readonly _id: Types.ObjectId;
  readonly userId: Types.ObjectId;
  readonly blockedUserId: Types.ObjectId;
  readonly createdAt: Date;
  /** A year after `createdAt`. Absent while an open report links the pair, so the block stays. */
  readonly expiresAt?: Date;
}

export const BlockSchema = new Schema<Block>(
  {
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    blockedUserId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    expiresAt: { type: Date },
  },
  { collection: 'blocks', timestamps: { createdAt: true, updatedAt: false }, strict: 'throw' },
);

BlockSchema.index({ userId: 1, blockedUserId: 1 }, { unique: true });
BlockSchema.index({ blockedUserId: 1 });
BlockSchema.index({ expiresAt: 1 }, { expireAfterSeconds: 0 });
