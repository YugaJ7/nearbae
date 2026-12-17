import { HttpStatus, Inject, Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { InjectConnection, InjectModel } from '@nestjs/mongoose';
import { type ClientSession, type Connection, type Model, Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { Env } from '../config/env.validation';
import {
  GROUP_MODEL,
  type Group,
  type GroupMemberDoc,
  MAX_GROUP_MEMBERS,
} from '../groups/group.schema';
import { INTENT_MODEL, type Intent } from '../intents/intent.schema';
import { NearbyVisibilityService } from '../nearby/visibility/nearby-visibility.service';
import { USER_MODEL, type User } from '../users/user.schema';
import { alreadyInGroup, type MembershipPlan, planMembership } from './membership-plan';
import { REQUEST_MODEL, REQUEST_PURGE_AFTER_MS, type Request } from './request.schema';
import { type AcceptOutcome, REQUEST_EVENTS, type RequestEventsPort } from './request-events.port';
import {
  isLive,
  notPending,
  RequestsService,
  requestExpired,
  targetNotAvailable,
} from './requests.service';

interface Party {
  readonly user: User;
  readonly intent: Intent;
}

interface AcceptContext {
  readonly request: Request;
  readonly from: Party;
  readonly to: Party;
  readonly now: Date;
  readonly session: ClientSession;
}

/**
 * `pending → accepted` (state-machines §2, ADR 0032): one MongoDB transaction claims the users'
 * group slot, creates or extends the group, ends the joiner's intent and resolves the requests, so
 * two accepts, accept vs cancel and accept vs expire can never both win.
 */
@Injectable()
export class RequestAcceptService {
  private readonly logger = new Logger(RequestAcceptService.name);

  constructor(
    @InjectConnection() private readonly connection: Connection,
    @InjectModel(REQUEST_MODEL) private readonly requests: Model<Request>,
    @InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @InjectModel(GROUP_MODEL) private readonly groups: Model<Group>,
    private readonly visibility: NearbyVisibilityService,
    private readonly requestsService: RequestsService,
    private readonly config: ConfigService<Env, true>,
    @Inject(REQUEST_EVENTS) private readonly events: RequestEventsPort,
  ) {}

  async accept(
    user: User,
    requestId: Types.ObjectId,
    now: Date = new Date(),
  ): Promise<AcceptOutcome> {
    let outcome: AcceptOutcome | undefined;
    const session = await this.connection.startSession();
    try {
      await session.withTransaction(async () => {
        outcome = await this.acceptInSession(user._id, requestId, now, session);
      });
    } catch (error: unknown) {
      if (error instanceof AppException && error.code === 'REQUEST_EXPIRED') {
        await this.requestsService.expireDue(now, { _id: requestId });
      }
      throw error;
    } finally {
      await session.endSession();
    }
    if (outcome === undefined) throw new Error('accept transaction produced no outcome');
    try {
      await this.events.onRequestAccepted(outcome);
    } catch (error: unknown) {
      this.logger.warn({ requestId: requestId.toHexString(), err: String(error) }, 'event failed');
    }
    return outcome;
  }

  private async acceptInSession(
    receiverId: Types.ObjectId,
    requestId: Types.ObjectId,
    now: Date,
    session: ClientSession,
  ): Promise<AcceptOutcome> {
    const ctx = await this.loadContext(receiverId, requestId, now, session);
    const plan = planMembership(
      { activeGroupId: ctx.from.user.activeGroupId, intent: ctx.from.intent },
      { activeGroupId: ctx.to.user.activeGroupId, intent: ctx.to.intent },
    );
    const { group, joinerIds, endedIntents } =
      plan.kind === 'create' ? await this.createGroup(ctx, plan) : await this.joinGroup(ctx, plan);

    const accepted = await this.requests
      .findOneAndUpdate(
        { _id: ctx.request._id, status: 'pending' },
        { $set: { status: 'accepted', groupId: group._id, ...resolved(now) } },
        { returnDocument: 'after', session },
      )
      .lean<Request>()
      .exec();
    if (accepted === null) throw notPending();

    const cancelled = await this.cancelOthers(ctx, group, joinerIds);
    return { request: accepted, group, endedIntents, cancelled };
  }

  private async loadContext(
    receiverId: Types.ObjectId,
    requestId: Types.ObjectId,
    now: Date,
    session: ClientSession,
  ): Promise<AcceptContext> {
    const request = await this.requests
      .findOne({ _id: requestId, toUserId: receiverId })
      .session(session)
      .lean<Request>()
      .exec();
    if (request === null) {
      throw new AppException('NOT_FOUND', 'Request not found', HttpStatus.NOT_FOUND);
    }
    if (
      request.status === 'expired' ||
      (request.status === 'pending' && request.expiresAt <= now)
    ) {
      throw requestExpired();
    }
    if (request.status !== 'pending') throw notPending();

    const [fromIntent, toIntent, fromUser, toUser] = await Promise.all([
      this.intents.findById(request.fromIntentId).session(session).lean<Intent>().exec(),
      this.intents.findById(request.toIntentId).session(session).lean<Intent>().exec(),
      this.users.findById(request.fromUserId).session(session).lean<User>().exec(),
      this.users.findById(request.toUserId).session(session).lean<User>().exec(),
    ]);
    if (!isLive(toIntent, now) || toUser === null) {
      throw new AppException('INTENT_REQUIRED', 'Your search has ended', HttpStatus.CONFLICT);
    }
    if (!isLive(fromIntent, now) || fromUser?.status !== 'active') throw targetNotAvailable();
    // A block or a moderation hide made during the 60 s window still wins (ADR 0032 #5).
    if (
      fromUser.moderation.hiddenFromNearby ||
      (await this.visibility.blockedBetween(fromUser._id, toUser._id))
    ) {
      throw targetNotAvailable();
    }
    return {
      request,
      from: { user: fromUser, intent: fromIntent },
      to: { user: toUser, intent: toIntent },
      now,
      session,
    };
  }

  private async createGroup(
    ctx: AcceptContext,
    plan: Extract<MembershipPlan, { kind: 'create' }>,
  ): Promise<{ group: Group; joinerIds: Types.ObjectId[]; endedIntents: Intent[] }> {
    const host = plan.hostSide === null ? null : ctx[plan.hostSide];
    const joiners = [ctx.from, ctx.to].filter((p) => p !== host);
    const groupId = new Types.ObjectId();

    for (const party of [ctx.from, ctx.to])
      await this.claimSlot(party.user._id, groupId, ctx.session);
    const members = [ctx.from, ctx.to].map((p) =>
      this.member(p, p === host ? 'host' : 'joiner', ctx.now),
    );
    const [created] = await this.groups.create(
      [
        {
          _id: groupId,
          origin: 'match',
          platform: ctx.request.platform,
          hostId: host?.user._id ?? null,
          hostUpiId: host?.user.upiId ?? null,
          members,
          activeCount: members.length,
          status: host === null ? 'host_needed' : 'open',
          version: 1,
          freeDeliveryThresholdInr: host?.intent.freeDeliveryThresholdInr ?? null,
          hostNeededSince: host === null ? ctx.now : null,
          findMoreIntentId: host?.intent._id ?? null,
        },
      ],
      { session: ctx.session },
    );
    if (host !== null) {
      await this.intents
        .updateOne({ _id: host.intent._id }, { $set: { groupId } }, { session: ctx.session })
        .exec();
    }
    const endedIntents = await this.endIntents(
      joiners.map((p) => p.intent),
      ctx,
    );
    if (created === undefined) throw new Error('group insert returned nothing');
    return {
      group: created.toObject<Group>(),
      joinerIds: joiners.map((p) => p.user._id),
      endedIntents,
    };
  }

  private async joinGroup(
    ctx: AcceptContext,
    plan: Extract<MembershipPlan, { kind: 'join' }>,
  ): Promise<{ group: Group; joinerIds: Types.ObjectId[]; endedIntents: Intent[] }> {
    const joiner = ctx[plan.joinerSide];
    await this.claimSlot(joiner.user._id, plan.groupId, ctx.session);
    const group = await this.groups
      .findOneAndUpdate(
        { _id: plan.groupId, status: 'open', activeCount: { $lt: MAX_GROUP_MEMBERS } },
        {
          $push: { members: this.member(joiner, 'joiner', ctx.now) },
          $inc: { activeCount: 1, version: 1 },
        },
        { returnDocument: 'after', session: ctx.session },
      )
      .lean<Group>()
      .exec();
    if (group === null) {
      throw new AppException('GROUP_FULL', 'That group is full', HttpStatus.CONFLICT, {
        max: MAX_GROUP_MEMBERS,
      });
    }
    const toEnd = [joiner.intent];
    if (group.activeCount >= MAX_GROUP_MEMBERS) {
      const host = plan.joinerSide === 'from' ? ctx.to : ctx.from;
      toEnd.push(host.intent);
    }
    const endedIntents = await this.endIntents(toEnd, ctx);
    return { group, joinerIds: [joiner.user._id], endedIntents };
  }

  /** The joiner's `activeGroupId` must still be empty: this write is the "one group per user" lock. */
  private async claimSlot(
    userId: Types.ObjectId,
    groupId: Types.ObjectId,
    session: ClientSession,
  ): Promise<void> {
    const claimed = await this.users
      .updateOne(
        { _id: userId, activeGroupId: null },
        { $set: { activeGroupId: groupId } },
        { session },
      )
      .exec();
    if (claimed.modifiedCount !== 1) throw alreadyInGroup();
  }

  private member(party: Party, role: 'host' | 'joiner', now: Date): GroupMemberDoc {
    const feeSavedInr =
      party.intent.deliveryFeeInr ?? this.config.get('DEFAULT_FEE_SAVED_INR', { infer: true });
    return {
      userId: party.user._id,
      role,
      state: 'active',
      item: null,
      shareInr: role === 'host' ? 0 : party.intent.amountInr,
      feeSavedInr,
      payment: { status: role === 'host' ? 'not_applicable' : 'pending' },
      itemUnavailable: false,
      receivedAt: null,
      joinedAt: now,
      leftAt: null,
    };
  }

  /** `active → matched`, location removed; returns the pre-update snapshots for the fan-out. */
  private async endIntents(intents: readonly Intent[], ctx: AcceptContext): Promise<Intent[]> {
    for (const intent of intents) {
      await this.intents
        .updateOne(
          { _id: intent._id, status: 'active' },
          { $set: { status: 'matched' }, $unset: { location: 1 } },
          { session: ctx.session },
        )
        .exec();
    }
    return [...intents];
  }

  /**
   * Joiners' other pending requests → `group_joined`; when the group is now full, everything pending
   * to or from the host → `group_full`.
   */
  private async cancelOthers(
    ctx: AcceptContext,
    group: Group,
    joinerIds: readonly Types.ObjectId[],
  ): Promise<Request[]> {
    const cancelled = await this.cancelWhere(
      { $or: [{ fromUserId: { $in: joinerIds } }, { toUserId: { $in: joinerIds } }] },
      'group_joined',
      ctx,
    );
    if (group.activeCount >= MAX_GROUP_MEMBERS && group.hostId !== null) {
      const hostId = group.hostId;
      cancelled.push(
        ...(await this.cancelWhere(
          { $or: [{ fromUserId: hostId }, { toUserId: hostId }] },
          'group_full',
          ctx,
        )),
      );
    }
    return cancelled;
  }

  private async cancelWhere(
    filter: Record<string, unknown>,
    reason: 'group_joined' | 'group_full',
    ctx: AcceptContext,
  ): Promise<Request[]> {
    const pending = await this.requests
      .find({ ...filter, status: 'pending', _id: { $ne: ctx.request._id } })
      .session(ctx.session)
      .lean<Request[]>()
      .exec();
    if (pending.length === 0) return [];
    const ids = pending.map((r) => r._id);
    const set = { status: 'cancelled' as const, cancelReason: reason, ...resolved(ctx.now) };
    await this.requests
      .updateMany({ _id: { $in: ids }, status: 'pending' }, { $set: set }, { session: ctx.session })
      .exec();
    return pending.map((r) => ({ ...r, ...set }));
  }
}

function resolved(now: Date): Pick<Request, 'respondedAt' | 'purgeAt'> {
  return { respondedAt: now, purgeAt: new Date(now.getTime() + REQUEST_PURGE_AFTER_MS) };
}
