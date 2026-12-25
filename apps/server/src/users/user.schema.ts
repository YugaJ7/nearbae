import { Schema, type Types } from 'mongoose';

import {
  AVATAR_TYPES,
  AVATAR_VALUE_MAX_LENGTH,
  EMAIL_MAX_LENGTH,
  GENDERS,
  NAME_MAX_LENGTH,
  THEME_PREFERENCES,
  UPI_ID_MAX_LENGTH,
  USER_STATUSES,
  type AvatarType,
  type Gender,
  type NotificationCategory,
  type ThemePreference,
  type UserStatus,
} from './user.constants';

export const USER_MODEL = 'User';

export interface UserAvatar {
  readonly type: AvatarType;
  readonly value: string;
}

export interface UserStats {
  readonly ratingUp: number;
  readonly ratingDown: number;
  readonly ordersPooled: number;
  readonly feesSavedInr: number;
}

export interface UserSettings {
  readonly notifications: Readonly<Record<NotificationCategory, boolean>>;
  readonly theme: ThemePreference;
}

export interface UserLegal {
  readonly termsVersion: string;
  readonly privacyVersion: string;
  readonly acceptedAt: Date;
  readonly ageConfirmedAt: Date;
}

export interface UserModeration {
  readonly openReportCount: number;
  readonly hiddenFromNearby: boolean;
}

/** Why and when an admin suspended the account; only admins see it. */
export interface UserSuspension {
  readonly reason: string;
  readonly at: Date;
}

/** A `users` document as stored (docs/data-model.md §2.1). Read with `.lean()`. */
export interface User {
  readonly _id: Types.ObjectId;
  /** Absent only after soft delete. */
  readonly firebaseUid?: string;
  /** Lowercased. Absent only after soft delete. */
  readonly email?: string;
  readonly emailDomain: string;
  readonly emailVerified: boolean;
  readonly name?: string;
  readonly gender?: Gender;
  readonly avatar: UserAvatar;
  readonly upiId?: string;
  readonly stats: UserStats;
  readonly settings: UserSettings;
  readonly legal?: UserLegal;
  readonly status: UserStatus;
  readonly activeGroupId?: Types.ObjectId | null;
  readonly moderation: UserModeration;
  readonly suspension?: UserSuspension;
  /** The last time an admin lifted a suspension; reports upheld before it no longer count (ADR 0037). */
  readonly reinstatedAt?: Date;
  readonly lastNearbyPushAt?: Date;
  /** Bumped inside every request-send transaction so parallel sends touching a user conflict (ADR 0032). */
  readonly requestLockSeq?: number;
  readonly deletedAt?: Date;
  readonly isSeed?: boolean;
  readonly createdAt: Date;
  readonly updatedAt: Date;
}

const nonNegativeInt = { type: Number, min: 0, default: 0, validate: Number.isInteger };
const enabled = { type: Boolean, default: true };

export const UserSchema = new Schema<User>(
  {
    firebaseUid: { type: String, trim: true },
    email: { type: String, trim: true, lowercase: true, maxlength: EMAIL_MAX_LENGTH },
    emailDomain: { type: String, required: true, trim: true, lowercase: true },
    emailVerified: { type: Boolean, required: true },
    name: { type: String, trim: true, maxlength: NAME_MAX_LENGTH },
    gender: { type: String, enum: GENDERS },
    avatar: {
      type: new Schema(
        {
          type: { type: String, enum: AVATAR_TYPES, required: true },
          value: { type: String, required: true, maxlength: AVATAR_VALUE_MAX_LENGTH },
        },
        { _id: false },
      ),
      required: true,
    },
    upiId: { type: String, trim: true, maxlength: UPI_ID_MAX_LENGTH },
    stats: {
      ratingUp: nonNegativeInt,
      ratingDown: nonNegativeInt,
      ordersPooled: nonNegativeInt,
      feesSavedInr: nonNegativeInt,
    },
    settings: {
      notifications: {
        nearby_orders: enabled,
        requests: enabled,
        order_updates: enabled,
        order_runs: enabled,
        messages: enabled,
      },
      theme: { type: String, enum: THEME_PREFERENCES, default: 'system' },
    },
    legal: {
      type: new Schema(
        {
          termsVersion: { type: String, required: true },
          privacyVersion: { type: String, required: true },
          acceptedAt: { type: Date, required: true },
          ageConfirmedAt: { type: Date, required: true },
        },
        { _id: false },
      ),
      required: false,
    },
    status: { type: String, enum: USER_STATUSES, required: true, default: 'active' },
    activeGroupId: { type: Schema.Types.ObjectId, ref: 'Group', default: null },
    moderation: {
      openReportCount: nonNegativeInt,
      hiddenFromNearby: { type: Boolean, default: false },
    },
    suspension: {
      type: new Schema(
        { reason: { type: String, required: true }, at: { type: Date, required: true } },
        { _id: false },
      ),
      required: false,
    },
    reinstatedAt: { type: Date },
    lastNearbyPushAt: { type: Date },
    requestLockSeq: { type: Number },
    deletedAt: { type: Date },
    isSeed: { type: Boolean },
  },
  { collection: 'users', timestamps: true, strict: 'throw' },
);

// Partial so soft-deleted users (uid and email `$unset`) never collide (data-model.md §2.1).
UserSchema.index(
  { firebaseUid: 1 },
  { unique: true, partialFilterExpression: { firebaseUid: { $type: 'string' } } },
);
UserSchema.index(
  { email: 1 },
  { unique: true, partialFilterExpression: { email: { $type: 'string' } } },
);
UserSchema.index({ status: 1, deletedAt: 1 });
// Group close frees every member by this field, inside its transaction.
UserSchema.index({ activeGroupId: 1 });
