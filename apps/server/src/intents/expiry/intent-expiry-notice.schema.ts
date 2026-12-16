import { Schema, type Types } from 'mongoose';

export const INTENT_EXPIRY_NOTICE_MODEL = 'IntentExpiryNotice';
export const INTENT_EXPIRY_NOTICE_TTL_SECONDS = 3600;

/**
 * Deduplication record for the "expiring soon" notice, keyed by `<intentId>:<expiresAtISO>`
 * so a renewed intent (new `expiresAt`) receives a fresh notice.
 */
export interface IntentExpiryNotice {
  readonly _id: Types.ObjectId;
  readonly key: string;
  readonly intentId: Types.ObjectId;
  readonly createdAt: Date;
}

export const IntentExpiryNoticeSchema = new Schema<IntentExpiryNotice>(
  {
    key: { type: String, required: true },
    intentId: { type: Schema.Types.ObjectId, ref: 'Intent', required: true },
    createdAt: { type: Date, required: true, default: Date.now },
  },
  { collection: 'intentExpiryNotices', strict: 'throw' },
);

IntentExpiryNoticeSchema.index({ key: 1 }, { unique: true });
IntentExpiryNoticeSchema.index(
  { createdAt: 1 },
  { expireAfterSeconds: INTENT_EXPIRY_NOTICE_TTL_SECONDS },
);
