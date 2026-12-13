import { Schema } from 'mongoose';

/** Failed invite-code attempts per user per clock hour (ADR 0025 #11). */
export const INVITE_ATTEMPT_MODEL = 'InviteAttempt';

export interface InviteAttempt {
  readonly userId: string;
  /** Hours since the Unix epoch (`floor(ms / 3_600_000)`): the lockout lasts for the rest of that hour. */
  readonly window: number;
  readonly failures: number;
  readonly expiresAt: Date;
}

export const InviteAttemptSchema = new Schema<InviteAttempt>(
  {
    userId: { type: String, required: true },
    window: { type: Number, required: true },
    failures: { type: Number, required: true, default: 0 },
    expiresAt: { type: Date, required: true },
  },
  { collection: 'inviteAttempts', versionKey: false },
);
InviteAttemptSchema.index({ userId: 1, window: 1 }, { unique: true });
InviteAttemptSchema.index({ expiresAt: 1 }, { expireAfterSeconds: 0 });

/** One row per circle-creation attempt, kept 24 h, for the 3-per-day limit (ADR 0030 #6). */
export const CIRCLE_CREATION_MODEL = 'CircleCreation';

export interface CircleCreation {
  readonly userId: string;
  readonly createdAt: Date;
}

export const CircleCreationSchema = new Schema<CircleCreation>(
  {
    userId: { type: String, required: true },
    createdAt: { type: Date, required: true },
  },
  { collection: 'circleCreations', versionKey: false },
);
CircleCreationSchema.index({ userId: 1, createdAt: -1 });
CircleCreationSchema.index({ createdAt: 1 }, { expireAfterSeconds: 24 * 60 * 60 });
