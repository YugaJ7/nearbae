import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { InjectConnection, InjectModel } from '@nestjs/mongoose';
import { type Connection, type Model, type QueryFilter, type Types, mongo } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { GROUP_MODEL, type Group } from '../groups/group.schema';
import { MESSAGE_MODEL, type Message } from '../messages/message.schema';
import { ORDER_HISTORY_MODEL, type OrderHistory } from '../orders/order-history.schema';
import { REQUEST_MODEL, type Request } from '../requests/request.schema';
import { USER_MODEL, type User } from '../users/user.schema';
import { BlocksService, userNotFound } from './blocks.service';
import { ModerationService } from './moderation.service';
import {
  type EvidenceMessage,
  REPORT_MODEL,
  type Report,
  type ReportAction,
  type ReportReason,
  type ReportStatus,
} from './report.schema';
import { ReturnBarService } from './return-bar.service';
import {
  EVIDENCE_MAX_MESSAGES,
  EVIDENCE_RETENTION_MS,
  QUALIFYING_WINDOW_MS,
  SAFETY_RETENTION_MS,
} from './safety.constants';

export interface NewReport {
  readonly targetId: Types.ObjectId;
  readonly groupId?: Types.ObjectId;
  readonly reason: ReportReason;
  readonly details?: string;
  readonly alsoBlock: boolean;
}

export interface ReportDecision {
  readonly status: Exclude<ReportStatus, 'open'>;
  readonly action: ReportAction;
  readonly note?: string;
}

export interface ReportPage {
  readonly items: readonly Report[];
  readonly nextBefore: Types.ObjectId | null;
}

const DUPLICATE_KEY = 11000;

/** Files, lists and resolves reports (state-machines §8, data-model §2.11, ADR 0036). */
@Injectable()
export class ReportsService {
  private readonly logger = new Logger(ReportsService.name);

  constructor(
    @InjectConnection() private readonly connection: Connection,
    @InjectModel(REPORT_MODEL) private readonly reports: Model<Report>,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @InjectModel(GROUP_MODEL) private readonly groups: Model<Group>,
    @InjectModel(MESSAGE_MODEL) private readonly messages: Model<Message>,
    @InjectModel(REQUEST_MODEL) private readonly requests: Model<Request>,
    @InjectModel(ORDER_HISTORY_MODEL) private readonly history: Model<OrderHistory>,
    private readonly blocks: BlocksService,
    private readonly moderation: ModerationService,
    private readonly returnBar: ReturnBarService,
  ) {}

  async file(
    reporterId: Types.ObjectId,
    input: NewReport,
    now: Date = new Date(),
  ): Promise<Report> {
    if (reporterId.equals(input.targetId)) {
      throw new AppException(
        'CANNOT_REPORT_SELF',
        'You cannot report yourself',
        HttpStatus.BAD_REQUEST,
      );
    }
    const target = await this.users
      .exists({ _id: input.targetId, status: { $ne: 'deleted' } })
      .exec();
    if (target === null) throw userNotFound();

    const report = await this.insert(reporterId, input, now);
    if (input.alsoBlock) await this.blocks.block(reporterId, input.targetId, now);
    await this.blocks.syncExpiry(reporterId, input.targetId, now);
    // Also after a repeat: the first try may have stopped before it was counted.
    if (report === null || report.qualifies) await this.moderation.recount(input.targetId, now);
    if (report === null) {
      throw new AppException(
        'REPORT_ALREADY_OPEN',
        'You already have an open report about this person',
        HttpStatus.CONFLICT,
      );
    }
    this.logger.log(
      { reportId: report._id.toHexString(), reason: report.reason, qualifies: report.qualifies },
      'Report filed',
    );
    return report;
  }

  /** The admin queue, newest first; `before` is the last id of the previous page. */
  async list(
    status: ReportStatus | undefined,
    before: Types.ObjectId | undefined,
    limit: number,
  ): Promise<ReportPage> {
    const filter: QueryFilter<Report> = {
      ...(status === undefined ? {} : { status }),
      ...(before === undefined ? {} : { _id: { $lt: before } }),
    };
    const rows = await this.reports
      .find(filter)
      .sort({ _id: -1 })
      .limit(limit + 1)
      .lean<Report[]>()
      .exec();
    const items = rows.slice(0, limit);
    return { items, nextBefore: rows.length > limit ? (items.at(-1)?._id ?? null) : null };
  }

  /** Open reports about each user, for the admin queue. */
  async openCounts(targetIds: readonly Types.ObjectId[]): Promise<ReadonlyMap<string, number>> {
    const rows = await this.reports
      .aggregate<{ _id: Types.ObjectId; count: number }>([
        { $match: { targetUserId: { $in: [...targetIds] }, status: 'open' } },
        { $group: { _id: '$targetUserId', count: { $sum: 1 } } },
      ])
      .exec();
    return new Map(rows.map((row) => [row._id.toHexString(), row.count]));
  }

  /** Closes a report, or changes the decision on a closed one. Never changes the account itself. */
  async resolve(
    reportId: Types.ObjectId,
    decision: ReportDecision,
    adminId: Types.ObjectId,
    now: Date = new Date(),
  ): Promise<Report> {
    const updated = await this.storeDecision(reportId, decision, adminId, now);
    await this.blocks.syncExpiry(updated.reporterId, updated.targetUserId, now);
    await this.moderation.recount(updated.targetUserId, now);
    // The target's account is gone and this was the last reason to keep the report (ADR 0036).
    const target = await this.users.exists({ _id: updated.targetUserId }).exec();
    if (target === null) await this.reports.deleteOne({ _id: reportId }).exec();
    this.logger.log(
      { reportId: reportId.toHexString(), status: updated.status, action: decision.action },
      'Report resolved',
    );
    return updated;
  }

  /** Drops chat evidence 30 days after a report was resolved. Returns how many reports it cleaned. */
  async dropOldEvidence(now: Date = new Date()): Promise<number> {
    const cutoff = new Date(now.getTime() - EVIDENCE_RETENTION_MS);
    const result = await this.reports
      .updateMany(
        {
          status: { $ne: 'open' },
          'resolution.resolvedAt': { $lte: cutoff },
          evidence: { $exists: true },
        },
        { $unset: { evidence: 1 } },
      )
      .exec();
    return result.modifiedCount;
  }

  /**
   * Nothing is kept longer than a year (privacy policy), not even a report nobody looked at. Not a
   * TTL: the target's count and the block between the two depend on it.
   */
  async dropOldOpenReports(now: Date = new Date()): Promise<number> {
    const old = await this.reports
      .find(
        { status: 'open', createdAt: { $lte: new Date(now.getTime() - SAFETY_RETENTION_MS) } },
        { reporterId: 1, targetUserId: 1 },
      )
      .lean<Pick<Report, '_id' | 'reporterId' | 'targetUserId'>[]>()
      .exec();
    for (const report of old) {
      await this.reports.deleteOne({ _id: report._id, status: 'open' }).exec();
      await this.blocks.syncExpiry(report.reporterId, report.targetUserId, now);
      await this.moderation.recount(report.targetUserId, now);
    }
    return old.length;
  }

  /** The report and what it means for coming back after a deletion change together (ADR 0037 #1). */
  private async storeDecision(
    reportId: Types.ObjectId,
    decision: ReportDecision,
    adminId: Types.ObjectId,
    now: Date,
  ): Promise<Report> {
    const session = await this.connection.startSession();
    try {
      return await session.withTransaction(async () => {
        const before = await this.reports.findById(reportId).session(session).lean<Report>().exec();
        if (before === null) throw reportNotFound();
        // Makes a deletion of this account at the same moment conflict, so one of the two starts over.
        await this.users
          .updateOne({ _id: before.targetUserId }, { $inc: { requestLockSeq: 1 } }, { session })
          .exec();
        const after = await this.reports
          .findOneAndUpdate(
            { _id: reportId },
            {
              $set: {
                status: decision.status,
                resolution: {
                  action: decision.action,
                  ...(decision.note === undefined ? {} : { note: decision.note }),
                  adminId,
                  resolvedAt: now,
                },
                expiresAt: new Date(
                  Math.max(now.getTime(), before.createdAt.getTime() + SAFETY_RETENTION_MS),
                ),
              },
            },
            { returnDocument: 'after', runValidators: true, session },
          )
          .lean<Report>()
          .exec();
        if (after === null) throw reportNotFound();
        await this.returnBar.onDecision(before, after, session);
        return after;
      });
    } finally {
      await session.endSession();
    }
  }

  /** `null` when this person already has an open report about the target. */
  private async insert(
    reporterId: Types.ObjectId,
    input: NewReport,
    now: Date,
  ): Promise<Report | null> {
    const context = await this.groupContext(reporterId, input);
    const qualifies = await this.metRecently(reporterId, input.targetId, now);
    try {
      const created = await this.reports.create({
        reporterId,
        targetUserId: input.targetId,
        reason: input.reason,
        ...(input.details === undefined || input.details === '' ? {} : { details: input.details }),
        ...context,
        qualifies,
        status: 'open',
      });
      return created.toObject<Report>();
    } catch (error: unknown) {
      if (error instanceof mongo.MongoServerError && error.code === DUPLICATE_KEY) return null;
      throw error;
    }
  }

  /**
   * The group and its last messages, only when the reporter is in that group now and the target is or
   * was. Otherwise the report is filed without them: a group that just closed must not lose the
   * report, and the answer must not reveal whether some other group exists.
   */
  private async groupContext(
    reporterId: Types.ObjectId,
    { groupId, targetId }: NewReport,
  ): Promise<Pick<Report, 'groupId' | 'evidence'>> {
    if (groupId === undefined) return {};
    const shared = await this.groups
      .exists({
        _id: groupId,
        members: { $elemMatch: { userId: reporterId, state: 'active' } },
        'members.userId': targetId,
      })
      .exec();
    if (shared === null) return {};
    const latest = await this.messages
      .find({ groupId, type: 'text', senderId: { $ne: null } })
      .sort({ _id: -1 })
      .limit(EVIDENCE_MAX_MESSAGES)
      .lean<Message[]>()
      .exec();
    const messages = latest
      .reverse()
      .flatMap<EvidenceMessage>((message) =>
        message.senderId === null
          ? []
          : [{ senderId: message.senderId, body: message.body, createdAt: message.createdAt }],
      );
    return { groupId, evidence: { messages } };
  }

  /** Whether the two shared a request, a group or a finished order in the last 30 days (ADR 0025). */
  private async metRecently(a: Types.ObjectId, b: Types.ObjectId, now: Date): Promise<boolean> {
    const since = new Date(now.getTime() - QUALIFYING_WINDOW_MS);
    const [request, group, orders] = await Promise.all([
      this.requests
        .exists({
          $or: [
            { fromUserId: a, toUserId: b },
            { fromUserId: b, toUserId: a },
          ],
          createdAt: { $gte: since },
        })
        .exec(),
      this.groups.exists({ 'members.userId': { $all: [a, b] } }).exec(),
      this.history
        .find({ userId: a, closedAt: { $gte: since } }, { groupRef: 1 })
        .lean<Pick<OrderHistory, 'groupRef'>[]>()
        .exec(),
    ]);
    if (request !== null || group !== null) return true;
    if (orders.length === 0) return false;
    const shared = await this.history
      .exists({ userId: b, groupRef: { $in: orders.map((order) => order.groupRef) } })
      .exec();
    return shared !== null;
  }
}

function reportNotFound(): AppException {
  return new AppException('NOT_FOUND', 'Report not found', HttpStatus.NOT_FOUND);
}
