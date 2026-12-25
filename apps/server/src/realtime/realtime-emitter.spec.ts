import { Logger } from '@nestjs/common';
import type { Namespace, Socket } from 'socket.io';

import { RealtimeEmitter } from './realtime-emitter';

describe('RealtimeEmitter', () => {
  afterEach(() => {
    jest.restoreAllMocks();
  });

  function makeNamespace(roomSizes: Record<string, number> = {}): {
    namespace: Namespace;
    emit: jest.Mock;
    to: jest.Mock;
  } {
    const emit = jest.fn();
    const to = jest.fn().mockReturnValue({ emit });
    const rooms = new Map<string, Set<string>>();
    for (const [room, size] of Object.entries(roomSizes)) {
      rooms.set(room, new Set(Array.from({ length: size }, (_, i) => `sock-${i}`)));
    }
    const namespace = {
      to,
      adapter: { rooms },
    } as unknown as Namespace;
    return { namespace, emit, to };
  }

  it('emits an envelope { eventId, v: 1, sentAt, data } to user:{id}', () => {
    const emitter = new RealtimeEmitter();
    const { namespace, to, emit } = makeNamespace({ 'user:u1': 2 });
    emitter.setServer(namespace);

    const payload = { op: 'renewed', intentId: 'i1' };
    emitter.emitToUser('u1', 'intent.updated', payload);

    expect(to).toHaveBeenCalledWith('user:u1');
    expect(emit).toHaveBeenCalledTimes(1);
    const [eventName, envelope] = emit.mock.calls[0] as [string, Record<string, unknown>];
    expect(eventName).toBe('intent.updated');
    expect(typeof envelope.eventId).toBe('string');
    expect((envelope.eventId as string).length).toBeGreaterThan(0);
    expect(envelope.v).toBe(1);
    expect(typeof envelope.sentAt).toBe('string');
    expect(Number.isNaN(Date.parse(envelope.sentAt as string))).toBe(false);
    expect(envelope.data).toEqual(payload);
  });

  it('logs debug metadata only and never logs the data payload', () => {
    const debugSpy = jest.spyOn(Logger.prototype, 'debug').mockImplementation(() => {});
    const emitter = new RealtimeEmitter();
    const { namespace } = makeNamespace({ 'user:u1': 1 });
    emitter.setServer(namespace);

    emitter.emitToUser('u1', 'nearby.changed', { secretField: 'should-not-appear-in-logs' });

    expect(debugSpy).toHaveBeenCalledTimes(1);
    const [meta] = debugSpy.mock.calls[0] as [Record<string, unknown>, string];
    expect(meta).toMatchObject({
      event: 'nearby.changed',
      room: 'user:u1',
      recipientCount: 1,
    });
    expect(typeof meta.eventId).toBe('string');
    expect(JSON.stringify(debugSpy.mock.calls)).not.toContain('should-not-appear-in-logs');
  });

  it('revokeSessions says why, then disconnects every socket of the user', () => {
    jest.spyOn(Logger.prototype, 'debug').mockImplementation(() => {});
    const emitter = new RealtimeEmitter();
    const calls: string[] = [];
    const disconnectSockets = jest.fn(() => calls.push('disconnect'));
    const emit = jest.fn(() => calls.push('emit'));
    const inRoom = jest.fn().mockReturnValue({ disconnectSockets });
    emitter.setServer({
      to: jest.fn().mockReturnValue({ emit }),
      in: inRoom,
      adapter: { rooms: new Map<string, Set<string>>() },
    } as unknown as Namespace);

    emitter.revokeSessions('u1', 'suspended');

    expect(emit).toHaveBeenCalledWith(
      'session.revoked',
      expect.objectContaining({ data: { reason: 'suspended' } }),
    );
    expect(inRoom).toHaveBeenCalledWith('user:u1');
    expect(disconnectSockets).toHaveBeenCalledWith(true);
    expect(calls).toEqual(['emit', 'disconnect']);
  });

  it('does not throw if server is not initialized', () => {
    const debugSpy = jest.spyOn(Logger.prototype, 'debug').mockImplementation(() => {});
    const emitter = new RealtimeEmitter();

    expect(() => {
      emitter.emitToUser('u1', 'intent.updated', { op: 'expired' });
    }).not.toThrow();
    expect(debugSpy).toHaveBeenCalledWith(
      expect.objectContaining({ event: 'intent.updated', room: 'user:u1', recipientCount: 0 }),
      'Realtime server not initialized',
    );
  });

  it('emitToSocket emits envelope directly to the socket', () => {
    const debugSpy = jest.spyOn(Logger.prototype, 'debug').mockImplementation(() => {});
    const emitter = new RealtimeEmitter();
    const socketEmit = jest.fn();
    const socket = { id: 'sock-9', emit: socketEmit } as unknown as Socket;

    emitter.emitToSocket(socket, 'session.revoked', { reason: 'replaced' });

    expect(socketEmit).toHaveBeenCalledWith(
      'session.revoked',
      expect.objectContaining({
        v: 1,
        data: { reason: 'replaced' },
      }),
    );
    expect(JSON.stringify(debugSpy.mock.calls)).not.toContain('replaced');
  });
});
