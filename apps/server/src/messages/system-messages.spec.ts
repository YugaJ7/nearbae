import { Types } from 'mongoose';

import type { RealtimeEmitter } from '../realtime/realtime-emitter';
import { SystemMessages } from './system-messages';

describe('SystemMessages', () => {
  it('persists a system message with a server UUID and emits message.created', async () => {
    const groupId = new Types.ObjectId();
    const messageId = new Types.ObjectId();
    const createdAt = new Date('2026-12-08T21:40:00.000Z');

    const create = jest.fn().mockImplementation((payload: Record<string, unknown>) =>
      Promise.resolve({
        _id: messageId,
        groupId: payload.groupId,
        senderId: payload.senderId,
        clientMessageId: payload.clientMessageId,
        type: payload.type,
        body: payload.body,
        params: payload.params,
        createdAt,
      }),
    );
    const emitToGroup = jest.fn().mockReturnValue('evt-1');
    const emitter = { emitToGroup } as unknown as RealtimeEmitter;

    const systemMessages = new SystemMessages({ create } as never, emitter);
    const dto = await systemMessages.post(groupId, 'order_placed', { name: 'Neha' });

    expect(create).toHaveBeenCalledWith(
      expect.objectContaining({
        groupId,
        senderId: null,
        type: 'system',
        body: 'order_placed',
        params: { name: 'Neha' },
      }),
    );
    expect(dto.clientMessageId).toMatch(/^[0-9a-f-]{36}$/);
    expect(dto.body).toBeNull();
    expect(dto.systemCode).toBe('order_placed');
    expect(dto.params).toEqual({ name: 'Neha' });
    expect(emitToGroup).toHaveBeenCalledWith(groupId.toHexString(), 'message.created', {
      message: dto,
    });
  });
});
