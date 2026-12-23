import { HttpStatus } from '@nestjs/common';
import type { ConfigService } from '@nestjs/config';
import { type Connection, type Model, Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { Env } from '../config/env.validation';
import { type Group, MAX_GROUP_MEMBERS } from '../groups/group.schema';
import type { GroupTimers } from '../groups/lifecycle/group-timers';
import type { Intent } from '../intents/intent.schema';
import type { User } from '../users/user.schema';
import type { Request } from './request.schema';
import { GroupMembershipWriter } from './group-membership.writer';
import { RequestAcceptService } from './request-accept.service';
import type { RequestEventsPort } from './request-events.port';
import type { NearbyVisibilityService } from '../nearby/visibility/nearby-visibility.service';
import type { RequestsService } from './requests.service';

function makeUser(id: Types.ObjectId, overrides: Partial<User> = {}): User {
  return {
    _id: id,
    status: 'active',
    upiId: 'user@upi',
    activeGroupId: null,
    moderation: { openReportCount: 0, hiddenFromNearby: false },
    ...overrides,
  } as unknown as User;
}

function makeIntent(userId: Types.ObjectId, overrides: Partial<Intent> = {}): Intent {
  return {
    _id: new Types.ObjectId(),
    userId,
    platform: 'blinkit',
    cartValueInr: 150,
    freeDeliveryGapInr: 49,
    groupId: null,
    status: 'active',
    expiresAt: new Date('2026-12-16T11:00:00.000Z'),
    ...overrides,
  } as unknown as Intent;
}

function makeRequest(
  fromUserId: Types.ObjectId,
  toUserId: Types.ObjectId,
  overrides: Partial<Request> = {},
): Request {
  const now = new Date('2026-12-16T10:00:00.000Z');
  return {
    _id: new Types.ObjectId(),
    fromUserId,
    toUserId,
    fromIntentId: new Types.ObjectId(),
    toIntentId: new Types.ObjectId(),
    platform: 'blinkit',
    fromCartValueInr: 150,
    fromGapInr: 49,
    distanceM: 100,
    groupId: null,
    status: 'pending',
    cancelReason: null,
    expiresAt: new Date('2026-12-16T10:01:00.000Z'),
    respondedAt: null,
    purgeAt: new Date('2026-12-17T10:01:00.000Z'),
    createdAt: now,
    updatedAt: now,
    ...overrides,
  };
}

function sessionLeanExec(result: unknown) {
  return {
    session: jest.fn().mockReturnValue({
      lean: jest.fn().mockReturnValue({
        exec: jest.fn().mockResolvedValue(result),
      }),
    }),
  };
}

function leanExec(result: unknown) {
  return {
    lean: jest.fn().mockReturnValue({
      exec: jest.fn().mockResolvedValue(result),
    }),
  };
}

describe('RequestAcceptService', () => {
  const now = new Date('2026-12-16T10:00:30.000Z');

  function setup() {
    const endSession = jest.fn().mockResolvedValue(undefined);
    const withTransaction = jest.fn(async (fn: () => Promise<void>) => fn());
    const startSession = jest.fn().mockResolvedValue({ withTransaction, endSession });

    const requests = {
      findOne: jest.fn().mockReturnValue(sessionLeanExec(null)),
      findOneAndUpdate: jest.fn().mockReturnValue(leanExec(null)),
      find: jest.fn().mockReturnValue(sessionLeanExec([])),
      updateMany: jest
        .fn()
        .mockReturnValue({ exec: jest.fn().mockResolvedValue({ modifiedCount: 0 }) }),
    };
    const intents = {
      findById: jest.fn().mockReturnValue(sessionLeanExec(null)),
      updateOne: jest
        .fn()
        .mockReturnValue({ exec: jest.fn().mockResolvedValue({ modifiedCount: 1 }) }),
      updateMany: jest
        .fn()
        .mockReturnValue({ exec: jest.fn().mockResolvedValue({ modifiedCount: 2 }) }),
      find: jest.fn().mockReturnValue(sessionLeanExec([])),
    };
    const users = {
      findById: jest.fn().mockReturnValue(sessionLeanExec(null)),
      updateOne: jest
        .fn()
        .mockReturnValue({ exec: jest.fn().mockResolvedValue({ modifiedCount: 1 }) }),
    };
    const groups = {
      create: jest.fn((docs: Record<string, unknown>[]) =>
        Promise.resolve([{ toObject: () => docs[0] as unknown as Group }]),
      ),
      findOneAndUpdate: jest.fn().mockReturnValue(leanExec(null)),
      findById: jest.fn().mockReturnValue(sessionLeanExec({ members: [] })),
      findOne: jest.fn().mockReturnValue(sessionLeanExec(null)),
      exists: jest.fn().mockReturnValue({
        session: jest.fn().mockReturnValue({ exec: jest.fn().mockResolvedValue(null) }),
      }),
    };
    const requestsService = {
      expireDue: jest.fn().mockResolvedValue([]),
    };
    const config = {
      get: jest.fn().mockReturnValue(25),
    };
    const visibility = { blockedBetween: jest.fn().mockResolvedValue(false) };
    const onRequestAccepted = jest.fn().mockResolvedValue(undefined);
    const timers = { armHostDropout: jest.fn() };
    const events: RequestEventsPort = {
      onRequestCreated: jest.fn().mockResolvedValue(undefined),
      onRequestResolved: jest.fn().mockResolvedValue(undefined),
      onRequestAccepted,
    };

    const service = new RequestAcceptService(
      { startSession } as unknown as Connection,
      requests as unknown as Model<Request>,
      intents as unknown as Model<Intent>,
      users as unknown as Model<User>,
      groups as unknown as Model<Group>,
      visibility as unknown as NearbyVisibilityService,
      requestsService as unknown as RequestsService,
      new GroupMembershipWriter(
        groups as unknown as Model<Group>,
        intents as unknown as Model<Intent>,
        users as unknown as Model<User>,
        requests as unknown as Model<Request>,
        config as unknown as ConfigService<Env, true>,
      ),
      events,
      timers as unknown as GroupTimers,
    );

    return {
      service,
      timers,
      requests,
      intents,
      users,
      groups,
      requestsService,
      visibility,
      onRequestAccepted,
      endSession,
    };
  }

  function wireContext(
    ctx: ReturnType<typeof setup>,
    options?: {
      fromGroupId?: Types.ObjectId | null;
      toGroupId?: Types.ObjectId | null;
      requestOverrides?: Partial<Request>;
    },
  ) {
    const fromId = new Types.ObjectId();
    const toId = new Types.ObjectId();
    const fromUser = makeUser(fromId, { activeGroupId: options?.fromGroupId ?? null });
    const toUser = makeUser(toId, { activeGroupId: options?.toGroupId ?? null });
    const fromIntent = makeIntent(fromId, { groupId: options?.fromGroupId ?? null });
    const toIntent = makeIntent(toId, {
      groupId: options?.toGroupId ?? null,
      cartValueInr: 60,
      freeDeliveryGapInr: 139,
    });
    const request = makeRequest(fromId, toId, {
      fromIntentId: fromIntent._id,
      toIntentId: toIntent._id,
      ...options?.requestOverrides,
    });
    const acceptedRequest: Request = { ...request, status: 'accepted' };

    ctx.requests.findOne.mockReturnValue(sessionLeanExec(request));
    ctx.intents.findById.mockImplementation((id: Types.ObjectId) => {
      if (id.equals(fromIntent._id)) return sessionLeanExec(fromIntent);
      if (id.equals(toIntent._id)) return sessionLeanExec(toIntent);
      return sessionLeanExec(null);
    });
    ctx.users.findById.mockImplementation((id: Types.ObjectId) => {
      if (id.equals(fromId)) return sessionLeanExec(fromUser);
      if (id.equals(toId)) return sessionLeanExec(toUser);
      return sessionLeanExec(null);
    });
    ctx.requests.findOneAndUpdate.mockReturnValue(leanExec(acceptedRequest));

    return { fromUser, toUser, fromIntent, toIntent, request, acceptedRequest };
  }

  async function expectAppCode(promise: Promise<unknown>, code: string) {
    const err = await promise.catch((e: unknown) => e);
    expect(err).toBeInstanceOf(AppException);
    expect((err as AppException).code).toBe(code);
    return err as AppException;
  }

  it('creates a host_needed group, keeps both intents live with groupId, cancels other requests', async () => {
    const ctx = setup();
    const { fromUser, toUser, fromIntent, toIntent, request } = wireContext(ctx);
    const otherPending = makeRequest(toUser._id, new Types.ObjectId());
    ctx.requests.find.mockReturnValueOnce(sessionLeanExec([otherPending]));

    const outcome = await ctx.service.accept(toUser, request._id, now);

    expect(outcome.group.status).toBe('host_needed');
    expect(outcome.group.hostId).toBeNull();
    expect(outcome.group.hostNeededSince).toEqual(now);
    expect(outcome.group.freeDeliveryThresholdInr).toBe(199);
    expect(outcome.group.members).toEqual([
      expect.objectContaining({
        userId: fromUser._id,
        role: 'joiner',
        shareInr: 0,
        cartValueInr: 150,
        items: [],
      }),
      expect.objectContaining({
        userId: toUser._id,
        role: 'joiner',
        shareInr: 0,
        cartValueInr: 60,
        items: [],
      }),
    ]);
    expect(outcome.endedIntents).toEqual([]);
    expect(ctx.intents.updateMany).toHaveBeenCalledWith(
      { _id: { $in: [fromIntent._id, toIntent._id] }, status: 'active' },
      { $set: { groupId: outcome.group._id } },
      expect.anything(),
    );
    expect(outcome.cancelled).toHaveLength(1);
    expect(outcome.cancelled[0]).toMatchObject({
      _id: otherPending._id,
      status: 'cancelled',
      cancelReason: 'group_joined',
    });
    expect(ctx.onRequestAccepted).toHaveBeenCalledWith(outcome);
    expect(ctx.endSession).toHaveBeenCalledTimes(1);
    expect(outcome.membership).toEqual({ kind: 'created' });
    // The new group starts host_needed: the +5 min nudge / +10 min close timers are armed.
    expect(ctx.timers.armHostDropout).toHaveBeenCalledWith(outcome.group._id.toHexString(), now);
  });

  it('host accepts: the sender joins, intents stay live while the group has room', async () => {
    const ctx = setup();
    const groupId = new Types.ObjectId();
    const { toUser, fromIntent, request } = wireContext(ctx, { toGroupId: groupId });
    ctx.groups.exists.mockReturnValue({
      session: jest.fn().mockReturnValue({ exec: jest.fn().mockResolvedValue({ _id: groupId }) }),
    });
    const roomy = { _id: groupId, hostId: toUser._id, activeCount: 3, status: 'open', members: [] };
    ctx.groups.findOneAndUpdate.mockReturnValueOnce(leanExec(roomy));

    const outcome = await ctx.service.accept(toUser, request._id, now);

    expect(outcome.group).toBe(roomy);
    expect(outcome.membership).toEqual({ kind: 'joined', joinerId: request.fromUserId });
    expect(ctx.timers.armHostDropout).not.toHaveBeenCalled();
    expect(outcome.endedIntents).toEqual([]);
    expect(ctx.intents.updateOne).toHaveBeenCalledWith(
      { _id: fromIntent._id, status: 'active' },
      { $set: { groupId } },
      expect.anything(),
    );
    expect(ctx.groups.findOneAndUpdate).toHaveBeenCalledWith(
      expect.objectContaining({ _id: groupId, activeCount: { $lt: MAX_GROUP_MEMBERS } }),
      expect.objectContaining({ $max: { freeDeliveryThresholdInr: 199 } }),
      expect.anything(),
    );
  });

  it('at 4 members every member intent becomes matched and member requests close group_full', async () => {
    const ctx = setup();
    const groupId = new Types.ObjectId();
    const { toUser, fromUser, fromIntent, toIntent, request } = wireContext(ctx, {
      toGroupId: groupId,
    });
    ctx.groups.exists.mockReturnValue({
      session: jest.fn().mockReturnValue({ exec: jest.fn().mockResolvedValue({ _id: groupId }) }),
    });
    const otherMember = new Types.ObjectId();
    const fullGroup = {
      _id: groupId,
      hostId: toUser._id,
      activeCount: MAX_GROUP_MEMBERS,
      status: 'open',
      members: [toUser._id, otherMember, new Types.ObjectId(), fromUser._id].map((userId) => ({
        userId,
        state: 'active',
      })),
    } as unknown as Group;
    ctx.groups.findOneAndUpdate.mockReturnValueOnce(leanExec(fullGroup));
    ctx.intents.find.mockReturnValueOnce(sessionLeanExec([fromIntent, toIntent]));
    const memberPending = makeRequest(new Types.ObjectId(), otherMember);
    ctx.requests.find
      .mockReturnValueOnce(sessionLeanExec([]))
      .mockReturnValueOnce(sessionLeanExec([memberPending]));

    const outcome = await ctx.service.accept(toUser, request._id, now);

    expect(outcome.group).toBe(fullGroup);
    expect(outcome.endedIntents).toEqual([fromIntent, toIntent]);
    expect(ctx.intents.updateMany).toHaveBeenCalledWith(
      { _id: { $in: [fromIntent._id, toIntent._id] }, status: 'active' },
      { $set: { status: 'matched' }, $unset: { location: 1 } },
      expect.anything(),
    );
    expect(outcome.cancelled).toEqual([
      expect.objectContaining({ _id: memberPending._id, cancelReason: 'group_full' }),
    ]);
  });

  function hostedBy(ctx: ReturnType<typeof setup>, groupId: Types.ObjectId) {
    ctx.groups.exists.mockReturnValue({
      session: jest.fn().mockReturnValue({ exec: jest.fn().mockResolvedValue({ _id: groupId }) }),
    });
  }

  it('host accepts only while still the host: hostId is in the atomic join filter', async () => {
    const ctx = setup();
    const groupId = new Types.ObjectId();
    const { toUser, request } = wireContext(ctx, { toGroupId: groupId });
    hostedBy(ctx, groupId);
    ctx.groups.findOneAndUpdate.mockReturnValueOnce(
      leanExec({ _id: groupId, hostId: toUser._id, activeCount: 3, members: [] }),
    );

    await ctx.service.accept(toUser, request._id, now);

    expect(ctx.groups.findOneAndUpdate).toHaveBeenCalledWith(
      expect.objectContaining({ _id: groupId, hostId: toUser._id }),
      expect.anything(),
      expect.anything(),
    );
  });

  it('TARGET_NOT_AVAILABLE when the host changed before the join write', async () => {
    const ctx = setup();
    const groupId = new Types.ObjectId();
    const { toUser, request } = wireContext(ctx, { toGroupId: groupId });
    hostedBy(ctx, groupId);
    ctx.groups.findOneAndUpdate.mockReturnValueOnce(leanExec(null));
    ctx.groups.findOne.mockReturnValueOnce(sessionLeanExec({ hostId: new Types.ObjectId() }));

    await expectAppCode(ctx.service.accept(toUser, request._id, now), 'TARGET_NOT_AVAILABLE');
  });

  it('TARGET_NOT_AVAILABLE when the sender is blocked with another member of the host group', async () => {
    const ctx = setup();
    const groupId = new Types.ObjectId();
    const other = new Types.ObjectId();
    const { toUser, fromUser, request } = wireContext(ctx, { toGroupId: groupId });
    hostedBy(ctx, groupId);
    ctx.groups.findById.mockReturnValue(
      sessionLeanExec({
        members: [
          { userId: toUser._id, state: 'active' },
          { userId: other, state: 'active' },
        ],
      }),
    );
    ctx.visibility.blockedBetween.mockImplementation((a: Types.ObjectId, b: Types.ObjectId) =>
      Promise.resolve(a.equals(fromUser._id) && b.equals(other)),
    );

    await expectAppCode(ctx.service.accept(toUser, request._id, now), 'TARGET_NOT_AVAILABLE');
    expect(ctx.groups.findOneAndUpdate).not.toHaveBeenCalled();
  });

  it('TARGET_NOT_AVAILABLE when a request for one group would land in another', async () => {
    const ctx = setup();
    const groupId = new Types.ObjectId();
    const { toUser, request } = wireContext(ctx, {
      toGroupId: groupId,
      requestOverrides: { groupId: new Types.ObjectId() },
    });
    hostedBy(ctx, groupId);

    await expectAppCode(ctx.service.accept(toUser, request._id, now), 'TARGET_NOT_AVAILABLE');
  });

  it('ALREADY_IN_GROUP when the receiver is in a group it does not host', async () => {
    const ctx = setup();
    const { toUser, request } = wireContext(ctx, { toGroupId: new Types.ObjectId() });
    await expectAppCode(ctx.service.accept(toUser, request._id, now), 'ALREADY_IN_GROUP');
  });

  it('throws ALREADY_IN_GROUP when claimSlot fails to claim activeGroupId', async () => {
    const ctx = setup();
    const { toUser, request } = wireContext(ctx);
    ctx.users.updateOne.mockReturnValueOnce({
      exec: jest.fn().mockResolvedValue({ modifiedCount: 0 }),
    });

    await expectAppCode(ctx.service.accept(toUser, request._id, now), 'ALREADY_IN_GROUP');
    expect(ctx.onRequestAccepted).not.toHaveBeenCalled();
    expect(ctx.timers.armHostDropout).not.toHaveBeenCalled();
  });

  it('throws GROUP_FULL when joining a group that is no longer open or already full', async () => {
    const ctx = setup();
    const existingGroupId = new Types.ObjectId();
    const { toUser, request } = wireContext(ctx, { toGroupId: existingGroupId });
    ctx.groups.exists.mockReturnValue({
      session: jest.fn().mockReturnValue({ exec: jest.fn().mockResolvedValue({}) }),
    });
    ctx.groups.findOneAndUpdate.mockReturnValueOnce(leanExec(null));

    await expectAppCode(ctx.service.accept(toUser, request._id, now), 'GROUP_FULL');
  });

  it('calls requestsService.expireDue and rethrows REQUEST_EXPIRED when request is expired', async () => {
    const ctx = setup();
    const { toUser, request } = wireContext(ctx, {
      requestOverrides: { expiresAt: new Date(now.getTime() - 1000) },
    });

    await expectAppCode(ctx.service.accept(toUser, request._id, now), 'REQUEST_EXPIRED');
    expect(ctx.requestsService.expireDue).toHaveBeenCalledWith(now, { _id: request._id });
  });

  it('throws NOT_FOUND, REQUEST_NOT_PENDING, INTENT_REQUIRED, and TARGET_NOT_AVAILABLE for invalid states', async () => {
    const ctx = setup();
    const toUser = makeUser(new Types.ObjectId());

    const notFoundErr = await expectAppCode(
      ctx.service.accept(toUser, new Types.ObjectId(), now),
      'NOT_FOUND',
    );
    expect(notFoundErr.getStatus()).toBe(HttpStatus.NOT_FOUND);

    const wired = wireContext(ctx, { requestOverrides: { status: 'declined' } });
    await expectAppCode(
      ctx.service.accept(wired.toUser, wired.request._id, now),
      'REQUEST_NOT_PENDING',
    );
  });

  it('throws TARGET_NOT_AVAILABLE when a block was made during the 60 s window', async () => {
    const ctx = setup();
    const { toUser, request, fromUser } = wireContext(ctx);
    ctx.visibility.blockedBetween.mockResolvedValueOnce(true);

    await expectAppCode(ctx.service.accept(toUser, request._id, now), 'TARGET_NOT_AVAILABLE');
    expect(ctx.visibility.blockedBetween).toHaveBeenCalledWith(fromUser._id, toUser._id);
    expect(ctx.groups.create).not.toHaveBeenCalled();
    expect(ctx.onRequestAccepted).not.toHaveBeenCalled();
  });

  it('throws TARGET_NOT_AVAILABLE when the sender was hidden by moderation', async () => {
    const ctx = setup();
    const { toUser, request, fromUser } = wireContext(ctx);
    ctx.users.findById.mockImplementation((id: Types.ObjectId) =>
      sessionLeanExec(
        id.equals(fromUser._id)
          ? { ...fromUser, moderation: { openReportCount: 3, hiddenFromNearby: true } }
          : toUser,
      ),
    );

    await expectAppCode(ctx.service.accept(toUser, request._id, now), 'TARGET_NOT_AVAILABLE');
    expect(ctx.groups.create).not.toHaveBeenCalled();
  });

  it('swallows errors from events.onRequestAccepted and still resolves with outcome', async () => {
    const ctx = setup();
    const { toUser, request } = wireContext(ctx);
    ctx.onRequestAccepted.mockRejectedValueOnce(new Error('realtime down'));

    const outcome = await ctx.service.accept(toUser, request._id, now);

    expect(outcome.request.status).toBe('accepted');
  });
});
