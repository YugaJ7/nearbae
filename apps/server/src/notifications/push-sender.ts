import { Inject, Injectable, Logger } from '@nestjs/common';
import type { Messaging, MulticastMessage } from 'firebase-admin/messaging';

import { DevicesRepository } from '../devices/devices.repository';
import { FIREBASE_MESSAGING } from '../firebase/firebase-admin.module';
import { UsersRepository } from '../users/users.repository';
import { InboxService } from './inbox.service';
import type { PushMessage, PushResult } from './push.types';

/** Injection token for {@link PushSender}. */
export const PUSH_SENDER = Symbol('PUSH_SENDER');

const MAX_PAYLOAD_BYTES = 3500;
const NOTIFICATION_ICON = 'ic_stat_nearbae';
const NOTIFICATION_COLOR = '#2455C5';
const DEAD_TOKEN_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
]);

/** Dispatches user-visible push notifications across a user's registered devices. */
export interface PushSender {
  send(message: PushMessage): Promise<PushResult>;
}

// firebase-admin deprecates token-based MulticastMessage in favour of FidMulticastMessage,
// but we store and target FCM registration tokens directly.
// eslint-disable-next-line @typescript-eslint/no-deprecated
type MulticastPayload = Omit<MulticastMessage, 'tokens'>;

/**
 * Stores every notification in the user's inbox, then sends it as an FCM HTTP v1 multicast. A muted
 * category only skips the push: the inbox row is still written (realtime-events §6, ADR 0035).
 */
@Injectable()
export class FcmPushSender implements PushSender {
  private readonly logger = new Logger(FcmPushSender.name);

  constructor(
    @Inject(FIREBASE_MESSAGING) private readonly messaging: Messaging,
    private readonly users: UsersRepository,
    private readonly devices: DevicesRepository,
    private readonly inbox: InboxService,
  ) {}

  async send(message: PushMessage): Promise<PushResult> {
    const user = await this.users.findById(String(message.userId));
    if (user === null || user.status !== 'active') {
      return { status: 'skipped_setting' };
    }
    const notificationId = await this.inbox.record(message);
    if (!user.settings.notifications[message.category]) {
      return { status: 'skipped_setting' };
    }

    const payload = buildPayload(message, notificationId);
    const payloadBytes = Buffer.byteLength(JSON.stringify(payload), 'utf8');
    if (payloadBytes > MAX_PAYLOAD_BYTES) {
      throw new Error(`Push payload exceeds ${MAX_PAYLOAD_BYTES} bytes (${payloadBytes} bytes)`);
    }

    const tokens = await this.devices.tokensFor(user._id);
    if (tokens.length === 0) {
      return { status: 'skipped_no_device' };
    }

    try {
      // eslint-disable-next-line @typescript-eslint/no-deprecated
      const response = await this.messaging.sendEachForMulticast({
        ...payload,
        // eslint-disable-next-line @typescript-eslint/no-deprecated
        tokens,
      });

      const deadTokens: string[] = [];
      const errorCodes = new Set<string>();
      response.responses.forEach((item, index) => {
        if (!item.success) {
          const code = item.error?.code ?? 'unknown';
          errorCodes.add(code);
          const token = tokens[index];
          if (token !== undefined && DEAD_TOKEN_CODES.has(code)) {
            deadTokens.push(token);
          }
        }
      });

      if (deadTokens.length > 0) {
        await this.devices.removeTokens(deadTokens);
      }

      if (response.failureCount > 0) {
        this.logger.warn(
          {
            sent: response.successCount,
            failed: response.failureCount,
            removed: deadTokens.length,
            codes: [...errorCodes],
          },
          'FCM multicast completed with failures',
        );
      }

      return {
        status: 'sent',
        sent: response.successCount,
        failed: response.failureCount,
      };
    } catch (error: unknown) {
      this.logger.warn(
        {
          sent: 0,
          failed: tokens.length,
          code: extractErrorCode(error),
        },
        'FCM multicast send failed',
      );
      return {
        status: 'sent',
        sent: 0,
        failed: tokens.length,
      };
    }
  }
}

function buildPayload(message: PushMessage, notificationId: string | null): MulticastPayload {
  const data: Record<string, string> = {
    ...(message.data ?? {}),
    eventId: message.eventId,
    type: message.type,
    route: message.route,
    ...(notificationId !== null ? { notificationId } : {}),
  };

  return {
    notification: {
      title: message.title,
      body: message.body,
    },
    data,
    android: {
      priority: message.highPriority === true ? 'high' : 'normal',
      ...(message.ttlSeconds !== undefined ? { ttl: message.ttlSeconds * 1000 } : {}),
      ...(message.tag !== undefined ? { collapseKey: message.tag } : {}),
      notification: {
        title: message.title,
        body: message.body,
        channelId: message.channelId,
        ...(message.tag !== undefined ? { tag: message.tag } : {}),
        visibility: 'private',
        icon: NOTIFICATION_ICON,
        color: NOTIFICATION_COLOR,
      },
    },
  };
}

function extractErrorCode(error: unknown): string {
  if (typeof error === 'object' && error !== null && 'code' in error) {
    if (typeof error.code === 'string') {
      return error.code;
    }
  }
  return 'unknown';
}
