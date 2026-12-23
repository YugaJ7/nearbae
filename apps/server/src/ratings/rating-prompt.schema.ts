import { Schema, type Types } from 'mongoose';

import { PLATFORMS, type Platform } from '../app-config/app-config.dto';
import type { UserAvatar } from '../users/user.schema';

export const RATING_PROMPT_MODEL = 'RatingPrompt';
/** ADR 0034 #6: a prompt can be answered for 24 h after close. */
export const RATING_PROMPT_TTL_MS = 24 * 60 * 60_000;

export interface RatingTarget {
  readonly userId: Types.ObjectId;
  readonly firstName: string;
  readonly avatar: UserAvatar;
}

/** One open "rate your order" prompt per member of a `completed` group (ADR 0034 #6). */
export interface RatingPrompt {
  readonly _id: Types.ObjectId;
  readonly userId: Types.ObjectId;
  readonly orderRef: string;
  readonly platform: Platform;
  readonly closedAt: Date;
  readonly targets: readonly RatingTarget[];
  /** TTL: closedAt + 24 h. Submit or skip deletes the prompt earlier. */
  readonly expiresAt: Date;
}

export const RatingPromptSchema = new Schema<RatingPrompt>(
  {
    userId: { type: Schema.Types.ObjectId, required: true },
    orderRef: { type: String, required: true },
    platform: { type: String, enum: PLATFORMS, required: true },
    closedAt: { type: Date, required: true },
    targets: {
      type: [
        new Schema<RatingTarget>(
          {
            userId: { type: Schema.Types.ObjectId, required: true },
            firstName: { type: String, required: true },
            avatar: {
              type: { type: String, required: true },
              value: { type: String, required: true },
            },
          },
          { _id: false },
        ),
      ],
      default: [],
    },
    expiresAt: { type: Date, required: true },
  },
  { collection: 'ratingPrompts', versionKey: false },
);

RatingPromptSchema.index({ userId: 1, expiresAt: 1 });
RatingPromptSchema.index({ userId: 1, orderRef: 1 }, { unique: true });
RatingPromptSchema.index({ expiresAt: 1 }, { expireAfterSeconds: 0 });
