import { HttpStatus, Inject, Injectable, Logger } from '@nestjs/common';
import { InjectConnection, InjectModel } from '@nestjs/mongoose';
import type { ClientSession, Connection, Model, Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { GROUP_MODEL, type Group } from '../groups/group.schema';
import { GroupTimers } from '../groups/lifecycle/group-timers';
import { INTENT_MODEL, type Intent } from '../intents/intent.schema';
import { NearbyVisibilityService } from '../nearby/visibility/nearby-visibility.service';
import { USER_MODEL, type User } from '../users/user.schema';
import {
  GroupMembershipWriter,
  type MembershipChange,
  type Party,
} from './group-membership.writer';
import { planMembership } from './membership-plan';
import { REQUEST_MODEL, REQUEST_PURGE_AFTER_MS, type Request } from './request.schema';
import {
  type AcceptMembership,
  type AcceptOutcome,
  REQUEST_EVENTS,
  type RequestEventsPort,
} from './request-events.port';
import {
  isLive,
  notPending,
  RequestsService,
  requestExpired,
  targetNotAvailable,
} from './requests.service';

interface AcceptContext {
  readonly request: Request;
  readonly from: Party;
  readonly to: Party;
  readonly now: Date;
  readonly session: ClientSession;
}

/**
 * `pending → accepted` (state-machines §2, ADR 0032 / 0033): one MongoDB transaction claims the
 * users' group slot, creates a `host_needed` group or joins the host's group, and resolves the
 * requests (member intents stay live until the group is full), so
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
    private readonly membership: GroupMembershipWriter,
    @Inject(REQUEST_EVENTS) private readonly events: RequestEventsPort,
    private readonly timers: GroupTimers,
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
    this.armHostDropout(outcome);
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
    const [fromHosts, toHosts] = await Promise.all([
      this.hostsActiveGroup(ctx.from.user, session),
      this.hostsActiveGroup(ctx.to.user, session),
    ]);
    const plan = planMembership(
      { activeGroupId: ctx.from.user.activeGroupId, hostsActiveGroup: fromHosts },
      { activeGroupId: ctx.to.user.activeGroupId, hostsActiveGroup: toHosts },
    );
    const joiners = plan.kind === 'create' ? [ctx.from, ctx.to] : [ctx[plan.joinerSide]];
    let change: MembershipChange;
    let membership: AcceptMembership;
    if (plan.kind === 'create') {
      change = await this.membership.create([ctx.from, ctx.to], now, session);
      membership = { kind: 'created' };
    } else {
      const joiner = ctx[plan.joinerSide];
      const host = ctx[plan.joinerSide === 'from' ? 'to' : 'from'];
      // A request sent for one group cannot land in another one.
      if (ctx.request.groupId != null && !ctx.request.groupId.equals(plan.groupId)) {
        throw targetNotAvailable();
      }
      await this.assertNoBlockWithMembers(joiner.user._id, plan.groupId, session);
      // Only the group's host may let someone in: the host must still be `host` at write time.
      change = await this.membership.join(plan.groupId, joiner, now, session, {
        requireHostId: host.user._id,
      });
      membership = { kind: 'joined', joinerId: joiner.user._id };
    }
    const { group, endedIntents } = change;

    const accepted = await this.requests
      .findOneAndUpdate(
        { _id: ctx.request._id, status: 'pending' },
        { $set: { status: 'accepted', groupId: group._id, ...resolved(now) } },
        { returnDocument: 'after', session },
      )
      .lean<Request>()
      .exec();
    if (accepted === null) throw notPending();

    const cancelled = await this.membership.cancelOthers(
      group,
      joiners.map((p) => p.user._id),
      ctx.request._id,
      now,
      session,
    );
    return { request: accepted, group, membership, endedIntents, cancelled };
  }

  /** A new group starts `host_needed` (ADR 0034 #10): arm the +5 min nudge and +10 min close. */
  private armHostDropout({ membership, group }: AcceptOutcome): void {
    if (membership.kind !== 'created' || group.hostNeededSince === null) return;
    this.timers.armHostDropout(group._id.toHexString(), group.hostNeededSince);
  }

  /** A joiner blocked with ANY active member (not just the host) never gets in (ADR 0032 #5). */
  private async assertNoBlockWithMembers(
    joinerId: Types.ObjectId,
    groupId: Types.ObjectId,
    session: ClientSession,
  ): Promise<void> {
    const group = await this.groups
      .findById(groupId, { members: 1 })
      .session(session)
      .lean<Pick<Group, 'members'>>()
      .exec();
    if (group === null) throw targetNotAvailable();
    for (const member of group.members) {
      if (member.state !== 'active' || member.userId.equals(joinerId)) continue;
      if (await this.visibility.blockedBetween(joinerId, member.userId)) throw targetNotAvailable();
    }
  }

  private async hostsActiveGroup(user: User, session: ClientSession): Promise<boolean> {
    const groupId = user.activeGroupId ?? null;
    if (groupId === null) return false;
    const hosted = await this.groups
      .exists({ _id: groupId, hostId: user._id })
      .session(session)
      .exec();
    return hosted !== null;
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
    if (!isLive(toIntent, now) || toUser?.status !== 'active') {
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
}

function resolved(now: Date): Pick<Request, 'respondedAt' | 'purgeAt'> {
  return { respondedAt: now, purgeAt: new Date(now.getTime() + REQUEST_PURGE_AFTER_MS) };
}
