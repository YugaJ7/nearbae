import { randomUUID } from 'node:crypto';

import { Inject, Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model } from 'mongoose';

import type { IntentEventsPort } from '../intents/intent-events.port';
import type { Intent } from '../intents/intent.schema';
import { NearbyVisibilityService } from '../nearby/visibility/nearby-visibility.service';
import { copy, PUSH_TITLE } from '../notifications/copy.en';
import { PUSH_SENDER, type PushSender } from '../notifications/push-sender';
import { SocketConnectionRegistry } from '../realtime/auth/socket-connection-registry';
import { NearbyFanout } from '../realtime/nearby-fanout';
import { USER_MODEL, type User } from '../users/user.schema';
import { RequestsService } from './requests.service';

/** SPEC §14: "someone nearby is ordering" at most once per 15 min per receiver. */
export const NEARBY_PUSH_GAP_MS = 15 * 60_000;
/** Upper bound of "nearby ordering" pushes for one new intent. */
const NEARBY_PUSH_MAX_RECEIVERS = 50;
const NEARBY_TTL_S = 15 * 60;

/**
 * The `INTENT_EVENTS` implementation (ADR 0032): the nearby fan-out, plus the request and push side
 * effects of intent transitions — an intent leaving `active` cancels its pending requests
 * (`intent_ended`), expiry notices are pushed to the owner, and a new intent pushes "someone nearby
 * is ordering" to same-platform viewers in range who are not in a group (ADR 0033 #7; rate-limited
 * per receiver).
 */
@Injectable()
export class IntentEventsHub implements IntentEventsPort {
  private readonly logger = new Logger(IntentEventsHub.name);

  constructor(
    private readonly fanout: NearbyFanout,
    private readonly requests: RequestsService,
    private readonly visibility: NearbyVisibilityService,
    @Inject(PUSH_SENDER) private readonly push: PushSender,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    private readonly registry: SocketConnectionRegistry,
  ) {}

  async onIntentCreated(intent: Intent): Promise<void> {
    await this.fanout.onIntentCreated(intent);
    if (intent.groupId == null) await this.safely(() => this.pushNearbyOrdering(intent));
  }

  async onIntentUpdated(intent: Intent, previous?: Intent): Promise<void> {
    await this.fanout.onIntentUpdated(intent, previous);
  }

  async onIntentRenewed(intent: Intent): Promise<void> {
    await this.fanout.onIntentRenewed(intent);
  }

  async onIntentStopped(intent: Intent): Promise<void> {
    await this.fanout.onIntentStopped(intent);
    await this.safely(() => this.requests.cancelForIntent(intent._id));
  }

  async onIntentExpiring(intent: Intent, minutesLeft: number): Promise<void> {
    // One id for the socket event and the push, so the app shows the notice once (§5.4).
    const eventId = randomUUID();
    this.fanout.onIntentExpiring(intent, minutesLeft, eventId);
    await this.safely(() =>
      this.pushOwner(
        intent,
        'intent_expiring',
        copy.notif_intent_expiring_body(minutesLeft),
        eventId,
      ),
    );
  }

  async onIntentExpired(intent: Intent): Promise<void> {
    const eventId = randomUUID();
    await this.fanout.onIntentExpired(intent, eventId);
    await this.safely(() => this.requests.cancelForIntent(intent._id));
    await this.safely(() =>
      this.pushOwner(intent, 'intent_expired', copy.notif_intent_expired_body(), eventId),
    );
  }

  private async pushOwner(
    intent: Intent,
    type: string,
    body: string,
    eventId: string,
  ): Promise<void> {
    await this.push.send({
      userId: intent.userId,
      category: 'nearby_orders',
      channelId: 'nearby_orders',
      type,
      route: '/',
      eventId,
      title: PUSH_TITLE,
      body,
      ttlSeconds: NEARBY_TTL_S,
      tag: `intent:${intent._id.toHexString()}`,
      data: { v: '1', intentId: intent._id.toHexString() },
    });
  }

  private async pushNearbyOrdering(intent: Intent): Promise<void> {
    const now = new Date();
    const author = await this.users
      .findById(intent.userId, { name: 1 })
      .lean<Pick<User, 'name'>>()
      .exec();
    // Viewers with the app open already get `nearby.changed`; the push is for the rest (§5.6).
    const viewers = (await this.visibility.viewersOf(intent, now))
      .filter(
        (match) =>
          match.viewerIntent.groupId == null &&
          !this.registry.isConnected(match.viewerIntent.userId.toHexString()),
      )
      .slice(0, NEARBY_PUSH_MAX_RECEIVERS);
    const cutoff = new Date(now.getTime() - NEARBY_PUSH_GAP_MS);
    for (const match of viewers) {
      const receiverId = match.viewerIntent.userId;
      // Atomic claim of the receiver's 15-minute slot, so concurrent intents cannot double-push.
      const claimed = await this.users
        .updateOne(
          {
            _id: receiverId,
            status: 'active',
            activeGroupId: null,
            'settings.notifications.nearby_orders': true,
            $or: [{ lastNearbyPushAt: { $exists: false } }, { lastNearbyPushAt: { $lte: cutoff } }],
          },
          { $set: { lastNearbyPushAt: now } },
        )
        .exec();
      if (claimed.modifiedCount !== 1) continue;
      const result = await this.push.send({
        userId: receiverId,
        category: 'nearby_orders',
        channelId: 'nearby_orders',
        type: 'nearby_order',
        route: '/nearby',
        eventId: randomUUID(),
        title: PUSH_TITLE,
        body: copy.notif_nearby_ordering_body(author?.name, intent.platform, match.distanceM),
        ttlSeconds: NEARBY_TTL_S,
        tag: 'nearby_order',
        data: { v: '1', intentId: intent._id.toHexString() },
      });
      // Nothing reached a device: give the slot back (the previous push was ≥ 15 min ago anyway).
      if (result.status !== 'sent' || result.sent === 0) {
        await this.users
          .updateOne(
            { _id: receiverId, lastNearbyPushAt: now },
            { $unset: { lastNearbyPushAt: 1 } },
          )
          .exec();
      }
    }
  }

  private async safely(work: () => Promise<unknown>): Promise<void> {
    try {
      await work();
    } catch (error: unknown) {
      this.logger.warn({ err: String(error) }, 'intent side effect failed');
    }
  }
}
