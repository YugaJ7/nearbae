import { HttpStatus, Injectable } from '@nestjs/common';

import { AppException } from '../common/errors/app-exception';

/** Minimum gap between two intent location writes by one user (ADR 0031 #13). */
export const LOCATION_WRITE_MIN_GAP_MS = 60_000;
/** Maximum intent location writes (posting or moving) per user per window (ADR 0031 #13). */
export const LOCATION_WRITES_PER_WINDOW = 6;
export const LOCATION_WRITE_WINDOW_MS = 60 * 60_000;
/** Memory bound: oldest users are forgotten first beyond this many. */
export const LOCATION_WRITE_MAX_TRACKED_USERS = 50_000;

/**
 * Anti-trilateration limit (security review, ADR 0031 #13): an attacker who could move their own
 * intent freely could read a victim's rounded distance from several points and pin them to ~10 m.
 * Every write that sets an intent location (create, PATCH with `location`) counts.
 * In-memory: one Render instance in v1; a restart only resets the window.
 */
@Injectable()
export class LocationWriteLimiter {
  private readonly writes = new Map<string, number[]>();

  /** Throws 429 `THROTTLED` (with `retryAfterS`) when `userId` may not set a location now. */
  assertAllowed(userId: string, now: Date): void {
    const nowMs = now.getTime();
    const recent = this.recent(userId, nowMs);
    const first = recent[0];
    const last = recent[recent.length - 1];
    if (first === undefined || last === undefined) return;

    const sinceLast = nowMs - last;
    let waitMs = 0;
    if (sinceLast < LOCATION_WRITE_MIN_GAP_MS) waitMs = LOCATION_WRITE_MIN_GAP_MS - sinceLast;
    if (recent.length >= LOCATION_WRITES_PER_WINDOW) {
      waitMs = Math.max(waitMs, first + LOCATION_WRITE_WINDOW_MS - nowMs);
    }
    if (waitMs > 0) {
      throw new AppException(
        'THROTTLED',
        'Too many location changes, try again later',
        HttpStatus.TOO_MANY_REQUESTS,
        { retryAfterS: Math.ceil(waitMs / 1000) },
      );
    }
  }

  /**
   * Checks and reserves a slot in one synchronous step, so parallel requests cannot all pass the
   * check before any is recorded (code review). Call the returned `release` when the write did
   * not happen.
   */
  reserve(userId: string, now: Date): () => void {
    this.assertAllowed(userId, now);
    const at = now.getTime();
    this.record(userId, now);
    return () => {
      const remaining = (this.writes.get(userId) ?? []).filter((t) => t !== at);
      if (remaining.length === 0) this.writes.delete(userId);
      else this.writes.set(userId, remaining);
    };
  }

  /** Records a location write. Prefer {@link reserve}. */
  record(userId: string, now: Date): void {
    const recent = this.recent(userId, now.getTime());
    this.writes.delete(userId);
    this.writes.set(userId, [...recent, now.getTime()]);
    if (this.writes.size > LOCATION_WRITE_MAX_TRACKED_USERS) {
      const oldest = this.writes.keys().next();
      if (oldest.done !== true) this.writes.delete(oldest.value);
    }
  }

  private recent(userId: string, nowMs: number): number[] {
    const all = this.writes.get(userId) ?? [];
    return all.filter((t) => nowMs - t < LOCATION_WRITE_WINDOW_MS);
  }
}
