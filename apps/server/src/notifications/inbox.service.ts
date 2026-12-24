import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { type Model, type QueryFilter, Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { RealtimeEmitter } from '../realtime/realtime-emitter';
import {
  INBOX_PAGE_LIMIT_DEFAULT,
  INBOX_PAGE_LIMIT_MAX,
  type MarkReadRequestDto,
  type NotificationPageDto,
  toNotificationDto,
} from './inbox.dto';
import {
  chatCollapseKey,
  type InboxNotification,
  NOTIFICATION_BODY_MAX,
  NOTIFICATION_MODEL,
  NOTIFICATION_TITLE_MAX,
  type NotificationTarget,
} from './notification.schema';
import type { PushMessage } from './push.types';

const CURSOR_PATTERN = /^(\d{1,15})_([a-f0-9]{24})$/;
const DUPLICATE_KEY = 11000;

/** The notification inbox (data-model §2.12, realtime-events §3.8, ADR 0035). */
@Injectable()
export class InboxService {
  private readonly logger = new Logger(InboxService.name);

  constructor(
    @InjectModel(NOTIFICATION_MODEL) private readonly rows: Model<InboxNotification>,
    private readonly emitter: RealtimeEmitter,
  ) {}

  /**
   * Stores the inbox row of a notification and tells the user's open app. Never throws: a failed
   * inbox write must not stop the push. Returns the row id, or `null` when nothing was stored.
   */
  async record(message: PushMessage): Promise<string | null> {
    try {
      const row = await this.store(message);
      const unreadCount = await this.countUnread(row.userId);
      // Its own event id on purpose: the app drops ids it has already seen, so sharing the push's
      // id would swallow the push or the domain event (ADR 0035).
      this.emitter.emitToUser(row.userId.toHexString(), 'notification.created', {
        notification: toNotificationDto(row),
        unreadCount,
      });
      return row._id.toHexString();
    } catch (error: unknown) {
      this.logger.warn(
        { type: message.type, err: error instanceof Error ? error.name : 'unknown' },
        'inbox write failed',
      );
      return null;
    }
  }

  /** A newest-first page of the user's own rows plus their unread total. */
  async list(
    userId: Types.ObjectId,
    before?: string,
    limit: number = INBOX_PAGE_LIMIT_DEFAULT,
  ): Promise<NotificationPageDto> {
    const pageSize = Math.min(Math.max(limit, 1), INBOX_PAGE_LIMIT_MAX);
    const filter: QueryFilter<InboxNotification> = { userId };
    if (before !== undefined) {
      const cursor = parseCursor(before);
      filter.$or = [
        { createdAt: { $lt: cursor.createdAt } },
        { createdAt: cursor.createdAt, _id: { $lt: cursor.id } },
      ];
    }
    const [docs, unreadCount] = await Promise.all([
      this.rows
        .find(filter)
        .sort({ createdAt: -1, _id: -1 })
        .limit(pageSize + 1)
        .lean<InboxNotification[]>()
        .exec(),
      this.countUnread(userId),
    ]);
    const page = docs.slice(0, pageSize);
    const last = page.at(-1);
    return {
      items: page.map(toNotificationDto),
      nextBefore:
        docs.length > pageSize && last !== undefined
          ? `${last.createdAt.getTime()}_${last._id.toHexString()}`
          : null,
      unreadCount,
    };
  }

  /** Marks the user's own rows read; ids of other users' rows are ignored silently. */
  async markRead(
    userId: Types.ObjectId,
    request: MarkReadRequestDto,
    now: Date = new Date(),
  ): Promise<void> {
    const { ids } = request;
    const isAll = request.all === true;
    if (isAll === (ids !== undefined)) {
      throw validationFailed('Send either ids or all: true');
    }
    await this.rows
      .updateMany(
        {
          userId,
          readAt: null,
          ...(ids !== undefined ? { _id: { $in: ids.map((id) => new Types.ObjectId(id)) } } : {}),
        },
        { $set: { readAt: now } },
      )
      .exec();
  }

  /** Removes a closed group's chat rows, so chat text never outlives the group (ADR 0034 #1). */
  async deleteChatRows(groupId: Types.ObjectId, userIds: readonly Types.ObjectId[]): Promise<void> {
    await this.rows
      .deleteMany({ userId: { $in: [...userIds] }, collapseKey: chatCollapseKey(groupId) })
      .exec();
  }

  private countUnread(userId: Types.ObjectId): Promise<number> {
    return this.rows.countDocuments({ userId, readAt: null }).exec();
  }

  private async store(message: PushMessage): Promise<InboxNotification> {
    const userId = new Types.ObjectId(message.userId);
    const content = {
      type: message.type,
      category: message.category,
      title: truncate(message.title, NOTIFICATION_TITLE_MAX),
      body: truncate(message.body, NOTIFICATION_BODY_MAX),
      data: targetOf(message),
      readAt: null,
      createdAt: new Date(),
    };
    const collapseKey = message.type === 'message' ? message.tag : undefined;
    if (collapseKey === undefined) {
      const created = await this.rows.create({ userId, ...content });
      return created.toObject<InboxNotification>();
    }
    try {
      return await this.upsert(userId, collapseKey, content);
    } catch (error: unknown) {
      // Two messages raced to insert the first row; the second try updates the winner's.
      if (!isDuplicateKey(error)) throw error;
      return this.upsert(userId, collapseKey, content);
    }
  }

  private async upsert(
    userId: Types.ObjectId,
    collapseKey: string,
    content: Omit<InboxNotification, '_id' | 'userId' | 'collapseKey'>,
  ): Promise<InboxNotification> {
    return this.rows
      .findOneAndUpdate(
        { userId, collapseKey },
        { $set: content },
        { upsert: true, returnDocument: 'after', runValidators: true },
      )
      .lean<InboxNotification>()
      .orFail()
      .exec();
  }
}

function targetOf(message: PushMessage): NotificationTarget {
  const { groupId, requestId, intentId } = message.data ?? {};
  return {
    route: message.route,
    ...(groupId !== undefined ? { groupId } : {}),
    ...(requestId !== undefined ? { requestId } : {}),
    ...(intentId !== undefined ? { intentId } : {}),
  };
}

function truncate(text: string, max: number): string {
  return text.length <= max ? text : `${text.slice(0, max - 1)}…`;
}

function isDuplicateKey(error: unknown): boolean {
  return (
    typeof error === 'object' && error !== null && 'code' in error && error.code === DUPLICATE_KEY
  );
}

function parseCursor(raw: string): { readonly createdAt: Date; readonly id: Types.ObjectId } {
  const match = CURSOR_PATTERN.exec(raw);
  if (match === null) throw validationFailed('before must be a valid pagination cursor');
  return { createdAt: new Date(Number(match[1])), id: new Types.ObjectId(match[2]) };
}

function validationFailed(message: string): AppException {
  return new AppException('VALIDATION_FAILED', message, HttpStatus.BAD_REQUEST);
}
