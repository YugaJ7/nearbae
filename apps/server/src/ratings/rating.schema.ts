import { Schema, type Types } from 'mongoose';

export const RATING_MODEL = 'Rating';
export const RATING_TAGS = ['paid_on_time', 'easy_handover', 'friendly'] as const;
export type RatingTag = (typeof RATING_TAGS)[number];
/** ADR 0019 #15: individual rating rows are deleted after 90 days; totals stay on users.stats. */
export const RATING_TTL_SECONDS = 90 * 24 * 60 * 60;

/** A `ratings` document (data-model §2.9), keyed by order (ADR 0034 #6). */
export interface Rating {
  readonly _id: Types.ObjectId;
  readonly orderRef: string;
  readonly fromUserId: Types.ObjectId;
  readonly toUserId: Types.ObjectId;
  readonly positive: boolean;
  readonly tags: readonly RatingTag[];
  readonly createdAt: Date;
}

export const RatingSchema = new Schema<Rating>(
  {
    orderRef: { type: String, required: true },
    fromUserId: { type: Schema.Types.ObjectId, required: true },
    toUserId: { type: Schema.Types.ObjectId, required: true },
    positive: { type: Boolean, required: true },
    tags: { type: [String], enum: RATING_TAGS, default: [] },
  },
  { collection: 'ratings', timestamps: { createdAt: true, updatedAt: false }, versionKey: false },
);

RatingSchema.index({ orderRef: 1, fromUserId: 1, toUserId: 1 }, { unique: true });
RatingSchema.index({ toUserId: 1 });
RatingSchema.index({ fromUserId: 1 });
RatingSchema.index({ createdAt: 1 }, { expireAfterSeconds: RATING_TTL_SECONDS });
