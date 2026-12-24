import { Schema, type Types } from 'mongoose';

import { NOTIFICATION_CATEGORIES, type NotificationCategory } from '../users/user.constants';

export const NOTIFICATION_MODEL = 'Notification';

/** OpenAPI `NotificationType`. `run_*` types are v2 (ADR 0035) and never sent in v1. */
export const NOTIFICATION_TYPES = [
  'nearby_order',
  'request_incoming',
  'request_accepted',
  'request_declined',
  'request_expired',
  'intent_expiring',
  'intent_expired',
  'payment_sent',
  'payment_confirmed',
  'payment_rejected',
  'payment_reminder',
  'order_placed',
  'item_unavailable',
  'member_left',
  'host_needed',
  'host_nudge',
  'delivery_reminder',
  'group_closed',
  'refund_due',
  'rate_order',
  'run_reminder',
  'run_cancelled',
  'run_started',
  'message',
] as const;
export type NotificationType = (typeof NOTIFICATION_TYPES)[number];

export const NOTIFICATION_TITLE_MAX = 80;
export const NOTIFICATION_BODY_MAX = 200;
/** Inbox rows live 30 days (data-model §2.12). */
export const NOTIFICATION_TTL_SECONDS = 30 * 24 * 60 * 60;

/** Deep-link target of an inbox row (OpenAPI `NotificationData`). */
export interface NotificationTarget {
  readonly route: string;
  readonly groupId?: string;
  readonly requestId?: string;
  readonly intentId?: string;
}

/** A `notifications` document: one row of a user's inbox (data-model §2.12). */
export interface InboxNotification {
  readonly _id: Types.ObjectId;
  readonly userId: Types.ObjectId;
  readonly type: NotificationType;
  readonly category: NotificationCategory;
  readonly title: string;
  readonly body: string;
  readonly data: NotificationTarget;
  /** Chat keeps one row per user and group, see {@link chatCollapseKey}. */
  readonly collapseKey?: string;
  readonly readAt: Date | null;
  /** Moves forward when a collapsed row is updated, so it sorts and expires by its last message. */
  readonly createdAt: Date;
}

/** Collapse key (and Android tag) of a group's chat notification. */
export function chatCollapseKey(groupId: Types.ObjectId): string {
  return `message:${groupId.toHexString()}`;
}

export const NotificationSchema = new Schema<InboxNotification>(
  {
    userId: { type: Schema.Types.ObjectId, required: true },
    type: { type: String, enum: NOTIFICATION_TYPES, required: true },
    category: { type: String, enum: NOTIFICATION_CATEGORIES, required: true },
    title: { type: String, required: true, maxlength: NOTIFICATION_TITLE_MAX },
    body: { type: String, required: true, maxlength: NOTIFICATION_BODY_MAX },
    data: {
      type: new Schema<NotificationTarget>(
        {
          route: { type: String, required: true },
          groupId: { type: String },
          requestId: { type: String },
          intentId: { type: String },
        },
        { _id: false },
      ),
      required: true,
    },
    collapseKey: { type: String },
    readAt: { type: Date, default: null },
    createdAt: { type: Date, required: true },
  },
  { collection: 'notifications', versionKey: false },
);

NotificationSchema.index({ userId: 1, createdAt: -1 });
NotificationSchema.index(
  { userId: 1, collapseKey: 1 },
  { unique: true, partialFilterExpression: { collapseKey: { $type: 'string' } } },
);
NotificationSchema.index({ createdAt: 1 }, { expireAfterSeconds: NOTIFICATION_TTL_SECONDS });
