import { randomUUID } from 'node:crypto';

import { Inject, Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model, Types } from 'mongoose';

import { type NearbyAuthor, toPublicUserDto } from '../nearby/nearby.mapper';
import { copy, PUSH_TITLE } from '../notifications/copy.en';
import { PUSH_SENDER, type PushSender } from '../notifications/push-sender';
import type { PushMessage } from '../notifications/push.types';
import { NearbyFanout } from '../realtime/nearby-fanout';
import { RealtimeEmitter } from '../realtime/realtime-emitter';
import { USER_MODEL, type User } from '../users/user.schema';
import { publicCancelReason, type Request } from './request.schema';
import type { AcceptOutcome, RequestEventsPort } from './request-events.port';

const INCOMING_TTL_S = 60;
const UPDATE_TTL_S = 15 * 60;
const AUTHOR_PROJECTION = { name: 1, avatar: 1, stats: 1 } as const;

/**
 * Socket + FCM side effects of request transitions (realtime-events §3.3, §3.4, §6). The socket
 * event and the push share one `eventId` so the app shows each change once (§5.4). Never throws.
 */
@Injectable()
export class RequestEventsPublisher implements RequestEventsPort {
  private readonly logger = new Logger(RequestEventsPublisher.name);

  constructor(
    private readonly emitter: RealtimeEmitter,
    private readonly fanout: NearbyFanout,
    @Inject(PUSH_SENDER) private readonly push: PushSender,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
  ) {}

  async onRequestCreated(request: Request): Promise<void> {
    await this.safely(request._id, async () => {
      const sender = await this.author(request.fromUserId);
      if (sender === null) return;
      const requestId = request._id.toHexString();
      const eventId = randomUUID();
      this.emitter.emitToUser(
        request.toUserId.toHexString(),
        'request.incoming',
        {
          requestId,
          expiresAt: request.expiresAt.toISOString(),
          from: toPublicUserDto(sender),
          distanceM: request.distanceM,
          platform: request.platform,
          fromCartValueInr: request.fromCartValueInr,
          fromGapInr: request.fromGapInr,
          groupId: request.groupId?.toHexString() ?? null,
        },
        eventId,
      );
      // ADR 0033: there are no modes, so "order together" is the only incoming copy.
      const body = copy.notif_request_incoming_together_body(sender.name, request.platform);
      await this.sendPush({
        userId: request.toUserId,
        type: 'request_incoming',
        route: `/requests/incoming/${requestId}`,
        eventId,
        body,
        highPriority: true,
        ttlSeconds: INCOMING_TTL_S,
        tag: `request:${requestId}`,
        data: { requestId, expiresAt: request.expiresAt.toISOString() },
      });
    });
  }

  async onRequestResolved(request: Request): Promise<void> {
    await this.safely(request._id, async () => {
      const receiver = await this.author(request.toUserId);
      const eventId = this.emitUpdated(request, receiver, request.fromUserId);
      if (request.status === 'cancelled' || request.status === 'expired') {
        this.emitUpdated(request, await this.author(request.fromUserId), request.toUserId);
      }
      if (request.status === 'declined' || request.status === 'expired') {
        // Hidden for the rest of the sender's search (SPEC §13); the sender only learns "couldn't take it".
        this.fanout.removePersonFor(
          request.fromUserId.toHexString(),
          request.toIntentId.toHexString(),
        );
        await this.sendPush({
          userId: request.fromUserId,
          type: request.status === 'declined' ? 'request_declined' : 'request_expired',
          route: '/nearby',
          eventId,
          body: copy.notif_request_declined_body(receiver?.name),
          ttlSeconds: UPDATE_TTL_S,
          tag: `request:${request._id.toHexString()}`,
          data: { requestId: request._id.toHexString() },
        });
      }
    });
  }

  /**
   * Accept, or an immediate join into a hostless group (ADR 0033 #5): `request.updated` accepted to
   * both sides. The push goes to whoever did not act: the sender after an accept, the targeted
   * member after an immediate join (the requester already has the 201).
   */
  async onRequestAccepted(outcome: AcceptOutcome): Promise<void> {
    const { request, group } = outcome;
    await this.safely(request._id, async () => {
      const [sender, receiver] = await Promise.all([
        this.author(request.fromUserId),
        this.author(request.toUserId),
      ]);
      const groupId = group._id.toHexString();
      const toSender = this.emitUpdated(request, receiver, request.fromUserId, groupId);
      const toReceiver = this.emitUpdated(request, sender, request.toUserId, groupId);
      const joined = request.joinedImmediately === true;
      await this.sendPush({
        userId: joined ? request.toUserId : request.fromUserId,
        type: 'request_accepted',
        route: `/match/${groupId}`,
        eventId: joined ? toReceiver : toSender,
        body: copy.notif_request_accepted_body(joined ? sender?.name : receiver?.name),
        ttlSeconds: UPDATE_TTL_S,
        tag: `request:${request._id.toHexString()}`,
        data: { requestId: request._id.toHexString(), groupId },
      });
    });
    for (const intent of outcome.endedIntents) {
      await this.safely(intent._id, () => this.fanout.onIntentMatched(intent));
    }
    if (outcome.endedIntents.length === 0) {
      await this.safely(group._id, () => this.fanout.onGroupChanged(group._id));
    }
    for (const cancelled of outcome.cancelled) await this.onRequestResolved(cancelled);
  }

  /** `request.updated` to one side; `counterpart` is the other side. Never a decline reason. */
  private emitUpdated(
    request: Request,
    counterpart: NearbyAuthor | null,
    toUserId: Types.ObjectId,
    groupId?: string,
  ): string {
    return this.emitter.emitToUser(toUserId.toHexString(), 'request.updated', {
      requestId: request._id.toHexString(),
      status: request.status,
      ...(request.cancelReason != null
        ? { cancelReason: publicCancelReason(request.cancelReason) }
        : {}),
      ...(groupId !== undefined ? { groupId } : {}),
      counterpart: {
        id: counterpart?._id.toHexString() ?? '',
        name: counterpart?.name ?? 'Someone',
      },
    });
  }

  private async sendPush(
    message: Omit<PushMessage, 'category' | 'channelId' | 'title' | 'data'> & {
      data: Record<string, string>;
    },
  ): Promise<void> {
    await this.push.send({
      ...message,
      category: 'requests',
      channelId: 'requests',
      title: PUSH_TITLE,
      data: { v: '1', ...message.data },
    });
  }

  private author(userId: Types.ObjectId): Promise<NearbyAuthor | null> {
    return this.users.findById(userId, AUTHOR_PROJECTION).lean<NearbyAuthor>().exec();
  }

  private async safely(id: Types.ObjectId, work: () => Promise<void>): Promise<void> {
    try {
      await work();
    } catch (error: unknown) {
      this.logger.warn({ id: id.toHexString(), err: String(error) }, 'request event failed');
    }
  }
}
