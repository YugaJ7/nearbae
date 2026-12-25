import { Injectable, Logger } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import type { Namespace, Socket } from 'socket.io';

import {
  groupRoom,
  userRoom,
  type RtEnvelope,
  type SessionRevokedPayload,
  type SessionRevokedReason,
} from './realtime.types';

/**
 * Stateless Socket.IO event emitter for the `/v1` namespace.
 * Wraps every payload in the canonical `RtEnvelope` and logs metadata only (never payload bodies).
 */
@Injectable()
export class RealtimeEmitter {
  private readonly logger = new Logger(RealtimeEmitter.name);
  private namespace: Namespace | null = null;

  setServer(namespace: Namespace): void {
    this.namespace = namespace;
  }

  /**
   * Emits to every socket of `userId`. Pass `eventId` to reuse the id of the matching FCM push
   * (realtime-events §5.4 dedupe); returns the id used.
   */
  emitToUser(userId: string, event: string, data: object, eventId: string = randomUUID()): string {
    const room = userRoom(userId);
    const envelope = this.buildEnvelope(data, eventId);
    if (this.namespace === null) {
      this.logger.debug(
        { event, room, eventId: envelope.eventId, recipientCount: 0 },
        'Realtime server not initialized',
      );
      return envelope.eventId;
    }
    const recipientCount = this.namespace.adapter.rooms.get(room)?.size ?? 0;
    this.namespace.to(room).emit(event, envelope);
    this.logger.debug(
      { event, room, eventId: envelope.eventId, recipientCount },
      'Realtime event emitted',
    );
    return envelope.eventId;
  }

  /** Emits to every socket in `group:{groupId}` (active members only, ADR 0034 #14). */
  emitToGroup(
    groupId: string,
    event: string,
    data: object,
    eventId: string = randomUUID(),
  ): string {
    const room = groupRoom(groupId);
    const envelope = this.buildEnvelope(data, eventId);
    if (this.namespace === null) return envelope.eventId;
    const recipientCount = this.namespace.adapter.rooms.get(room)?.size ?? 0;
    this.namespace.to(room).emit(event, envelope);
    this.logger.debug(
      { event, room, eventId: envelope.eventId, recipientCount },
      'Group event emitted',
    );
    return envelope.eventId;
  }

  /** Every socket of `userId` joins `group:{groupId}` (on join, accept, become member). */
  joinGroupRoom(userId: string, groupId: string): void {
    this.namespace?.in(userRoom(userId)).socketsJoin(groupRoom(groupId));
  }

  /** Every socket of `userId` leaves `group:{groupId}` (on leave). */
  leaveGroupRoom(userId: string, groupId: string): void {
    this.namespace?.in(userRoom(userId)).socketsLeave(groupRoom(groupId));
  }

  /** Every socket leaves `group:{groupId}` (on close/delete). */
  closeGroupRoom(groupId: string): void {
    this.namespace?.in(groupRoom(groupId)).socketsLeave(groupRoom(groupId));
  }

  /** Tells every socket of `userId` why its session ended, then disconnects them. */
  revokeSessions(userId: string, reason: SessionRevokedReason): void {
    const payload: SessionRevokedPayload = { reason };
    this.emitToUser(userId, 'session.revoked', payload);
    this.namespace?.in(userRoom(userId)).disconnectSockets(true);
  }

  /** True when `userId` has at least one live socket (message pushes are skipped then). */
  isOnline(userId: string): boolean {
    return (this.namespace?.adapter.rooms.get(userRoom(userId))?.size ?? 0) > 0;
  }

  emitToSocket(socket: Socket, event: string, data: object): void {
    const envelope = this.buildEnvelope(data);
    socket.emit(event, envelope);
    this.logger.debug(
      { event, room: socket.id, eventId: envelope.eventId, recipientCount: 1 },
      'Realtime socket event emitted',
    );
  }

  private buildEnvelope<T extends object>(data: T, eventId: string = randomUUID()): RtEnvelope<T> {
    return {
      // Node built-in crypto.randomUUID() produces UUID v4 (no UUID v7 dependency in package.json).
      eventId,
      v: 1,
      sentAt: new Date().toISOString(),
      data,
    };
  }
}
