import type { NearbyPersonDto } from '../nearby/nearby.mapper';

export type RealtimeEventName = 'nearby.changed' | 'intent.updated' | 'session.revoked';

export interface RtEnvelope<T> {
  readonly eventId: string;
  readonly v: 1;
  readonly sentAt: string;
  readonly data: T;
}

export type NearbyOp = 'added' | 'updated' | 'removed' | 'resync';

export type NearbyChangedPayload =
  | {
      readonly op: 'added' | 'updated';
      readonly intentId: string;
      readonly person: NearbyPersonDto;
    }
  | {
      readonly op: 'removed';
      readonly intentId: string;
    }
  | {
      readonly op: 'resync';
    };

export type IntentUpdatedOp = 'renewed' | 'expiring' | 'expired' | 'matched' | 'cancelled';
export type IntentUpdatedStatus = 'active' | 'matched' | 'cancelled' | 'expired';

export interface IntentUpdatedPayload {
  readonly op: IntentUpdatedOp;
  readonly intentId: string;
  readonly status: IntentUpdatedStatus;
  readonly expiresAt: string;
  readonly groupId?: string;
  readonly minutesLeft?: number;
}

export type SessionRevokedReason = 'token_expired' | 'suspended' | 'deleted' | 'replaced';

export interface SessionRevokedPayload {
  readonly reason: SessionRevokedReason;
}

export interface SocketAuthData {
  readonly userId: string;
  readonly tokenExpiresAt?: Date;
  /** `users.activeGroupId` hex at handshake: the socket joins `group:{id}` (ADR 0034 #14). */
  readonly activeGroupId?: string | null;
}

export function groupRoom(groupId: string): string {
  return `group:${groupId}`;
}

export function userRoom(userId: string): string {
  return `user:${userId}`;
}
