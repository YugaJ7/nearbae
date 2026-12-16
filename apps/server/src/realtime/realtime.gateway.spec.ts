import { Logger } from '@nestjs/common';
import type { ExtendedError, Namespace, Socket } from 'socket.io';

import { SocketConnectionRegistry } from './auth/socket-connection-registry';
import { SocketAuthError, type SocketHandshakeAuthenticator } from './auth/socket-handshake';
import type { RealtimeEmitter } from './realtime-emitter';
import { RealtimeGateway } from './realtime.gateway';

function makeMockSocket(id: string, authData?: { userId: string; tokenExpiresAt?: Date }) {
  const anyHandlers: Array<(event: string) => void> = [];
  const join = jest.fn();
  const disconnect = jest.fn();
  const emit = jest.fn();
  const onAny = jest.fn((handler: (event: string) => void) => {
    anyHandlers.push(handler);
  });

  const socket = {
    id,
    data: authData === undefined ? {} : { auth: authData },
    handshake: { headers: {}, address: '127.0.0.1', auth: {} },
    join,
    disconnect,
    emit,
    onAny,
  } as unknown as Socket;

  return {
    socket,
    join,
    disconnect,
    onAny,
    triggerCustomEvent: (name: string) => {
      for (const h of anyHandlers) {
        h(name);
      }
    },
  };
}

function setupGateway() {
  const authenticate = jest.fn();
  const authenticator = { authenticate } as unknown as SocketHandshakeAuthenticator;
  const registry = new SocketConnectionRegistry();
  const setServer = jest.fn();
  const emitToSocket = jest.fn();
  const emitter = { setServer, emitToSocket } as unknown as RealtimeEmitter;

  const sockets = new Map<string, Socket>();
  let middleware: ((socket: Socket, next: (err?: ExtendedError) => void) => void) | undefined;
  const namespace = {
    sockets,
    use: jest.fn((fn: (socket: Socket, next: (err?: ExtendedError) => void) => void) => {
      middleware = fn;
    }),
  } as unknown as Namespace;

  const gateway = new RealtimeGateway(authenticator, registry, emitter, () => Date.now());
  gateway.afterInit(namespace);

  return {
    gateway,
    authenticate,
    registry,
    setServer,
    emitToSocket,
    sockets,
    runMiddleware: (socket: Socket) =>
      new Promise<ExtendedError | undefined>((resolve) => {
        middleware?.(socket, (err) => {
          resolve(err);
        });
      }),
  };
}

describe('RealtimeGateway', () => {
  beforeEach(() => {
    jest.useFakeTimers();
    jest.setSystemTime(new Date('2026-12-14T10:00:00.000Z'));
  });

  afterEach(() => {
    jest.useRealTimers();
    jest.restoreAllMocks();
  });

  it('registers middleware and sets server on emitter in afterInit', () => {
    const { setServer } = setupGateway();
    expect(setServer).toHaveBeenCalledTimes(1);
  });

  it('stores authenticated identity on socket.data in handshake middleware', async () => {
    const { authenticate, runMiddleware } = setupGateway();
    const exp = new Date('2026-12-14T11:00:00.000Z');
    authenticate.mockResolvedValue({ userId: 'u1', tokenExpiresAt: exp });
    const { socket } = makeMockSocket('s1');

    const err = await runMiddleware(socket);
    expect(err).toBeUndefined();
    expect((socket.data as { auth: unknown }).auth).toEqual({ userId: 'u1', tokenExpiresAt: exp });
  });

  it('passes err.data.code on SocketAuthError in handshake middleware', async () => {
    const { authenticate, runMiddleware } = setupGateway();
    authenticate.mockRejectedValue(new SocketAuthError('UNAUTHENTICATED'));
    const { socket } = makeMockSocket('s1');

    const err = await runMiddleware(socket);
    expect(err).toBeInstanceOf(Error);
    expect(err?.message).toBe('UNAUTHENTICATED');
    expect(err?.data).toEqual({ code: 'UNAUTHENTICATED', message: 'UNAUTHENTICATED' });
  });

  it('joins user:{id} on connection and registers socket', () => {
    const { gateway, registry } = setupGateway();
    const { socket, join } = makeMockSocket('s1', { userId: 'u1' });

    gateway.handleConnection(socket);

    expect(join).toHaveBeenCalledWith('user:u1');
    expect(registry.isConnected('u1')).toBe(true);
    expect(registry.socketsOf('u1')).toEqual(['s1']);
  });

  it('evicts oldest socket on 4th connection with session.revoked {reason: replaced}', () => {
    const { gateway, emitToSocket, sockets } = setupGateway();
    const s1 = makeMockSocket('s1', { userId: 'u1' });
    const s2 = makeMockSocket('s2', { userId: 'u1' });
    const s3 = makeMockSocket('s3', { userId: 'u1' });
    const s4 = makeMockSocket('s4', { userId: 'u1' });

    for (const item of [s1, s2, s3, s4]) {
      sockets.set(item.socket.id, item.socket);
      gateway.handleConnection(item.socket);
    }

    expect(emitToSocket).toHaveBeenCalledWith(s1.socket, 'session.revoked', { reason: 'replaced' });
    expect(s1.disconnect).toHaveBeenCalledWith(true);
    expect(s2.disconnect).not.toHaveBeenCalled();
  });

  it('emits session.revoked {reason: token_expired} and disconnects when token expires', () => {
    const { gateway, emitToSocket } = setupGateway();
    const exp = new Date(Date.now() + 5_000);
    const { socket, disconnect } = makeMockSocket('s1', { userId: 'u1', tokenExpiresAt: exp });

    gateway.handleConnection(socket);

    jest.advanceTimersByTime(4_999);
    expect(emitToSocket).not.toHaveBeenCalled();

    jest.advanceTimersByTime(1);
    expect(emitToSocket).toHaveBeenCalledWith(socket, 'session.revoked', {
      reason: 'token_expired',
    });
    expect(disconnect).toHaveBeenCalledWith(true);
  });

  it('clears expiry timer and unregisters socket on disconnect', () => {
    const { gateway, registry, emitToSocket } = setupGateway();
    const exp = new Date(Date.now() + 5_000);
    const { socket } = makeMockSocket('s1', { userId: 'u1', tokenExpiresAt: exp });

    gateway.handleConnection(socket);
    gateway.handleDisconnect(socket);

    expect(registry.isConnected('u1')).toBe(false);
    jest.advanceTimersByTime(10_000);
    expect(emitToSocket).not.toHaveBeenCalled();
  });

  it('drops custom client events without throwing and rate-limits warning logs', () => {
    const warnSpy = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => {});
    const { gateway } = setupGateway();
    const { socket, triggerCustomEvent } = makeMockSocket('s1', { userId: 'u1' });

    gateway.handleConnection(socket);

    expect(() => {
      triggerCustomEvent('join_room');
      triggerCustomEvent('spam_event');
    }).not.toThrow();

    expect(warnSpy).toHaveBeenCalledTimes(1);
    expect(warnSpy).toHaveBeenCalledWith(
      { socketId: 's1', eventName: 'join_room' },
      'Dropped client socket event',
    );

    jest.advanceTimersByTime(10_000);
    triggerCustomEvent('later_event');
    expect(warnSpy).toHaveBeenCalledTimes(2);
  });
});
