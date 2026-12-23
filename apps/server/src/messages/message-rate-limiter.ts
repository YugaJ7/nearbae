import { HttpStatus, Injectable, type OnModuleDestroy } from '@nestjs/common';

import { AppException } from '../common/errors/app-exception';

/** ADR 0034 #12: max 20 chat messages per 60 s per user. */
export const MESSAGE_RATE_LIMIT = 20;
export const MESSAGE_RATE_WINDOW_MS = 60_000;
export const MESSAGE_RATE_PRUNE_INTERVAL_MS = 60_000;
export const MESSAGE_RATE_MAX_TRACKED_USERS = 50_000;

/**
 * In-memory sliding-window rate limiter for group chat sends (20 messages / 60 s per user).
 * Throws 429 `RATE_LIMITED` when exceeded. Periodically prunes expired entries using an unreffed
 * interval so it never blocks process shutdown.
 */
@Injectable()
export class MessageRateLimiter implements OnModuleDestroy {
  private readonly sends = new Map<string, number[]>();
  private readonly pruneTimer: NodeJS.Timeout;

  constructor() {
    this.pruneTimer = setInterval(() => {
      this.prune();
    }, MESSAGE_RATE_PRUNE_INTERVAL_MS);
    this.pruneTimer.unref();
  }

  onModuleDestroy(): void {
    clearInterval(this.pruneTimer);
  }

  /**
   * Checks and reserves one message slot for `userId`. Throws `RATE_LIMITED` (429) if the user has
   * already sent {@link MESSAGE_RATE_LIMIT} messages in the last {@link MESSAGE_RATE_WINDOW_MS}.
   * Call the returned `release` callback if the write did not create a new message (e.g. duplicate
   * `clientMessageId` or transient failure).
   */
  reserve(userId: string, now: Date = new Date()): () => void {
    const nowMs = now.getTime();
    const recent = this.recentFor(userId, nowMs);
    const oldest = recent[0];
    if (recent.length >= MESSAGE_RATE_LIMIT && oldest !== undefined) {
      const waitMs = Math.max(1, oldest + MESSAGE_RATE_WINDOW_MS - nowMs);
      throw new AppException(
        'RATE_LIMITED',
        'Too many messages, try again later',
        HttpStatus.TOO_MANY_REQUESTS,
        { retryAfterS: Math.ceil(waitMs / 1000) },
      );
    }

    this.sends.delete(userId);
    this.sends.set(userId, [...recent, nowMs]);
    if (this.sends.size > MESSAGE_RATE_MAX_TRACKED_USERS) {
      const firstKey = this.sends.keys().next();
      if (firstKey.done !== true) this.sends.delete(firstKey.value);
    }

    let released = false;
    return () => {
      if (released) return;
      released = true;
      const list = this.sends.get(userId);
      if (list === undefined) return;
      const idx = list.indexOf(nowMs);
      if (idx === -1) return;
      const next = [...list.slice(0, idx), ...list.slice(idx + 1)];
      if (next.length === 0) this.sends.delete(userId);
      else this.sends.set(userId, next);
    };
  }

  /** Removes expired timestamps and empty user buckets. */
  prune(now: Date = new Date()): void {
    const nowMs = now.getTime();
    for (const [userId, timestamps] of this.sends.entries()) {
      const active = timestamps.filter((t) => nowMs - t < MESSAGE_RATE_WINDOW_MS);
      if (active.length === 0) this.sends.delete(userId);
      else if (active.length !== timestamps.length) this.sends.set(userId, active);
    }
  }

  private recentFor(userId: string, nowMs: number): number[] {
    const all = this.sends.get(userId) ?? [];
    return all.filter((t) => nowMs - t < MESSAGE_RATE_WINDOW_MS);
  }
}
