import { Schema, type Types } from 'mongoose';

export const CIRCLE_MODEL = 'Circle';

export const CIRCLE_TYPES = ['hostel', 'pg', 'society', 'flat', 'office'] as const;
export type CircleType = (typeof CIRCLE_TYPES)[number];

export const CIRCLE_STATUSES = ['active', 'archived'] as const;
export type CircleStatus = (typeof CIRCLE_STATUSES)[number];

export const CIRCLE_NAME_MIN_LENGTH = 2;
export const CIRCLE_NAME_MAX_LENGTH = 60;
export const CIRCLE_CITY_MIN_LENGTH = 2;
export const CIRCLE_CITY_MAX_LENGTH = 40;
export const CIRCLE_LANDMARK_MAX_LENGTH = 80;
export const INVITE_CODE_LENGTH = 8;
export const INVITE_CODE_PATTERN = /^[0-9A-HJKMNP-TV-Z]{8}$/;

export interface GeoPoint {
  readonly type: 'Point';
  /** `[longitude, latitude]`, rounded to 4 decimal places on write. Never returned. */
  readonly coordinates: readonly [number, number];
}

/** A `circles` document as stored (docs/data-model.md §2.2). Read with `.lean()`. */
export interface Circle {
  readonly _id: Types.ObjectId;
  readonly name: string;
  readonly type: CircleType;
  readonly city: string;
  readonly location: GeoPoint;
  readonly landmark?: string;
  readonly inviteCode: string;
  readonly emailDomains: readonly string[];
  readonly womenOnly: boolean;
  readonly adminIds: readonly Types.ObjectId[];
  readonly memberCount: number;
  readonly status: CircleStatus;
  readonly createdBy: Types.ObjectId;
  readonly createdAt: Date;
  readonly updatedAt: Date;
}

const GeoPointSchema = new Schema<GeoPoint>(
  {
    type: { type: String, enum: ['Point'], required: true, default: 'Point' },
    coordinates: {
      type: [Number],
      required: true,
      validate: {
        validator: (coords: number[]) => {
          if (!Array.isArray(coords) || coords.length !== 2) {
            return false;
          }
          const [lng, lat] = coords;
          return (
            lng !== undefined &&
            lat !== undefined &&
            lng >= -180 &&
            lng <= 180 &&
            lat >= -90 &&
            lat <= 90
          );
        },
        message: 'location coordinates must be [lng, lat] within valid ranges',
      },
    },
  },
  { _id: false },
);

export const CircleSchema = new Schema<Circle>(
  {
    name: {
      type: String,
      required: true,
      trim: true,
      minlength: CIRCLE_NAME_MIN_LENGTH,
      maxlength: CIRCLE_NAME_MAX_LENGTH,
    },
    type: { type: String, enum: CIRCLE_TYPES, required: true },
    city: {
      type: String,
      required: true,
      trim: true,
      minlength: CIRCLE_CITY_MIN_LENGTH,
      maxlength: CIRCLE_CITY_MAX_LENGTH,
    },
    location: { type: GeoPointSchema, required: true },
    landmark: { type: String, trim: true, maxlength: CIRCLE_LANDMARK_MAX_LENGTH },
    inviteCode: {
      type: String,
      required: true,
      uppercase: true,
      trim: true,
      minlength: INVITE_CODE_LENGTH,
      maxlength: INVITE_CODE_LENGTH,
      match: INVITE_CODE_PATTERN,
    },
    emailDomains: {
      type: [String],
      default: [],
    },
    womenOnly: { type: Boolean, required: true, default: false },
    adminIds: {
      type: [{ type: Schema.Types.ObjectId, ref: 'User' }],
      default: [],
    },
    memberCount: {
      type: Number,
      required: true,
      min: 0,
      default: 0,
      validate: Number.isInteger,
    },
    status: { type: String, enum: CIRCLE_STATUSES, required: true, default: 'active' },
    createdBy: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  },
  { collection: 'circles', timestamps: true, strict: 'throw' },
);

// Indexes (docs/data-model.md §2.2 and ADR 0030 #6).
CircleSchema.index({ location: '2dsphere' });
CircleSchema.index({ inviteCode: 1 }, { unique: true });
CircleSchema.index({ emailDomains: 1 });
CircleSchema.index({ name: 'text', landmark: 'text' });
CircleSchema.index({ createdBy: 1, createdAt: -1 });
