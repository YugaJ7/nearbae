import type { Types } from 'mongoose';

import type { NotificationCategory } from '../users/user.constants';
import type { NotificationType } from './notification.schema';

/** Payload passed to {@link PushSender.send} to dispatch a push notification to one user. */
export interface PushMessage {
  readonly userId: string | Types.ObjectId;
  readonly category: NotificationCategory;
  readonly type: NotificationType;
  readonly route: string;
  readonly eventId: string;
  readonly title: string;
  readonly body: string;
  readonly data?: Readonly<Record<string, string>>;
  readonly highPriority?: boolean;
  readonly ttlSeconds?: number;
  readonly tag?: string;
  readonly channelId: string;
}

/** Outcome of a push dispatch attempt. */
export type PushResult =
  | { readonly status: 'skipped_setting' }
  | { readonly status: 'skipped_no_device' }
  | { readonly status: 'sent'; readonly sent: number; readonly failed: number };
