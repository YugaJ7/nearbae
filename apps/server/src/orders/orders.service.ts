import { HttpStatus, Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { type Model, type QueryFilter, Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { User } from '../users/user.schema';
import { ORDER_HISTORY_MODEL, type OrderHistory } from './order-history.schema';
import {
  ORDER_PAGE_LIMIT_DEFAULT,
  ORDER_PAGE_LIMIT_MAX,
  type OrderHistoryPageDto,
  toOrderHistoryItemDto,
} from './orders.mapper';

const CURSOR_PATTERN = /^(\d+)_([a-f0-9]{24})$/;

interface OrderCursor {
  readonly closedAt: Date;
  readonly id: Types.ObjectId;
}

function encodeCursor(doc: OrderHistory): string {
  return `${doc.closedAt.getTime()}_${doc._id.toHexString()}`;
}

function parseCursor(raw: string): OrderCursor {
  const match = CURSOR_PATTERN.exec(raw);
  if (match === null) {
    throw new AppException(
      'VALIDATION_FAILED',
      'before must be a valid pagination cursor',
      HttpStatus.BAD_REQUEST,
    );
  }
  const ms = Number(match[1]);
  const closedAt = new Date(ms);
  if (!Number.isFinite(ms) || Number.isNaN(closedAt.getTime())) {
    throw new AppException(
      'VALIDATION_FAILED',
      'before must be a valid pagination cursor',
      HttpStatus.BAD_REQUEST,
    );
  }
  return { closedAt, id: new Types.ObjectId(match[2]) };
}

/** Reads the caller's completed order history (`GET /v1/me/orders`, ADR 0034 #5). */
@Injectable()
export class OrdersService {
  constructor(@InjectModel(ORDER_HISTORY_MODEL) private readonly history: Model<OrderHistory>) {}

  /** Returns a newest-first page of the caller's `orderHistory` rows and lifetime totals. */
  async listForUser(user: User, before?: string, limit?: number): Promise<OrderHistoryPageDto> {
    const pageSize = Math.min(Math.max(limit ?? ORDER_PAGE_LIMIT_DEFAULT, 1), ORDER_PAGE_LIMIT_MAX);
    const filter: QueryFilter<OrderHistory> = { userId: user._id };

    if (before !== undefined) {
      const cursor = parseCursor(before);
      filter.$or = [
        { closedAt: { $lt: cursor.closedAt } },
        { closedAt: cursor.closedAt, _id: { $lt: cursor.id } },
      ];
    }

    const docs = await this.history
      .find(filter)
      .sort({ closedAt: -1, _id: -1 })
      .limit(pageSize + 1)
      .lean<OrderHistory[]>()
      .exec();

    const hasMore = docs.length > pageSize;
    const pageDocs = hasMore ? docs.slice(0, pageSize) : docs;
    const last = pageDocs[pageDocs.length - 1];
    const nextBefore = hasMore && last !== undefined ? encodeCursor(last) : null;

    return {
      items: pageDocs.map(toOrderHistoryItemDto),
      nextBefore,
      totals: {
        ordersPooled: user.stats.ordersPooled,
        feesSavedInr: user.stats.feesSavedInr,
      },
    };
  }
}
