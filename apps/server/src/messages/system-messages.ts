import { randomUUID } from 'node:crypto';

import { Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model, Types } from 'mongoose';

import { RealtimeEmitter } from '../realtime/realtime-emitter';
import { MESSAGE_MODEL, type Message } from './message.schema';
import type { MessageDto } from './messages.dto';
import { toMessageDto } from './messages.mapper';

/** Standard system message keys (realtime-events §3.6); callers may also pass custom keys. */
export type SystemMessageKey =
  | 'group_created'
  | 'host_changed'
  | 'member_joined'
  | 'member_left'
  | 'order_placed'
  | 'payment_confirmed'
  | 'share_changed'
  | 'item_unavailable'
  | 'refund_reminder'
  | 'refund_due'
  | 'refund_item_unavailable'
  | (string & {});

/**
 * Writes system messages into a group's chat and emits `message.created` (realtime-events §3.6).
 * System messages produce no push notification.
 */
@Injectable()
export class SystemMessages {
  private readonly logger = new Logger(SystemMessages.name);

  constructor(
    @InjectModel(MESSAGE_MODEL) private readonly messages: Model<Message>,
    private readonly emitter: RealtimeEmitter,
  ) {}

  /** Persists a system message for `groupId` and broadcasts `message.created` to the group room. */
  async post(
    groupId: Types.ObjectId,
    key: SystemMessageKey,
    params?: Readonly<Record<string, string>>,
  ): Promise<MessageDto> {
    const doc = await this.messages.create({
      groupId,
      senderId: null,
      clientMessageId: randomUUID(),
      type: 'system',
      body: key,
      params: params ?? null,
    });
    const plain = (typeof doc.toObject === 'function' ? doc.toObject() : doc) as Message;
    const dto = toMessageDto(plain);
    this.emitter.emitToGroup(groupId.toHexString(), 'message.created', { message: dto });
    this.logger.debug(
      { groupId: groupId.toHexString(), messageId: dto.id, systemCode: key },
      'System message posted',
    );
    return dto;
  }
}
