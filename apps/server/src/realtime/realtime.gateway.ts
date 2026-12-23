import { Inject, Logger, type OnModuleDestroy, Optional } from '@nestjs/common';
import {
  type OnGatewayConnection,
  type OnGatewayDisconnect,
  type OnGatewayInit,
  WebSocketGateway,
} from '@nestjs/websockets';
import type { ExtendedError, Namespace, Socket } from 'socket.io';

import {
  clientIpFrom,
  HANDSHAKE_CLOCK,
  SocketAuthError,
  SocketHandshakeAuthenticator,
  type Clock,
} from './auth/socket-handshake';
import { SocketConnectionRegistry } from './auth/socket-connection-registry';
import { RealtimeEmitter } from './realtime-emitter';
import { groupRoom, userRoom, type SocketAuthData } from './realtime.types';

const MAX_TIMEOUT_MS = 2_147_483_647;
const CUSTOM_EVENT_LOG_INTERVAL_MS = 10_000;

interface SocketDataContainer {
  auth?: SocketAuthData;
}

/**
 * Socket.IO gateway for namespace `/v1` (server → client only).
 * Authenticates handshakes, enforces 3-socket limit, schedules token-expiry revocation,
 * and drops any client-emitted custom events.
 */
@WebSocketGateway({
  namespace: '/v1',
  transports: ['websocket'],
  perMessageDeflate: false,
  maxHttpBufferSize: 16 * 1024,
  pingInterval: 25_000,
  pingTimeout: 20_000,
})
export class RealtimeGateway
  implements OnGatewayInit<Namespace>, OnGatewayConnection, OnGatewayDisconnect, OnModuleDestroy
{
  private readonly logger = new Logger(RealtimeGateway.name);
  private readonly expiryTimers = new Map<string, ReturnType<typeof setTimeout>>();
  private readonly lastCustomEventLog = new Map<string, number>();
  private namespace: Namespace | null = null;

  constructor(
    private readonly authenticator: SocketHandshakeAuthenticator,
    private readonly registry: SocketConnectionRegistry,
    private readonly emitter: RealtimeEmitter,
    @Optional() @Inject(HANDSHAKE_CLOCK) private readonly now: Clock = () => Date.now(),
  ) {}

  afterInit(server: Namespace): void {
    this.namespace = server;
    this.emitter.setServer(server);
    server.use((socket, next) => {
      void this.authenticateSocket(socket, next);
    });
  }

  handleConnection(client: Socket): void {
    const auth = (client.data as SocketDataContainer).auth;
    if (auth === undefined) {
      client.disconnect(true);
      return;
    }

    void client.join(userRoom(auth.userId));
    if (auth.activeGroupId != null) void client.join(groupRoom(auth.activeGroupId));
    const evicted = this.registry.add(auth.userId, client.id);
    for (const evictedId of evicted) {
      const oldSocket = this.namespace?.sockets.get(evictedId);
      if (oldSocket !== undefined) {
        this.emitter.emitToSocket(oldSocket, 'session.revoked', { reason: 'replaced' });
        oldSocket.disconnect(true);
      }
    }

    if (auth.tokenExpiresAt !== undefined) {
      const rawDelay = auth.tokenExpiresAt.getTime() - this.now();
      const delay = Math.min(Math.max(0, rawDelay), MAX_TIMEOUT_MS);
      const timer = setTimeout(() => {
        this.expiryTimers.delete(client.id);
        this.emitter.emitToSocket(client, 'session.revoked', { reason: 'token_expired' });
        client.disconnect(true);
      }, delay);
      this.expiryTimers.set(client.id, timer);
    }

    client.onAny((eventName: string) => {
      const current = this.now();
      const last = this.lastCustomEventLog.get(client.id);
      if (last === undefined || current - last >= CUSTOM_EVENT_LOG_INTERVAL_MS) {
        this.lastCustomEventLog.set(client.id, current);
        this.logger.warn(
          { socketId: client.id, eventName: eventName.slice(0, 64) },
          'Dropped client socket event',
        );
      }
    });
  }

  handleDisconnect(client: Socket): void {
    const timer = this.expiryTimers.get(client.id);
    if (timer !== undefined) {
      clearTimeout(timer);
      this.expiryTimers.delete(client.id);
    }
    this.lastCustomEventLog.delete(client.id);

    const auth = (client.data as SocketDataContainer).auth;
    if (auth !== undefined) {
      this.registry.remove(auth.userId, client.id);
    }
  }

  onModuleDestroy(): void {
    for (const timer of this.expiryTimers.values()) {
      clearTimeout(timer);
    }
    this.expiryTimers.clear();
  }

  private async authenticateSocket(
    socket: Socket,
    next: (err?: ExtendedError) => void,
  ): Promise<void> {
    try {
      const ip = clientIpFrom(socket.handshake.headers, socket.handshake.address);
      const identity = await this.authenticator.authenticate({
        ip,
        auth: socket.handshake.auth,
      });
      (socket.data as SocketDataContainer).auth = {
        userId: identity.userId,
        tokenExpiresAt: identity.tokenExpiresAt,
        activeGroupId: identity.activeGroupId,
      };
      next();
    } catch (error: unknown) {
      if (error instanceof SocketAuthError) {
        const err = new Error(error.code) as ExtendedError;
        err.data = { code: error.code, message: error.message };
        next(err);
        return;
      }
      const err = new Error('SERVICE_UNAVAILABLE') as ExtendedError;
      err.data = { code: 'SERVICE_UNAVAILABLE', message: 'SERVICE_UNAVAILABLE' };
      next(err);
    }
  }
}
