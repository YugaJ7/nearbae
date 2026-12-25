import { HttpStatus, Inject, Injectable, Logger } from '@nestjs/common';
import { InjectConnection, InjectModel } from '@nestjs/mongoose';
import type { ClientSession, Connection, Model, QueryFilter, Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { GROUP_MODEL, type Group, MAX_GROUP_MEMBERS } from '../groups/group.schema';
import { INTENT_MODEL, type Intent } from '../intents/intent.schema';
import { NearbyVisibilityService } from '../nearby/visibility/nearby-visibility.service';
import { USER_MODEL, type User } from '../users/user.schema';
import {
  activeMemberIds,
  hasHiddenMember,
  MEMBER_STANDING_PROJECTION,
  type MemberStanding,
} from '../nearby/visibility/nearby-entries';
import { GroupMembershipWriter } from './group-membership.writer';
import {
  groupFull,
  HostAssignedError,
  planSend,
  type RoutableGroup,
  type SendRoute,
} from './membership-plan';
import {
  MAX_PENDING_OUTGOING,
  MAX_SENDS_PER_HOUR,
  REQUEST_MODEL,
  REQUEST_PURGE_AFTER_MS,
  REQUEST_TTL_MS,
  type Request,
  type RequestCancelReason,
  SEND_WINDOW_MS,
} from './request.schema';
import { type AcceptOutcome, REQUEST_EVENTS, type RequestEventsPort } from './request-events.port';
import { RequestExpiry } from './request-expiry';

const DUPLICATE_KEY = 11000;
const EXPIRE_BATCH = 200;
const LIST_LIMIT = 50;

export function targetNotAvailable(): AppException {
  return new AppException(
    'TARGET_NOT_AVAILABLE',
    'This person is no longer available',
    HttpStatus.CONFLICT,
  );
}

export function isLive(intent: Intent | null, now: Date): intent is Intent {
  return intent !== null && intent.status === 'active' && intent.expiresAt > now;
}

/** The request's snapshot of the sender's intent (ADR 0033 #6). */
function snapshotFields(
  fromIntent: Intent,
  target: Intent,
  distanceM: number,
  groupId: Types.ObjectId | null,
): Pick<
  Request,
  | 'fromUserId'
  | 'toUserId'
  | 'fromIntentId'
  | 'toIntentId'
  | 'platform'
  | 'fromCartValueInr'
  | 'fromGapInr'
  | 'distanceM'
  | 'groupId'
> {
  return {
    fromUserId: fromIntent.userId,
    toUserId: target.userId,
    fromIntentId: fromIntent._id,
    toIntentId: target._id,
    platform: fromIntent.platform,
    fromCartValueInr: fromIntent.cartValueInr,
    fromGapInr: fromIntent.freeDeliveryGapInr,
    distanceM,
    groupId,
  };
}

function resolvedFields(now: Date): Pick<Request, 'respondedAt' | 'purgeAt'> {
  return { respondedAt: now, purgeAt: new Date(now.getTime() + REQUEST_PURGE_AFTER_MS) };
}

/**
 * Request lifecycle except accept (state-machines §2, SPEC §13, ADR 0032). Security-sensitive:
 * a request may only target someone the sender can see on nearby right now, and a block is never
 * revealed (`TARGET_NOT_AVAILABLE`).
 */
@Injectable()
export class RequestsService {
  private readonly logger = new Logger(RequestsService.name);

  constructor(
    @InjectConnection() private readonly connection: Connection,
    @InjectModel(REQUEST_MODEL) private readonly requests: Model<Request>,
    @InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @InjectModel(GROUP_MODEL) private readonly groups: Model<Group>,
    private readonly visibility: NearbyVisibilityService,
    @Inject(REQUEST_EVENTS) private readonly events: RequestEventsPort,
    private readonly expiry: RequestExpiry,
    private readonly membership: GroupMembershipWriter,
  ) {
    expiry.setHandler((now) => this.expireDue(now));
  }

  async send(user: User, toIntentId: Types.ObjectId, now: Date = new Date()): Promise<Request> {
    const fromIntent = await this.intents
      .findOne({ userId: user._id, status: 'active', expiresAt: { $gt: now } })
      .lean<Intent>()
      .exec();
    if (fromIntent === null) {
      throw new AppException('INTENT_REQUIRED', 'Post an intent first', HttpStatus.CONFLICT);
    }
    // A moderation-hidden sender cannot reach people who cannot see them (threat model T1).
    if (user.moderation.hiddenFromNearby) throw targetNotAvailable();
    const target = await this.intents.findById(toIntentId).lean<Intent>().exec();
    if (!isLive(target, now) || target.userId.equals(user._id)) throw targetNotAvailable();

    // Visibility (same platform, blocks, hidden, range) first, so group errors never reveal a
    // hidden target. A group is hidden as a whole when any member is excluded for me.
    const visible = (await this.visibility.visibleTo(fromIntent, now)).find((v) =>
      v.intent._id.equals(target._id),
    );
    if (visible === undefined) throw targetNotAvailable();
    const targetGroup = await this.targetGroupVisibleTo(fromIntent, target);
    let route: SendRoute = planSend(
      {
        activeGroupId: user.activeGroupId,
        hostsActiveGroup: await this.hostsActiveGroup(user),
      },
      targetGroup,
    );

    await this.expireDue(now, { fromUserId: user._id });
    if (route.kind === 'join') {
      const joined = await this.joinNow(user, fromIntent, target, visible.distanceM, route, now);
      if (joined.kind === 'joined') return joined.request;
      // A host was chosen between our read and the join: ask the host instead (ADR 0033 #5).
      route = { kind: 'host', groupId: route.groupId, hostId: joined.hostId };
    }
    let receiver = target;
    if (route.kind === 'host') {
      receiver = await this.hostReceiver(route.hostId, route.groupId, target, now);
    } else if (route.groupId !== null) {
      await this.assertRoom(route.groupId);
    }
    const created = await this.insertWithinLimits(
      fromIntent,
      receiver,
      visible.distanceM,
      route.groupId,
      now,
    );
    this.expiry.schedule(created._id.toHexString(), created.expiresAt);
    await this.events.onRequestCreated(created);
    return created;
  }

  async decline(user: User, requestId: Types.ObjectId, now: Date = new Date()): Promise<Request> {
    return this.resolveOwn({ _id: requestId, toUserId: user._id }, 'declined', null, now);
  }

  async cancel(user: User, requestId: Types.ObjectId, now: Date = new Date()): Promise<Request> {
    return this.resolveOwn(
      { _id: requestId, fromUserId: user._id },
      'cancelled',
      'sender_cancelled',
      now,
    );
  }

  /** Sender or receiver only; anyone else gets 404. */
  async getForUser(user: User, requestId: Types.ObjectId): Promise<Request> {
    const found = await this.requests
      .findOne({ _id: requestId, $or: [{ fromUserId: user._id }, { toUserId: user._id }] })
      .lean<Request>()
      .exec();
    if (found === null) throw notFound();
    return found;
  }

  async list(user: User, direction: 'in' | 'out', status?: Request['status']): Promise<Request[]> {
    const filter: QueryFilter<Request> =
      direction === 'in' ? { toUserId: user._id } : { fromUserId: user._id };
    if (status !== undefined) filter.status = status;
    return this.requests
      .find(filter)
      .sort({ createdAt: -1 })
      .limit(LIST_LIMIT)
      .lean<Request[]>()
      .exec();
  }

  /** `pending → expired` for overdue requests (timer and sweeper; idempotent). */
  async expireDue(now: Date = new Date(), scope: QueryFilter<Request> = {}): Promise<Request[]> {
    const due = await this.requests
      .find({ ...scope, status: 'pending', expiresAt: { $lte: now } }, { _id: 1 })
      .limit(EXPIRE_BATCH)
      .lean<Pick<Request, '_id'>[]>()
      .exec();
    const expired: Request[] = [];
    for (const { _id } of due) {
      const done = await this.transition({ _id }, { status: 'expired', ...resolvedFields(now) });
      if (done !== null) expired.push(done);
    }
    await this.notifyResolved(expired);
    return expired;
  }

  /** Cancels every pending request from or to an intent that left `active` (state-machines §2). */
  async cancelForIntent(intentId: Types.ObjectId, now: Date = new Date()): Promise<Request[]> {
    return this.cancelMatching(
      { $or: [{ fromIntentId: intentId }, { toIntentId: intentId }] },
      now,
    );
  }

  /** Cancels every pending request between two users, e.g. after a block (`blocked`). */
  async cancelBetween(a: Types.ObjectId, b: Types.ObjectId, now: Date = new Date()) {
    return this.cancelMatching(
      {
        $or: [
          { fromUserId: a, toUserId: b },
          { fromUserId: b, toUserId: a },
        ],
      },
      now,
      'blocked',
    );
  }

  /** Cancels every pending request to or from a suspended or deleted account. */
  async cancelAllFor(userId: Types.ObjectId, now: Date = new Date()): Promise<Request[]> {
    return this.cancelMatching(
      { $or: [{ fromUserId: userId }, { toUserId: userId }] },
      now,
      'account_closed',
    );
  }

  private async cancelMatching(
    filter: QueryFilter<Request>,
    now: Date,
    reason: RequestCancelReason = 'intent_ended',
  ): Promise<Request[]> {
    const pending = await this.requests
      .find({ ...filter, status: 'pending' }, { _id: 1 })
      .lean<Pick<Request, '_id'>[]>()
      .exec();
    const cancelled: Request[] = [];
    for (const { _id } of pending) {
      const done = await this.transition(
        { _id },
        { status: 'cancelled', cancelReason: reason, ...resolvedFields(now) },
      );
      if (done !== null) cancelled.push(done);
    }
    await this.notifyResolved(cancelled);
    return cancelled;
  }

  /** The target's group (null when it has none); hidden as a whole if any member is excluded. */
  private async targetGroupVisibleTo(
    fromIntent: Intent,
    target: Intent,
  ): Promise<RoutableGroup | null> {
    if (target.groupId == null) return null;
    return this.groupOpenTo(fromIntent, target.groupId);
  }

  /**
   * The group, if the sender may see it: no active member blocked with / hidden by the sender, and
   * every active member `active` and not moderation-hidden (else the whole group is hidden, ADR 0033
   * #2). `TARGET_NOT_AVAILABLE` otherwise, so nothing is revealed. Pass `session` inside a transaction.
   */
  private async groupOpenTo(
    fromIntent: Intent,
    groupId: Types.ObjectId,
    session: ClientSession | null = null,
  ): Promise<RoutableGroup> {
    const group = await this.groups.findById(groupId).session(session).lean<RoutableGroup>().exec();
    if (group === null) throw targetNotAvailable();
    const memberIds = activeMemberIds(group);
    const [excluded, standings] = await Promise.all([
      this.visibility.excludedUserIdsFor(fromIntent),
      this.users
        .find({ _id: { $in: group.members.map((m) => m.userId) } }, MEMBER_STANDING_PROJECTION)
        .session(session)
        .lean<(MemberStanding & Pick<User, '_id'>)[]>()
        .exec(),
    ]);
    if (memberIds.some((id) => excluded.has(id))) throw targetNotAvailable();
    const byId = new Map(standings.map((u) => [u._id.toHexString(), u]));
    if (hasHiddenMember(group, byId)) throw targetNotAvailable();
    return group;
  }

  private async hostsActiveGroup(user: User): Promise<boolean> {
    const groupId = user.activeGroupId ?? null;
    if (groupId === null) return false;
    return (await this.groups.exists({ _id: groupId, hostId: user._id }).exec()) !== null;
  }

  /**
   * A hosted group's requests go to the host. When the host's own search has ended, another
   * member's find-more search (`target`) still advertises the group (ADR 0034 #9): the request is
   * tied to that search and the host decides.
   */
  private async hostReceiver(
    hostId: Types.ObjectId,
    groupId: Types.ObjectId,
    target: Intent,
    now: Date,
  ): Promise<Intent> {
    const intent = await this.intents
      .findOne({ userId: hostId, groupId, status: 'active', expiresAt: { $gt: now } })
      .lean<Intent>()
      .exec();
    return intent ?? { ...target, userId: hostId };
  }

  private async assertRoom(groupId: Types.ObjectId): Promise<void> {
    const room = await this.groups
      .exists({
        _id: groupId,
        status: { $in: ['open', 'host_needed'] },
        activeCount: { $lt: MAX_GROUP_MEMBERS },
      })
      .exec();
    if (room === null) throw groupFull();
  }

  /**
   * Immediate join into a hostless group (ADR 0033 #5), in one transaction: lock both users, re-check
   * the hourly limit (an immediate join never takes a pending slot), the sender's live intent, the
   * target's group (blocks with every member, member standing), then join only while the group
   * still has no host, and store the request as `accepted`. If a host was chosen meanwhile, the
   * transaction aborts and the caller sends a pending request to the host instead.
   */
  private async joinNow(
    user: User,
    fromIntent: Intent,
    target: Intent,
    distanceM: number,
    route: Extract<SendRoute, { kind: 'join' }>,
    now: Date,
  ): Promise<
    | { readonly kind: 'joined'; readonly request: Request }
    | { readonly kind: 'hosted'; readonly hostId: Types.ObjectId }
  > {
    const { groupId } = route;
    let outcome: AcceptOutcome | undefined;
    const session = await this.connection.startSession();
    try {
      await session.withTransaction(async () => {
        await this.lockUsers([fromIntent.userId, target.userId], session);
        await this.assertSendLimits(fromIntent.userId, target.userId, now, session, true);
        const [fresh, sender] = await Promise.all([
          this.intents.findById(target._id).session(session).lean<Intent>().exec(),
          this.intents.findById(fromIntent._id).session(session).lean<Intent>().exec(),
        ]);
        if (!isLive(sender, now)) {
          throw new AppException('INTENT_REQUIRED', 'Post an intent first', HttpStatus.CONFLICT);
        }
        if (!isLive(fresh, now) || fresh.groupId?.equals(groupId) !== true) {
          throw targetNotAvailable();
        }
        await this.groupOpenTo(sender, groupId, session);
        const change = await this.membership.join(groupId, { user, intent: sender }, now, session, {
          requireHostless: true,
        });
        const request = await this.insertAccepted(
          fromIntent,
          target,
          distanceM,
          groupId,
          now,
          session,
        );
        const cancelled = await this.membership.cancelOthers(
          change.group,
          [user._id],
          request._id,
          now,
          session,
        );
        outcome = {
          request,
          group: change.group,
          membership: { kind: 'joined', joinerId: user._id },
          endedIntents: change.endedIntents,
          cancelled,
        };
      });
    } catch (error: unknown) {
      if (error instanceof HostAssignedError) return { kind: 'hosted', hostId: error.hostId };
      throw error;
    } finally {
      await session.endSession();
    }
    if (outcome === undefined) throw new Error('join transaction produced no request');
    try {
      await this.events.onRequestAccepted(outcome);
    } catch (error: unknown) {
      this.logger.warn({ err: String(error) }, 'join event failed');
    }
    return { kind: 'joined', request: outcome.request };
  }

  private async insertAccepted(
    fromIntent: Intent,
    target: Intent,
    distanceM: number,
    groupId: Types.ObjectId,
    now: Date,
    session: ClientSession,
  ): Promise<Request> {
    const [doc] = await this.requests.create(
      [
        {
          ...snapshotFields(fromIntent, target, distanceM, groupId),
          status: 'accepted' as const,
          joinedImmediately: true,
          expiresAt: now,
          ...resolvedFields(now),
        },
      ],
      { session },
    );
    if (doc === undefined) throw new Error('request insert returned nothing');
    return doc.toObject<Request>();
  }

  private async lockUsers(ids: readonly Types.ObjectId[], session: ClientSession): Promise<void> {
    await this.users
      .updateMany({ _id: { $in: ids } }, { $inc: { requestLockSeq: 1 } })
      .session(session)
      .exec();
  }

  private async assertSendLimits(
    fromUserId: Types.ObjectId,
    toUserId: Types.ObjectId,
    now: Date,
    session: ClientSession,
    /** An immediate join only checks the hourly limit: it never takes a pending slot. */
    immediate = false,
  ): Promise<void> {
    const windowStart = new Date(now.getTime() - SEND_WINDOW_MS);
    const [recent, pending, reverse] = await Promise.all([
      this.requests
        .find({ fromUserId, createdAt: { $gt: windowStart } }, { createdAt: 1 })
        .sort({ createdAt: 1 })
        .limit(MAX_SENDS_PER_HOUR)
        .session(session)
        .lean<Pick<Request, 'createdAt'>[]>()
        .exec(),
      this.requests.countDocuments({ fromUserId, status: 'pending' }).session(session).exec(),
      this.requests
        .exists({ fromUserId: toUserId, toUserId: fromUserId, status: 'pending' })
        .session(session)
        .exec(),
    ]);
    if (recent.length >= MAX_SENDS_PER_HOUR) throw rateLimited(recent[0]?.createdAt, now);
    if (immediate) return;
    if (pending >= MAX_PENDING_OUTGOING) throw limitReached();
    if (reverse !== null) throw alreadyPending();
  }

  private async insertPending(
    fromIntent: Intent,
    target: Intent,
    distanceM: number,
    groupId: Types.ObjectId | null,
    now: Date,
    session: ClientSession,
  ): Promise<Request> {
    const expiresAt = new Date(now.getTime() + REQUEST_TTL_MS);
    try {
      const fields = {
        ...snapshotFields(fromIntent, target, distanceM, groupId),
        status: 'pending' as const,
        expiresAt,
        purgeAt: new Date(expiresAt.getTime() + REQUEST_PURGE_AFTER_MS),
      };
      const [doc] = await this.requests.create([fields], { session });
      if (doc === undefined) throw new Error('request insert returned nothing');
      return doc.toObject<Request>();
    } catch (error: unknown) {
      if (isDuplicateKey(error)) throw alreadyPending();
      throw error;
    }
  }

  /**
   * Limits + insert in one transaction that first bumps both users' `requestLockSeq`: parallel
   * sends from the same sender, or A→B racing B→A, write the same user document, so MongoDB aborts
   * and retries the later one, which then sees the earlier insert (threat model T1).
   */
  private async insertWithinLimits(
    fromIntent: Intent,
    target: Intent,
    distanceM: number,
    groupId: Types.ObjectId | null,
    now: Date,
  ): Promise<Request> {
    let created: Request | undefined;
    const session = await this.connection.startSession();
    try {
      await session.withTransaction(async () => {
        await this.lockUsers([fromIntent.userId, target.userId], session);
        await this.assertSendLimits(fromIntent.userId, target.userId, now, session);
        created = await this.insertPending(fromIntent, target, distanceM, groupId, now, session);
      });
    } finally {
      await session.endSession();
    }
    if (created === undefined) throw new Error('send transaction produced no request');
    return created;
  }

  private async resolveOwn(
    owned: QueryFilter<Request>,
    status: 'declined' | 'cancelled',
    cancelReason: RequestCancelReason | null,
    now: Date,
  ): Promise<Request> {
    const done = await this.transition(
      { ...owned, expiresAt: { $gt: now } },
      { status, cancelReason, ...resolvedFields(now) },
    );
    if (done !== null) {
      await this.notifyResolved([done]);
      return done;
    }
    const existing = await this.requests.findOne(owned).lean<Request>().exec();
    if (existing === null) throw notFound();
    if (existing.status === 'pending') {
      await this.expireDue(now, { _id: existing._id });
      throw requestExpired();
    }
    throw existing.status === 'expired' ? requestExpired() : notPending();
  }

  private async transition(
    filter: QueryFilter<Request>,
    set: Partial<Request>,
  ): Promise<Request | null> {
    return this.requests
      .findOneAndUpdate(
        { ...filter, status: 'pending' },
        { $set: set },
        { returnDocument: 'after' },
      )
      .lean<Request>()
      .exec();
  }

  private async notifyResolved(resolved: readonly Request[]): Promise<void> {
    for (const request of resolved) {
      try {
        await this.events.onRequestResolved(request);
      } catch (error: unknown) {
        this.logger.warn(
          { requestId: request._id.toHexString(), err: String(error) },
          'event failed',
        );
      }
    }
  }
}

function notFound(): AppException {
  return new AppException('NOT_FOUND', 'Request not found', HttpStatus.NOT_FOUND);
}

export function notPending(): AppException {
  return new AppException(
    'REQUEST_NOT_PENDING',
    'This request is no longer pending',
    HttpStatus.CONFLICT,
  );
}

export function requestExpired(): AppException {
  return new AppException('REQUEST_EXPIRED', 'This request has expired', HttpStatus.CONFLICT);
}

function limitReached(): AppException {
  return new AppException(
    'REQUEST_LIMIT_REACHED',
    'You already have 3 requests waiting',
    HttpStatus.CONFLICT,
    { max: MAX_PENDING_OUTGOING },
  );
}

function alreadyPending(): AppException {
  return new AppException(
    'REQUEST_ALREADY_PENDING',
    'You already asked this person',
    HttpStatus.CONFLICT,
  );
}

function rateLimited(oldest: Date | undefined, now: Date): AppException {
  const resetAt = (oldest ?? now).getTime() + SEND_WINDOW_MS;
  const retryAfterS = Math.max(1, Math.ceil((resetAt - now.getTime()) / 1000));
  return new AppException(
    'REQUEST_RATE_LIMITED',
    'Max 20 requests per hour',
    HttpStatus.TOO_MANY_REQUESTS,
    {
      retryAfterS,
    },
  );
}

function isDuplicateKey(error: unknown): boolean {
  return (
    typeof error === 'object' &&
    error !== null &&
    (error as { code?: unknown }).code === DUPLICATE_KEY
  );
}
