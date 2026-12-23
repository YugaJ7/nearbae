import { Types } from 'mongoose';

import type { Message } from './message.schema';
import { toMessageDto } from './messages.mapper';

describe('toMessageDto', () => {
  const id = new Types.ObjectId();
  const groupId = new Types.ObjectId();
  const senderId = new Types.ObjectId();
  const createdAt = new Date('2026-12-08T21:40:00.000Z');

  it('maps a text message with body and null systemCode', () => {
    const doc: Message = {
      _id: id,
      groupId,
      senderId,
      clientMessageId: '3f2b8c1e-6a2d-4f7e-9b1a-0c4d5e6f7a8b',
      type: 'text',
      body: "I'm at the gate",
      params: null,
      createdAt,
    };

    expect(toMessageDto(doc)).toEqual({
      id: id.toHexString(),
      groupId: groupId.toHexString(),
      senderId: senderId.toHexString(),
      clientMessageId: '3f2b8c1e-6a2d-4f7e-9b1a-0c4d5e6f7a8b',
      type: 'text',
      body: "I'm at the gate",
      systemCode: null,
      params: null,
      createdAt: '2026-12-08T21:40:00.000Z',
    });
  });

  it('maps a system message with null body and systemCode from doc.body', () => {
    const doc: Message = {
      _id: id,
      groupId,
      senderId: null,
      clientMessageId: 'sys-uuid-1234',
      type: 'system',
      body: 'payment_confirmed',
      params: { name: 'Kunal' },
      createdAt,
    };

    expect(toMessageDto(doc)).toEqual({
      id: id.toHexString(),
      groupId: groupId.toHexString(),
      senderId: null,
      clientMessageId: 'sys-uuid-1234',
      type: 'system',
      body: null,
      systemCode: 'payment_confirmed',
      params: { name: 'Kunal' },
      createdAt: '2026-12-08T21:40:00.000Z',
    });
  });
});
