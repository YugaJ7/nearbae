import { Inject, Injectable, Logger, type OnModuleDestroy, Optional } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model, Types } from 'mongoose';

import type { IntentEventsPort } from '../intents/intent-events.port';
import type { Intent } from '../intents/intent.schema';
import { toNearbyPersonDto, type NearbyAuthor } from '../nearby/nearby.mapper';
import { NearbyEntriesService } from '../nearby/visibility/nearby-entries.service';
import { NearbyVisibilityService } from '../nearby/visibility/nearby-visibility.service';
import { USER_MODEL, type User } from '../users/user.schema';
import { HANDSHAKE_CLOCK, type Clock } from './auth/socket-handshake';
import { SocketConnectionRegistry } from './auth/socket-connection-registry';
import { RealtimeEmitter } from './realtime-emitter';
import type { IntentUpdatedPayload, NearbyChangedPayload } from './realtime.types';

export const NEARBY_COALESCE_MS = 2_000;
export const NEARBY_RATE_LIMIT_PER_MIN = 30;
export const NEARBY_RATE_WINDOW_MS = 60_000;
export const NEARBY_RESYNC_SUPPRESSION_MS = 10_000;

interface ViewerRateState {
  windowStart: number;
  count: number;
  suppressedUntil: number;
}

/**
 * Fans out intent lifecycle changes to connected nearby viewers (`nearby.changed`) and the
 * intent owner (`intent.updated`). Coalesces per `(viewer, intent)` over 2 s and caps each viewer
 * at 30 `nearby.changed` events per fixed 1-minute window before sending one `resync` + 10 s suppression.
 */
/** Rate-state entries kept before idle viewers are pruned. */
export const RATE_STATE_PRUNE_AT = 10_000;

@Injectable()
export class NearbyFanout implements IntentEventsPort, OnModuleDestroy {
  private readonly logger = new Logger(NearbyFanout.name);
  private readonly pending = new Map<string, NearbyChangedPayload>();
  private readonly timers = new Map<string, ReturnType<typeof setTimeout>>();
  // Fixed one-minute window per viewer (resets after 60 s or after the 10 s resync suppression).
  private readonly rateState = new Map<string, ViewerRateState>();

  constructor(
    private readonly emitter: RealtimeEmitter,
    private readonly visibility: NearbyVisibilityService,
    private readonly registry: SocketConnectionRegistry,
    private readonly entries: NearbyEntriesService,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @Optional() @Inject(HANDSHAKE_CLOCK) private readonly now: Clock = () => Date.now(),
  ) {}

  onModuleDestroy(): void {
    for (const timer of this.timers.values()) {
      clearTimeout(timer);
    }
    this.timers.clear();
    this.pending.clear();
  }

  async onIntentCreated(intent: Intent): Promise<void> {
    await this.fanOutNearbyPerson(intent, 'added');
  }

  /**
   * `previous` is the intent before the edit. Viewers who could see it but no longer qualify
   * (smaller radius, moved away, …) get `removed` so they never keep a stale person.
   */
  async onIntentUpdated(intent: Intent, previous?: Intent): Promise<void> {
    if (intent.groupId != null) {
      await this.fanOutGroup(intent.groupId, previous !== undefined ? [previous] : []);
      return;
    }
    const stillVisibleTo = await this.fanOutNearbyPerson(intent, 'updated');
    if (previous !== undefined && stillVisibleTo !== null) {
      await this.fanOutNearbyRemoval(previous, stillVisibleTo);
    }
  }

  async onIntentRenewed(intent: Intent): Promise<void> {
    await this.fanOutNearbyPerson(intent, 'updated');
    this.emitOwnerIntentUpdated(intent, 'renewed', 'active');
  }

  async onIntentStopped(intent: Intent): Promise<void> {
    await this.fanOutNearbyRemoval(intent);
    if (intent.groupId != null) await this.fanOutGroup(intent.groupId);
    this.emitOwnerIntentUpdated(intent, 'cancelled', 'cancelled');
  }

  /**
   * An open group changed (match, join, member edit; ADR 0033 #4): its viewers get ONE group entry
   * keyed by the group's anchor intent, and `removed` for every other member intent.
   */
  async onGroupChanged(groupId: Types.ObjectId): Promise<void> {
    await this.fanOutGroup(groupId);
  }

  /** `eventId` lets the matching FCM push share the socket event's id (realtime-events §5.4). */
  onIntentExpiring(intent: Intent, minutesLeft: number, eventId?: string): void {
    this.emitOwnerIntentUpdated(intent, 'expiring', 'active', minutesLeft, eventId);
  }

  /** The intent joined a group (ADR 0032): viewers drop it and the owner's live strip ends. */
  async onIntentMatched(intent: Intent): Promise<void> {
    await this.fanOutNearbyRemoval(intent);
    this.emitOwnerIntentUpdated(intent, 'matched', 'matched');
  }

  /** Hides one author from one viewer (a request from the viewer was declined or expired). */
  removePersonFor(viewerUserId: string, authorIntentId: string): void {
    this.enqueueNearby(viewerUserId, authorIntentId, { op: 'removed', intentId: authorIntentId });
  }

  /** The author was hidden by moderation: the intent stays live, but viewers drop it. */
  async onAuthorHidden(intent: Intent): Promise<void> {
    await this.fanOutNearbyRemoval(intent);
    if (intent.groupId != null) await this.fanOutGroup(intent.groupId);
  }

  /** Who `userId` may see changed (block, unblock): the app refetches its nearby list. */
  resync(userId: string): void {
    this.emitter.emitToUser(userId, 'nearby.changed', { op: 'resync' });
  }

  async onIntentExpired(intent: Intent, eventId?: string): Promise<void> {
    await this.fanOutNearbyRemoval(intent);
    if (intent.groupId != null) await this.fanOutGroup(intent.groupId);
    this.emitOwnerIntentUpdated(intent, 'expired', 'expired', undefined, eventId);
  }

  /** Returns every viewer id that can see `intent` now, or null when the lookup failed. */
  private async fanOutNearbyPerson(
    intent: Intent,
    op: 'added' | 'updated',
  ): Promise<ReadonlySet<string> | null> {
    if (intent.groupId != null) {
      await this.fanOutGroup(intent.groupId);
      return null;
    }
    try {
      const viewers = await this.visibility.viewersOf(intent, new Date(this.now()));
      const viewerIds = new Set(viewers.map((match) => match.viewerIntent.userId.toHexString()));
      const liveViewers = viewers.filter((match) =>
        this.registry.isConnected(match.viewerIntent.userId.toHexString()),
      );
      if (liveViewers.length === 0) {
        return viewerIds;
      }

      const author = await this.users
        .findById(intent.userId, { name: 1, avatar: 1, stats: 1 })
        .lean<NearbyAuthor>()
        .exec();
      if (author === null) {
        return viewerIds;
      }

      const intentId = intent._id.toHexString();
      for (const match of liveViewers) {
        const viewerId = match.viewerIntent.userId.toHexString();
        const person = toNearbyPersonDto(
          { intent, distanceM: match.distanceM },
          author,
          match.viewerIntent.freeDeliveryGapInr,
        );
        this.enqueueNearby(viewerId, intentId, { op, intentId, person });
      }
      return viewerIds;
    } catch (error: unknown) {
      this.logger.warn(
        {
          intentId: intent._id.toHexString(),
          op,
          error: error instanceof Error ? error.message : 'unknown',
        },
        'Failed nearby fan-out',
      );
      return null;
    }
  }

  /**
   * Group entry to its audience, `removed` for member intents (and `extra` snapshots, e.g. a
   * member's pre-edit position) to every viewer for whom that intent is not the group's anchor.
   */
  private async fanOutGroup(groupId: Types.ObjectId, extra: readonly Intent[] = []): Promise<void> {
    try {
      const now = new Date(this.now());
      const audience = await this.entries.audienceOf(groupId, now);
      const sources = [...(audience?.memberIntents ?? []), ...extra];
      for (const source of sources) {
        const sourceId = source._id.toHexString();
        const viewers = await this.visibility.viewersOf(source, now, { forRemoval: true });
        for (const match of viewers) {
          const viewerId = match.viewerIntent.userId.toHexString();
          if (audience?.viewers.get(viewerId)?.person.intentId === sourceId) continue;
          if (this.registry.isConnected(viewerId)) {
            this.enqueueNearby(viewerId, sourceId, { op: 'removed', intentId: sourceId });
          }
        }
      }
      for (const [viewerId, { person }] of audience?.viewers ?? []) {
        if (!this.registry.isConnected(viewerId)) continue;
        this.enqueueNearby(viewerId, person.intentId, {
          op: 'updated',
          intentId: person.intentId,
          person,
        });
      }
    } catch (error: unknown) {
      this.logger.warn(
        {
          groupId: groupId.toHexString(),
          error: error instanceof Error ? error.message : 'unknown',
        },
        'Failed group fan-out',
      );
    }
  }

  /** Sends `removed` to everyone who could see `snapshot`, except viewers in `keep`. */
  private async fanOutNearbyRemoval(
    snapshot: Intent,
    keep: ReadonlySet<string> = new Set<string>(),
  ): Promise<void> {
    try {
      const viewers = await this.visibility.viewersOf(snapshot, new Date(this.now()), {
        forRemoval: true,
      });
      const intentId = snapshot._id.toHexString();
      for (const match of viewers) {
        const viewerId = match.viewerIntent.userId.toHexString();
        if (keep.has(viewerId) || !this.registry.isConnected(viewerId)) {
          continue;
        }
        this.enqueueNearby(viewerId, intentId, { op: 'removed', intentId });
      }
    } catch (error: unknown) {
      this.logger.warn(
        {
          intentId: snapshot._id.toHexString(),
          op: 'removed',
          error: error instanceof Error ? error.message : 'unknown',
        },
        'Failed nearby removal fan-out',
      );
    }
  }

  private emitOwnerIntentUpdated(
    intent: Intent,
    op: IntentUpdatedPayload['op'],
    status: IntentUpdatedPayload['status'],
    minutesLeft?: number,
    eventId?: string,
  ): void {
    const payload: IntentUpdatedPayload = {
      op,
      intentId: intent._id.toHexString(),
      status,
      expiresAt: intent.expiresAt.toISOString(),
      ...(minutesLeft !== undefined ? { minutesLeft } : {}),
    };
    this.emitter.emitToUser(intent.userId.toHexString(), 'intent.updated', payload, eventId);
  }

  /**
   * Leading-edge coalescing: the first change for a (viewer, intent) pair is sent at once (so two
   * people see each other within 2 s, SPEC §20 row 4); later changes inside the 2 s window are
   * merged and only the last one is sent when the window ends (realtime-events §3).
   */
  private enqueueNearby(viewerId: string, intentId: string, payload: NearbyChangedPayload): void {
    const key = `${viewerId}:${intentId}`;
    this.pending.set(key, payload);
    if (this.timers.has(key)) {
      return;
    }
    this.flushKey(key, viewerId);
    const timer = setTimeout(() => {
      this.timers.delete(key);
      if (this.pending.has(key)) {
        this.flushKey(key, viewerId);
      }
    }, NEARBY_COALESCE_MS);
    timer.unref();
    this.timers.set(key, timer);
  }

  private flushKey(key: string, viewerId: string): void {
    this.timers.delete(key);
    const payload = this.pending.get(key);
    this.pending.delete(key);
    if (payload === undefined || !this.registry.isConnected(viewerId)) {
      return;
    }

    const now = this.now();
    let state = this.rateState.get(viewerId);
    if (state === undefined) {
      this.pruneRateState(now);
      state = { windowStart: now, count: 0, suppressedUntil: 0 };
      this.rateState.set(viewerId, state);
    }

    if (now < state.suppressedUntil) {
      return;
    }

    if (now - state.windowStart >= NEARBY_RATE_WINDOW_MS) {
      state.windowStart = now;
      state.count = 0;
      state.suppressedUntil = 0;
    }

    if (state.count >= NEARBY_RATE_LIMIT_PER_MIN) {
      this.emitter.emitToUser(viewerId, 'nearby.changed', { op: 'resync' });
      state.suppressedUntil = now + NEARBY_RESYNC_SUPPRESSION_MS;
      state.windowStart = state.suppressedUntil;
      state.count = 0;
      return;
    }

    state.count += 1;
    this.emitter.emitToUser(viewerId, 'nearby.changed', payload);
  }

  /** Drops idle viewers once the map grows past {@link RATE_STATE_PRUNE_AT} (bounded memory). */
  private pruneRateState(now: number): void {
    if (this.rateState.size < RATE_STATE_PRUNE_AT) {
      return;
    }
    for (const [viewerId, state] of this.rateState) {
      if (now - state.windowStart >= NEARBY_RATE_WINDOW_MS && now >= state.suppressedUntil) {
        this.rateState.delete(viewerId);
      }
    }
  }
}
