import { Schema, type Types } from 'mongoose';

import { PLATFORMS, type Platform } from '../app-config/app-config.dto';

export const INTENT_MODEL = 'Intent';

export const INTENT_MODES = ['need_item', 'ordering'] as const;
export type IntentMode = (typeof INTENT_MODES)[number];

export const INTENT_STATUSES = ['active', 'matched', 'cancelled', 'expired'] as const;
export type IntentStatus = (typeof INTENT_STATUSES)[number];

/** Scan ranges in metres; the app auto-widens through them (ADR 0031 #7). */
export const RADIUS_STEPS_M = [50, 100, 200, 500] as const;
export type RadiusM = (typeof RADIUS_STEPS_M)[number];
export const MAX_RADIUS_M: RadiusM = 500;

export const INTENT_LIFETIME_MS = 30 * 60 * 1000;
export const INTENT_ITEM_NAME_MAX_LENGTH = 60;
export const INTENT_LANDMARK_MAX_LENGTH = 80;
export const INTENT_AMOUNT_MIN_INR = 1;
export const INTENT_AMOUNT_MAX_INR = 5000;
export const INTENT_CART_MAX_INR = 20000;
export const INTENT_THRESHOLD_MIN_INR = 1;
export const INTENT_THRESHOLD_MAX_INR = 2000;
export const INTENT_FEE_MAX_INR = 200;
/** Coordinates are stored rounded to 4 decimals (~10 m, SPEC §13). */
export const INTENT_COORDINATE_DECIMALS = 4;

export interface IntentPoint {
  readonly type: 'Point';
  /** `[longitude, latitude]`, rounded to 4 decimals. Never returned to anyone. */
  readonly coordinates: readonly [number, number];
}

/**
 * An `intents` document as stored (docs/data-model.md §2.4, minus the circle and women-only fields
 * removed by ADR 0031). Read with `.lean()`.
 */
export interface Intent {
  readonly _id: Types.ObjectId;
  readonly userId: Types.ObjectId;
  /** Set for a host's find-more intent (Phase 6). */
  readonly groupId?: Types.ObjectId | null;
  readonly mode: IntentMode;
  readonly platform: Platform;
  readonly itemName: string;
  readonly amountInr: number;
  readonly cartValueInr?: number | null;
  readonly freeDeliveryThresholdInr?: number | null;
  readonly deliveryFeeInr?: number | null;
  readonly radiusM: RadiusM;
  /** Present only while `status == active`; `$unset` on every terminal transition. */
  readonly location?: IntentPoint;
  readonly landmark?: string | null;
  readonly status: IntentStatus;
  readonly renewCount: number;
  readonly expiresAt: Date;
  readonly isSeed?: boolean;
  readonly createdAt: Date;
  readonly updatedAt: Date;
}

/** Rounds one coordinate to the stored precision (~10 m). */
export function roundCoordinate(value: number): number {
  const factor = 10 ** INTENT_COORDINATE_DECIMALS;
  return Math.round(value * factor) / factor;
}

/** Builds the stored point from a client position, rounding both axes. */
export function toIntentPoint(position: {
  readonly lat: number;
  readonly lng: number;
}): IntentPoint {
  return {
    type: 'Point',
    coordinates: [roundCoordinate(position.lng), roundCoordinate(position.lat)],
  };
}

const IntentPointSchema = new Schema<IntentPoint>(
  {
    type: { type: String, enum: ['Point'], required: true, default: 'Point' },
    coordinates: {
      type: [Number],
      required: true,
      validate: {
        validator: (coords: number[]) =>
          Array.isArray(coords) &&
          coords.length === 2 &&
          coords[0] !== undefined &&
          coords[1] !== undefined &&
          coords[0] >= -180 &&
          coords[0] <= 180 &&
          coords[1] >= -90 &&
          coords[1] <= 90,
        message: 'location coordinates must be [lng, lat] within valid ranges',
      },
    },
  },
  { _id: false },
);

const isInteger = { validator: Number.isInteger, message: '{PATH} must be an integer' };

export const IntentSchema = new Schema<Intent>(
  {
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    groupId: { type: Schema.Types.ObjectId, ref: 'Group', default: null },
    mode: { type: String, enum: INTENT_MODES, required: true },
    platform: { type: String, enum: PLATFORMS, required: true },
    itemName: {
      type: String,
      required: true,
      trim: true,
      minlength: 1,
      maxlength: INTENT_ITEM_NAME_MAX_LENGTH,
    },
    amountInr: {
      type: Number,
      required: true,
      min: INTENT_AMOUNT_MIN_INR,
      max: INTENT_AMOUNT_MAX_INR,
      validate: isInteger,
    },
    cartValueInr: { type: Number, min: 0, max: INTENT_CART_MAX_INR, default: null },
    freeDeliveryThresholdInr: {
      type: Number,
      min: INTENT_THRESHOLD_MIN_INR,
      max: INTENT_THRESHOLD_MAX_INR,
      default: null,
    },
    deliveryFeeInr: { type: Number, min: 0, max: INTENT_FEE_MAX_INR, default: null },
    radiusM: { type: Number, enum: RADIUS_STEPS_M, required: true, default: 50 },
    location: { type: IntentPointSchema, required: false },
    landmark: { type: String, trim: true, maxlength: INTENT_LANDMARK_MAX_LENGTH, default: null },
    status: { type: String, enum: INTENT_STATUSES, required: true, default: 'active' },
    renewCount: { type: Number, required: true, default: 0, min: 0 },
    expiresAt: { type: Date, required: true },
    isSeed: { type: Boolean },
  },
  { collection: 'intents', timestamps: true, strict: 'throw' },
);

// Indexes (docs/data-model.md §2.4).
IntentSchema.index({ location: '2dsphere', status: 1 });
IntentSchema.index({ userId: 1 }, { unique: true, partialFilterExpression: { status: 'active' } });
/**
 * Purge grace after `expiresAt`. The 15 s sweeper must see an expired intent first so it can fan out
 * `removed` / `expired` and unset the location (ADR 0030); the TTL index is only the backstop.
 */
export const INTENT_PURGE_GRACE_S = 600;
IntentSchema.index({ expiresAt: 1 }, { expireAfterSeconds: INTENT_PURGE_GRACE_S });
IntentSchema.index({ groupId: 1 }, { partialFilterExpression: { groupId: { $type: 'objectId' } } });
