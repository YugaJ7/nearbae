import { Schema, type Types } from 'mongoose';

export const BLOCK_MODEL = 'Block';

/**
 * A `blocks` row (docs/data-model.md §2.10). Phase 4 only reads it for visibility; the block and unblock
 * endpoints arrive in Phase 9. Blocks apply in both directions (SPEC §13).
 */
export interface Block {
  readonly _id: Types.ObjectId;
  readonly userId: Types.ObjectId;
  readonly blockedUserId: Types.ObjectId;
  readonly createdAt: Date;
}

export const BlockSchema = new Schema<Block>(
  {
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    blockedUserId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  },
  { collection: 'blocks', timestamps: { createdAt: true, updatedAt: false }, strict: 'throw' },
);

BlockSchema.index({ userId: 1, blockedUserId: 1 }, { unique: true });
BlockSchema.index({ blockedUserId: 1 });
