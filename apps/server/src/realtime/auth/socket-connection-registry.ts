import { Injectable } from '@nestjs/common';

/** At most 3 live sockets per user (realtime-events §2.2 step 4). */
export const MAX_SOCKETS_PER_USER = 3;

/**
 * In-memory map of live sockets per user (one Render instance, realtime-events §2.6). `add` returns
 * the oldest socket ids that must be disconnected with `session.revoked {reason: replaced}`.
 */
@Injectable()
export class SocketConnectionRegistry {
  private readonly byUser = new Map<string, string[]>();

  add(userId: string, socketId: string): string[] {
    const current = (this.byUser.get(userId) ?? []).filter((id) => id !== socketId);
    const next = [...current, socketId];
    const overflow = Math.max(0, next.length - MAX_SOCKETS_PER_USER);
    const evicted = next.slice(0, overflow);
    this.byUser.set(userId, next.slice(overflow));
    return evicted;
  }

  remove(userId: string, socketId: string): void {
    const remaining = (this.byUser.get(userId) ?? []).filter((id) => id !== socketId);
    if (remaining.length === 0) {
      this.byUser.delete(userId);
    } else {
      this.byUser.set(userId, remaining);
    }
  }

  /** "Has a live socket" (realtime-events §2.5): used to decide FCM fallback. */
  isConnected(userId: string): boolean {
    return (this.byUser.get(userId)?.length ?? 0) > 0;
  }

  socketsOf(userId: string): readonly string[] {
    return this.byUser.get(userId) ?? [];
  }
}
