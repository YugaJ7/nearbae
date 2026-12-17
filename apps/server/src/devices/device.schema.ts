import { Schema, type Types } from 'mongoose';

export const DEVICE_MODEL = 'Device';

export const DEVICE_PLATFORMS = ['android', 'ios'] as const;
export type DevicePlatform = (typeof DEVICE_PLATFORMS)[number];

export const DEVICE_TOKEN_MAX_LENGTH = 4096;
export const APP_VERSION_PATTERN = /^\d+\.\d+\.\d+$/;
/** Stale device tokens expire automatically after 60 days of inactivity (data-model §2.13). */
export const DEVICE_TTL_SECONDS = 60 * 24 * 60 * 60;

/** A `devices` document storing a user's FCM registration token. Read with `.lean()`. */
export interface Device {
  readonly _id: Types.ObjectId;
  readonly userId: Types.ObjectId;
  readonly token: string;
  readonly platform: DevicePlatform;
  readonly appVersion: string;
  readonly lastSeenAt: Date;
  readonly createdAt: Date;
  readonly updatedAt: Date;
}

export const DeviceSchema = new Schema<Device>(
  {
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    token: { type: String, required: true, maxlength: DEVICE_TOKEN_MAX_LENGTH },
    platform: { type: String, enum: DEVICE_PLATFORMS, required: true },
    appVersion: { type: String, required: true, match: APP_VERSION_PATTERN },
    lastSeenAt: { type: Date, required: true },
  },
  { collection: 'devices', timestamps: true, strict: 'throw' },
);

DeviceSchema.index({ userId: 1 });
DeviceSchema.index({ token: 1 }, { unique: true });
DeviceSchema.index({ lastSeenAt: 1 }, { expireAfterSeconds: DEVICE_TTL_SECONDS });
