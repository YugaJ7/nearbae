import { HttpStatus, Inject, Injectable, Logger } from '@nestjs/common';
import { AppException } from '../common/errors/app-exception';
import { InjectModel } from '@nestjs/mongoose';
import type { Model, Types } from 'mongoose';

import type { Group, GroupStatus } from '../groups/group.schema';
import { activeMembers, requireStatus } from '../groups/access/group-access';
import { GroupsService } from '../groups/groups.service';
import { PUSH_TITLE } from '../notifications/copy.en';
import { InboxService } from '../notifications/inbox.service';
import { PUSH_SENDER, type PushSender } from '../notifications/push-sender';
import { RealtimeEmitter } from '../realtime/realtime-emitter';
import type { User } from '../users/user.schema';
import { MESSAGE_MODEL, type Message } from './message.schema';
import { MessageRateLimiter } from './message-rate-limiter';
import {
  MESSAGE_PAGE_LIMIT_DEFAULT,
  MESSAGE_PAGE_LIMIT_MAX,
  type MessageDto,
  type MessagePageDto,
} from './messages.dto';
import { toMessageDto } from './messages.mapper';

const SEND_ALLOWED_STATUSES: readonly GroupStatus[] = ['host_needed', 'open', 'ordered'];
const MESSAGE_PUSH_MAX_CHARS = 100;
const MESSAGE_PUSH_TTL_S = 3600;
const MAX_FIRST_NAME_CHARS = 40;

export interface SendMessageResult {
  readonly message: MessageDto;
  readonly created: boolean;
}

function isDuplicateKeyError(err: unknown): boolean {
  return typeof err === 'object' && err !== null && 'code' in err && err.code === 11000;
}

function clientMessageIdTaken(): AppException {
  return new AppException(
    'VALIDATION_FAILED',
    'clientMessageId already used',
    HttpStatus.BAD_REQUEST,
  );
}

function clip(text: string, max: number): string {
  return text.length <= max ? text : `${text.slice(0, max - 1)}…`;
}

function formatMessagePushBody(senderName: string | undefined, messageBody: string): string {
  const first = clip(
    (senderName ?? 'Someone').trim().split(/\s+/)[0] ?? 'Someone',
    MAX_FIRST_NAME_CHARS,
  );
  return clip(`${first}: ${messageBody}`, MESSAGE_PUSH_MAX_CHARS);
}

/** Group chat message reads and sends (ADR 0034 #12, realtime-events §3.6). */
@Injectable()
export class MessagesService {
  private readonly logger = new Logger(MessagesService.name);

  constructor(
    @InjectModel(MESSAGE_MODEL) private readonly messages: Model<Message>,
    private readonly groupsService: GroupsService,
    private readonly rateLimiter: MessageRateLimiter,
    private readonly emitter: RealtimeEmitter,
    @Inject(PUSH_SENDER) private readonly push: PushSender,
    private readonly inbox: InboxService,
  ) {}

  /** Paged chat messages for an active group member (newest first). */
  async list(
    user: User,
    groupId: Types.ObjectId,
    before?: Types.ObjectId,
    limit?: number,
  ): Promise<MessagePageDto> {
    await this.groupsService.getForMember(user, groupId);
    const pageSize = Math.min(
      Math.max(limit ?? MESSAGE_PAGE_LIMIT_DEFAULT, 1),
      MESSAGE_PAGE_LIMIT_MAX,
    );
    const filter = before === undefined ? { groupId } : { groupId, _id: { $lt: before } };
    const docs = await this.messages
      .find(filter)
      .sort({ _id: -1 })
      .limit(pageSize + 1)
      .lean<Message[]>()
      .exec();

    const hasMore = docs.length > pageSize;
    const pageDocs = hasMore ? docs.slice(0, pageSize) : docs;
    const last = pageDocs[pageDocs.length - 1];
    const nextBefore = hasMore && last !== undefined ? last._id.toHexString() : null;

    return {
      items: pageDocs.map(toMessageDto),
      nextBefore,
    };
  }

  /**
   * Sends a text message to a group, idempotent on `(groupId, clientMessageId)`.
   * Returns `created: true` on insert (201 + realtime + offline push) and `created: false` on
   * duplicate `clientMessageId` (200, no duplicate event or push). A retry is answered before the
   * rate limit, so a retry at the limit never gets 429.
   */
  async send(
    user: User,
    groupId: Types.ObjectId,
    clientMessageId: string,
    body: string,
  ): Promise<SendMessageResult> {
    await this.requireSendable(user, groupId);
    const stored = await this.findOwnMessage(user, groupId, clientMessageId);
    if (stored !== null) return { message: toMessageDto(stored), created: false };

    const release = this.rateLimiter.reserve(user._id.toHexString());
    let createdDoc: Message;
    try {
      const created = await this.messages.create({
        groupId,
        senderId: user._id,
        clientMessageId,
        type: 'text',
        body,
        params: null,
      });
      createdDoc = typeof created.toObject === 'function' ? created.toObject() : created;
    } catch (err: unknown) {
      release();
      if (isDuplicateKeyError(err)) {
        // A concurrent request with the same id won the insert.
        const existing = await this.findOwnMessage(user, groupId, clientMessageId);
        if (existing === null) throw clientMessageIdTaken();
        return { message: toMessageDto(existing), created: false };
      }
      throw err;
    }

    const group = await this.requireStillSendable(user, groupId, createdDoc._id, release);
    const dto = toMessageDto(createdDoc);
    const groupIdHex = groupId.toHexString();
    const eventId = this.emitter.emitToGroup(groupIdHex, 'message.created', { message: dto });
    await this.sendOfflinePushes(group, user, body, dto.id, eventId);

    this.logger.debug(
      { groupId: groupIdHex, messageId: dto.id, senderId: user._id.toHexString() },
      'Chat message sent',
    );
    return { message: dto, created: true };
  }

  /** The group exists, the caller is an active member (404 otherwise) and chat is open. */
  private async requireSendable(user: User, groupId: Types.ObjectId): Promise<Group> {
    const group = await this.groupsService.getForMember(user, groupId);
    requireStatus(group, SEND_ALLOWED_STATUSES);
    return group;
  }

  /**
   * The message this sender already stored under `clientMessageId`, or `null`. Idempotency is per
   * sender: another member's id never returns their message (`VALIDATION_FAILED`).
   */
  private async findOwnMessage(
    user: User,
    groupId: Types.ObjectId,
    clientMessageId: string,
  ): Promise<Message | null> {
    const existing = await this.messages
      .findOne({ groupId, clientMessageId })
      .lean<Message>()
      .exec();
    if (existing === null) return null;
    if (existing.senderId === null || !existing.senderId.equals(user._id)) {
      throw clientMessageIdTaken();
    }
    return existing;
  }

  /**
   * Close or leave can commit while the insert is in flight. Re-checks after the insert: when the
   * sender is no longer an active member (or the group is gone), the message is removed again and
   * the same error as the pre-check is thrown, so no message outlives its group.
   */
  private async requireStillSendable(
    user: User,
    groupId: Types.ObjectId,
    messageId: Types.ObjectId,
    release: () => void,
  ): Promise<Group> {
    try {
      return await this.requireSendable(user, groupId);
    } catch (error: unknown) {
      release();
      await this.discard(groupId, messageId);
      throw error;
    }
  }

  private async discard(groupId: Types.ObjectId, messageId: Types.ObjectId): Promise<void> {
    try {
      await this.messages.deleteOne({ _id: messageId }).exec();
    } catch (error: unknown) {
      this.logger.warn(
        {
          groupId: groupId.toHexString(),
          messageId: messageId.toHexString(),
          err: error instanceof Error ? error.name : 'unknown',
        },
        'Discarding a message sent during close failed',
      );
    }
  }

  private async sendOfflinePushes(
    group: Group,
    sender: User,
    body: string,
    messageId: string,
    eventId: string,
  ): Promise<void> {
    const recipients = activeMembers(group).filter(
      (m) => !m.userId.equals(sender._id) && !this.emitter.isOnline(m.userId.toHexString()),
    );
    if (recipients.length === 0) return;

    const groupIdHex = group._id.toHexString();
    const pushBody = formatMessagePushBody(sender.name, body);

    try {
      const results = await Promise.allSettled(
        recipients.map((member) =>
          this.push.send({
            userId: member.userId,
            category: 'messages',
            type: 'message',
            route: `/groups/${groupIdHex}`,
            eventId,
            title: PUSH_TITLE,
            body: pushBody,
            highPriority: true,
            ttlSeconds: MESSAGE_PUSH_TTL_S,
            tag: `message:${groupIdHex}`,
            channelId: 'messages',
            data: { groupId: groupIdHex, messageId },
          }),
        ),
      );
      const failedCount = results.filter((r) => r.status === 'rejected').length;
      if (failedCount > 0) {
        this.logger.warn(
          { groupId: groupIdHex, messageId, failedCount },
          'Message push dispatch failed',
        );
      }
      await this.dropLateInboxRows(
        group._id,
        recipients.map((member) => member.userId),
      );
    } catch {
      this.logger.warn({ groupId: groupIdHex, messageId }, 'Message push dispatch threw');
    }
  }

  /** A close that committed while the pushes went out has already removed the group's chat rows. */
  private async dropLateInboxRows(
    groupId: Types.ObjectId,
    userIds: readonly Types.ObjectId[],
  ): Promise<void> {
    if (await this.groupsService.exists(groupId)) return;
    await this.inbox.deleteChatRows(groupId, userIds);
  }
}
