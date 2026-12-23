import { Schema, type Types } from 'mongoose';

import { PLATFORMS, type Platform } from '../app-config/app-config.dto';

export const REQUEST_MODEL = 'Request';

export const REQUEST_STATUSES = [
  'pending',
  'accepted',
  'declined',
  'expired',
  'cancelled',
] as const;
export type RequestStatus = (typeof REQUEST_STATUSES)[number];

export const REQUEST_CANCEL_REASONS = [
  'sender_cancelled',
  'intent_ended',
  'group_joined',
  'group_full',
  'blocked',
  'account_closed',
] as const;
export type RequestCancelReason = (typeof REQUEST_CANCEL_REASONS)[number];

/** What the other side may see: a block is never revealed (ADR 0032 #5), it reads as an ended search. */
export function publicCancelReason(
  reason: RequestCancelReason | null | undefined,
): RequestCancelReason | null {
  if (reason == null) return null;
  return reason === 'blocked' ? 'intent_ended' : reason;
}

/** SPEC §13 / ADR 0032. */
export const REQUEST_TTL_MS = 60_000;
export const MAX_PENDING_OUTGOING = 3;
export const MAX_SENDS_PER_HOUR = 20;
export const SEND_WINDOW_MS = 3_600_000;
/** Resolved requests are kept 24 h (data-model §2.5), then removed by TTL. */
export const REQUEST_PURGE_AFTER_MS = 24 * 3_600_000;

/** A `requests` document as stored (data-model §2.5, amended by ADR 0032 / 0033: platform, cart and gap). */
export interface Request {
  readonly _id: Types.ObjectId;
  readonly fromUserId: Types.ObjectId;
  readonly toUserId: Types.ObjectId;
  /** Defines the sender's "search": targets declined/expired from it stay hidden from it. */
  readonly fromIntentId: Types.ObjectId;
  readonly toIntentId: Types.ObjectId;
  readonly platform: Platform;
  /** Sender's cart value and gap, snapshotted from their intent (ADR 0033 #6). */
  readonly fromCartValueInr: number;
  readonly fromGapInr: number;
  readonly distanceM: number;
  /** The group the request targets or joined. */
  readonly groupId?: Types.ObjectId | null;
  /** Joined a hostless group at once: stored `accepted`, never pending (ADR 0033 #5). */
  readonly joinedImmediately?: boolean;
  readonly status: RequestStatus;
  readonly cancelReason?: RequestCancelReason | null;
  readonly expiresAt: Date;
  readonly respondedAt?: Date | null;
  readonly purgeAt: Date;
  readonly createdAt: Date;
  readonly updatedAt: Date;
}

export const RequestSchema = new Schema<Request>(
  {
    fromUserId: { type: Schema.Types.ObjectId, required: true },
    toUserId: { type: Schema.Types.ObjectId, required: true },
    fromIntentId: { type: Schema.Types.ObjectId, required: true },
    toIntentId: { type: Schema.Types.ObjectId, required: true },
    platform: { type: String, enum: PLATFORMS, required: true },
    fromCartValueInr: { type: Number, required: true, min: 1 },
    fromGapInr: { type: Number, required: true, min: 0 },
    distanceM: { type: Number, required: true, min: 0 },
    groupId: { type: Schema.Types.ObjectId, default: null },
    joinedImmediately: { type: Boolean, default: false },
    status: { type: String, enum: REQUEST_STATUSES, required: true, default: 'pending' },
    cancelReason: { type: String, enum: [...REQUEST_CANCEL_REASONS, null], default: null },
    expiresAt: { type: Date, required: true },
    respondedAt: { type: Date, default: null },
    purgeAt: { type: Date, required: true },
  },
  { collection: 'requests', timestamps: true, versionKey: false },
);

RequestSchema.index({ toUserId: 1, status: 1 });
RequestSchema.index({ fromUserId: 1, status: 1 });
RequestSchema.index({ fromUserId: 1, createdAt: -1 });
RequestSchema.index({ fromIntentId: 1, status: 1 });
RequestSchema.index({ toUserId: 1, toIntentId: 1, status: 1 });
RequestSchema.index({ status: 1, expiresAt: 1 });
// Group close deletes the group's requests, inside its transaction.
RequestSchema.index({ groupId: 1 });
// One pending request per ordered pair; the service also checks the reverse direction.
RequestSchema.index(
  { fromUserId: 1, toUserId: 1 },
  { unique: true, partialFilterExpression: { status: 'pending' } },
);
RequestSchema.index({ purgeAt: 1 }, { expireAfterSeconds: 0 });
