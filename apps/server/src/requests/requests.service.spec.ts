import { HttpStatus } from '@nestjs/common';
import { type Connection, type Model, Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { Group } from '../groups/group.schema';
import type { Intent } from '../intents/intent.schema';
import type {
  NearbyVisibilityService,
  VisibleIntent,
} from '../nearby/visibility/nearby-visibility.service';
import type { User } from '../users/user.schema';
import type { Request } from './request.schema';
import type { RequestEventsPort } from './request-events.port';
import type { RequestExpiry } from './request-expiry';
import type { ConfigService } from '@nestjs/config';
import type { Env } from '../config/env.validation';
import { GroupMembershipWriter } from './group-membership.writer';
import { RequestsService } from './requests.service';

function makeIntent(overrides: Partial<Intent> = {}): Intent {
  const now = new Date('2026-12-16T10:00:00.000Z');
  return {
    _id: new Types.ObjectId(),
    userId: new Types.ObjectId(),
    platform: 'blinkit',
    cartValueInr: 120,
    freeDeliveryGapInr: 79,
    radiusM: 500,
    groupId: null,
    status: 'active',
    expiresAt: new Date('2026-12-16T10:30:00.000Z'),
    createdAt: now,
    updatedAt: now,
    ...overrides,
  } as unknown as Intent;
}

function makeRequest(overrides: Partial<Request> = {}): Request {
  const now = new Date('2026-12-16T10:00:00.000Z');
  return {
    _id: new Types.ObjectId(),
    fromUserId: new Types.ObjectId(),
    toUserId: new Types.ObjectId(),
    fromIntentId: new Types.ObjectId(),
    toIntentId: new Types.ObjectId(),
    platform: 'blinkit',
    fromCartValueInr: 120,
    fromGapInr: 79,
    distanceM: 150,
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

function leanExec(result: unknown) {
  const query = {
    lean: jest.fn().mockReturnValue({
      exec: jest.fn().mockResolvedValue(result),
    }),
    session: jest.fn(),
  };
  query.session.mockReturnValue(query);
  return query;
}

/** A query that resolves with `exec()`, optionally after `.session(...)`. */
function execOnly(result: unknown) {
  const query = { exec: jest.fn().mockResolvedValue(result), session: jest.fn() };
  query.session.mockReturnValue(query);
  return query;
}

const ACTIVE_STANDING = {
  status: 'active',
  moderation: { openReportCount: 0, hiddenFromNearby: false },
};

function fakeConnection() {
  const session = {
    withTransaction: jest.fn(async (work: () => Promise<void>) => {
      await work();
    }),
    endSession: jest.fn().mockResolvedValue(undefined),
  };
  return { connection: { startSession: jest.fn().mockResolvedValue(session) }, session };
}

describe('RequestsService', () => {
  const now = new Date('2026-12-16T10:00:00.000Z');

  function setup() {
    const requests = {
      findOne: jest.fn().mockReturnValue(leanExec(null)),
      find: jest.fn().mockReturnValue({
        sort: jest.fn().mockReturnValue({
          limit: jest.fn().mockReturnValue(leanExec([])),
        }),
        limit: jest.fn().mockReturnValue(leanExec([])),
        ...leanExec([]),
      }),
      findOneAndUpdate: jest.fn().mockReturnValue(leanExec(null)),
      countDocuments: jest.fn().mockReturnValue(execOnly(0)),
      exists: jest.fn().mockReturnValue(execOnly(null)),
      create: jest.fn(),
      deleteOne: jest.fn().mockReturnValue(execOnly({ deletedCount: 1 })),
      updateMany: jest.fn().mockReturnValue(execOnly({ modifiedCount: 1 })),
    };
    const intents = {
      findOne: jest.fn().mockReturnValue(leanExec(null)),
      findById: jest.fn().mockReturnValue(leanExec(null)),
      find: jest.fn().mockReturnValue(leanExec([])),
      updateOne: jest.fn().mockReturnValue(execOnly({ modifiedCount: 1 })),
      updateMany: jest.fn().mockReturnValue(execOnly({ modifiedCount: 1 })),
    };
    const users = {
      findById: jest.fn().mockReturnValue(leanExec({ activeGroupId: null })),
      // Member standings for a group check: everyone asked for is active and visible by default.
      find: jest.fn((filter: { _id: { $in: Types.ObjectId[] } }) =>
        leanExec(filter._id.$in.map((_id) => ({ _id, ...ACTIVE_STANDING }))),
      ),
      updateMany: jest.fn().mockReturnValue(execOnly({ modifiedCount: 2 })),
      updateOne: jest.fn().mockReturnValue(execOnly({ modifiedCount: 1 })),
    };
    const groups = {
      exists: jest.fn().mockReturnValue(execOnly(null)),
      findById: jest.fn().mockReturnValue(leanExec(null)),
      findOne: jest.fn().mockReturnValue(leanExec(null)),
      findOneAndUpdate: jest.fn().mockReturnValue(leanExec(null)),
    };
    const visibility = {
      visibleTo: jest.fn().mockResolvedValue([]),
      excludedUserIdsFor: jest.fn().mockResolvedValue(new Set<string>()),
    };
    const onRequestCreated = jest.fn().mockResolvedValue(undefined);
    const onRequestResolved = jest.fn().mockResolvedValue(undefined);
    const onRequestAccepted = jest.fn().mockResolvedValue(undefined);
    const events: RequestEventsPort = {
      onRequestCreated,
      onRequestResolved,
      onRequestAccepted,
    };
    const expiry = {
      setHandler: jest.fn(),
      schedule: jest.fn(),
    };

    const { connection, session } = fakeConnection();
    const service = new RequestsService(
      connection as unknown as Connection,
      requests as unknown as Model<Request>,
      intents as unknown as Model<Intent>,
      users as unknown as Model<User>,
      groups as unknown as Model<Group>,
      visibility as unknown as NearbyVisibilityService,
      events,
      expiry as unknown as RequestExpiry,
      new GroupMembershipWriter(
        groups as unknown as Model<Group>,
        intents as unknown as Model<Intent>,
        users as unknown as Model<User>,
        requests as unknown as Model<Request>,
        { get: () => 25 } as unknown as ConfigService<Env, true>,
      ),
    );

    return {
      service,
      requests,
      intents,
      users,
      groups,
      visibility,
      onRequestCreated,
      onRequestResolved,
      onRequestAccepted,
      expiry,
      session,
    };
  }

  async function expectAppCode(promise: Promise<unknown>, code: string, status?: number) {
    const err = await promise.catch((e: unknown) => e);
    expect(err).toBeInstanceOf(AppException);
    expect((err as AppException).code).toBe(code);
    if (status !== undefined) expect((err as AppException).getStatus()).toBe(status);
    return err as AppException;
  }

  describe('send', () => {
    function setupHappySend(ctx: ReturnType<typeof setup>, options?: { groupId?: Types.ObjectId }) {
      const senderId = new Types.ObjectId();
      const targetUserId = new Types.ObjectId();
      const sender = {
        _id: senderId,
        activeGroupId: null,
        moderation: { openReportCount: 0, hiddenFromNearby: false },
      } as unknown as User;
      const fromIntent = makeIntent({ userId: senderId });
      const targetIntent = makeIntent({ userId: targetUserId, cartValueInr: 60 });
      const created = makeRequest({
        fromUserId: senderId,
        toUserId: targetUserId,
        fromIntentId: fromIntent._id,
        toIntentId: targetIntent._id,
        groupId: options?.groupId ?? null,
      });

      ctx.intents.findOne.mockReturnValue(leanExec(fromIntent));
      ctx.intents.findById.mockReturnValue(leanExec(targetIntent));
      ctx.visibility.visibleTo.mockResolvedValue([
        {
          intent: targetIntent,
          rawDistanceM: 152,
          distanceM: 150,
        } satisfies VisibleIntent,
      ]);
      ctx.requests.create.mockResolvedValue([{ toObject: () => created }]);

      return { sender, fromIntent, targetIntent, created };
    }

    it('creates pending request, schedules expiry, and emits onRequestCreated on happy path', async () => {
      const ctx = setup();
      const { sender, targetIntent, created } = setupHappySend(ctx);

      const result = await ctx.service.send(sender, targetIntent._id, now);

      expect(result).toBe(created);
      expect(ctx.expiry.schedule).toHaveBeenCalledWith(
        created._id.toHexString(),
        created.expiresAt,
      );
      expect(ctx.onRequestCreated).toHaveBeenCalledWith(created);
    });

    it('throws INTENT_REQUIRED when sender has no live intent', async () => {
      const ctx = setup();
      const sender = { _id: new Types.ObjectId() } as unknown as User;

      await expectAppCode(ctx.service.send(sender, new Types.ObjectId(), now), 'INTENT_REQUIRED');
    });

    it('throws TARGET_NOT_AVAILABLE when target is missing, self, or not visible', async () => {
      const ctx = setup();
      const { sender, fromIntent, targetIntent } = setupHappySend(ctx);

      ctx.intents.findById.mockReturnValueOnce(leanExec(null));
      await expectAppCode(ctx.service.send(sender, targetIntent._id, now), 'TARGET_NOT_AVAILABLE');

      ctx.intents.findById.mockReturnValueOnce(leanExec(fromIntent));
      await expectAppCode(ctx.service.send(sender, fromIntent._id, now), 'TARGET_NOT_AVAILABLE');

      ctx.visibility.visibleTo.mockResolvedValueOnce([]);
      await expectAppCode(ctx.service.send(sender, targetIntent._id, now), 'TARGET_NOT_AVAILABLE');
    });

    it('throws REQUEST_RATE_LIMITED when 20+ sends occurred in the last hour', async () => {
      const ctx = setup();
      const { sender, targetIntent } = setupHappySend(ctx);
      const recent = Array.from({ length: 20 }, () => ({
        createdAt: new Date(now.getTime() - 10_000),
      }));
      ctx.requests.find.mockImplementation((filter: Record<string, unknown>) => {
        if ('createdAt' in filter) {
          return {
            sort: jest.fn().mockReturnValue({ limit: jest.fn().mockReturnValue(leanExec(recent)) }),
          };
        }
        return { limit: jest.fn().mockReturnValue(leanExec([])) };
      });

      await expectAppCode(
        ctx.service.send(sender, targetIntent._id, now),
        'REQUEST_RATE_LIMITED',
        HttpStatus.TOO_MANY_REQUESTS,
      );
    });

    it('throws REQUEST_LIMIT_REACHED when 3+ outgoing requests are pending', async () => {
      const ctx = setup();
      const { sender, targetIntent } = setupHappySend(ctx);
      ctx.requests.countDocuments.mockReturnValueOnce(execOnly(3));

      await expectAppCode(ctx.service.send(sender, targetIntent._id, now), 'REQUEST_LIMIT_REACHED');
    });

    it('throws REQUEST_ALREADY_PENDING on reverse pending pair or duplicate key 11000', async () => {
      const ctx = setup();
      const { sender, targetIntent } = setupHappySend(ctx);

      ctx.requests.exists.mockReturnValueOnce(execOnly({ _id: new Types.ObjectId() }));
      await expectAppCode(
        ctx.service.send(sender, targetIntent._id, now),
        'REQUEST_ALREADY_PENDING',
      );

      ctx.requests.create.mockRejectedValueOnce({ code: 11000 });
      await expectAppCode(
        ctx.service.send(sender, targetIntent._id, now),
        'REQUEST_ALREADY_PENDING',
      );
    });

    it('locks both users and runs limits + insert inside one transaction', async () => {
      const ctx = setup();
      const { sender, targetIntent } = setupHappySend(ctx);

      await ctx.service.send(sender, targetIntent._id, now);

      expect(ctx.session.withTransaction).toHaveBeenCalledTimes(1);
      expect(ctx.users.updateMany).toHaveBeenCalledWith(
        { _id: { $in: [sender._id, targetIntent.userId] } },
        { $inc: { requestLockSeq: 1 } },
      );
      expect(ctx.requests.create).toHaveBeenCalledWith(
        [expect.objectContaining({ status: 'pending' })],
        { session: ctx.session },
      );
      expect(ctx.session.endSession).toHaveBeenCalled();
    });

    it('throws TARGET_NOT_AVAILABLE when the sender is hidden by moderation', async () => {
      const ctx = setup();
      const { sender, targetIntent } = setupHappySend(ctx);
      const hidden = {
        ...sender,
        moderation: { openReportCount: 3, hiddenFromNearby: true },
      } as unknown as User;

      await expectAppCode(ctx.service.send(hidden, targetIntent._id, now), 'TARGET_NOT_AVAILABLE');
      expect(ctx.requests.create).not.toHaveBeenCalled();
    });

    it('snapshots the sender platform, cart and gap', async () => {
      const ctx = setup();
      const { sender, targetIntent, fromIntent } = setupHappySend(ctx);

      await ctx.service.send(sender, targetIntent._id, now);

      expect(ctx.requests.create).toHaveBeenCalledWith(
        [
          expect.objectContaining({
            platform: 'blinkit',
            fromCartValueInr: fromIntent.cartValueInr,
            fromGapInr: fromIntent.freeDeliveryGapInr,
            groupId: null,
            distanceM: 150,
          }),
        ],
        expect.anything(),
      );
    });

    function groupTarget(
      ctx: ReturnType<typeof setup>,
      group: Partial<Group> & { _id: Types.ObjectId },
    ) {
      const happy = setupHappySend(ctx);
      const target = makeIntent({ ...happy.targetIntent, groupId: group._id });
      const fullGroup = {
        status: 'host_needed',
        activeCount: 2,
        hostId: null,
        freeDeliveryThresholdInr: 199,
        members: [{ userId: target.userId, state: 'active', shareInr: 60 }],
        ...group,
      };
      ctx.intents.findById.mockImplementation((id: Types.ObjectId) =>
        leanExec(id.equals(happy.fromIntent._id) ? happy.fromIntent : target),
      );
      ctx.visibility.visibleTo.mockResolvedValue([
        { intent: target, rawDistanceM: 100, distanceM: 100 },
      ]);
      ctx.groups.findById.mockReturnValue(leanExec(fullGroup));
      return { ...happy, target, group: fullGroup };
    }

    it('joins a hostless group immediately: accepted, joinedImmediately, no pending slot used', async () => {
      const ctx = setup();
      const groupId = new Types.ObjectId();
      const { sender, target, fromIntent } = groupTarget(ctx, { _id: groupId });
      // Even with 3 pending outgoing, an immediate join goes through.
      ctx.requests.countDocuments.mockReturnValue(execOnly(3));
      const joined = { _id: groupId, activeCount: 3, members: [], hostId: null };
      ctx.groups.findOneAndUpdate.mockReturnValue(leanExec(joined));
      const accepted = makeRequest({ status: 'accepted', joinedImmediately: true, groupId });
      ctx.requests.create.mockResolvedValue([{ toObject: () => accepted }]);

      const result = await ctx.service.send(sender, target._id, now);

      expect(result).toBe(accepted);
      expect(ctx.requests.create).toHaveBeenCalledWith(
        [
          expect.objectContaining({
            status: 'accepted',
            joinedImmediately: true,
            groupId,
            toIntentId: target._id,
            fromCartValueInr: fromIntent.cartValueInr,
          }),
        ],
        { session: ctx.session },
      );
      expect(ctx.users.updateOne).toHaveBeenCalledWith(
        { _id: sender._id, activeGroupId: null, status: 'active' },
        { $set: { activeGroupId: groupId } },
        expect.anything(),
      );
      expect(ctx.intents.updateOne).toHaveBeenCalledWith(
        { _id: fromIntent._id, status: 'active' },
        { $set: { groupId } },
        expect.anything(),
      );
      expect(ctx.onRequestAccepted).toHaveBeenCalledWith(
        expect.objectContaining({ request: accepted, group: joined, endedIntents: [] }),
      );
      expect(ctx.onRequestCreated).not.toHaveBeenCalled();
      expect(ctx.expiry.schedule).not.toHaveBeenCalled();
    });

    it('an immediate join still honours the hourly send limit', async () => {
      const ctx = setup();
      const { sender, target } = groupTarget(ctx, { _id: new Types.ObjectId() });
      const recent = Array.from({ length: 20 }, () => ({
        createdAt: new Date(now.getTime() - 10_000),
      }));
      ctx.requests.find.mockImplementation((filter: Record<string, unknown>) => ({
        sort: jest.fn().mockReturnValue({
          limit: jest.fn().mockReturnValue(leanExec('createdAt' in filter ? recent : [])),
        }),
        limit: jest.fn().mockReturnValue(leanExec([])),
        ...leanExec([]),
      }));

      await expectAppCode(ctx.service.send(sender, target._id, now), 'REQUEST_RATE_LIMITED');
      expect(ctx.groups.findOneAndUpdate).not.toHaveBeenCalled();
    });

    it('a join that fills the group to 4 matches every member intent and closes member requests', async () => {
      const ctx = setup();
      const groupId = new Types.ObjectId();
      const { sender, target, fromIntent } = groupTarget(ctx, { _id: groupId, activeCount: 3 });
      const memberId = new Types.ObjectId();
      const full = {
        _id: groupId,
        activeCount: 4,
        hostId: null,
        members: [memberId, target.userId, new Types.ObjectId(), sender._id].map((userId) => ({
          userId,
          state: 'active',
        })),
      };
      ctx.groups.findOneAndUpdate.mockReturnValue(leanExec(full));
      ctx.intents.find.mockReturnValue(leanExec([fromIntent, target]));
      const pendingToMember = makeRequest({ toUserId: memberId });
      ctx.requests.find
        .mockReturnValueOnce({ limit: jest.fn().mockReturnValue(leanExec([])) })
        .mockReturnValueOnce({
          sort: jest.fn().mockReturnValue({ limit: jest.fn().mockReturnValue(leanExec([])) }),
        })
        .mockReturnValueOnce(leanExec([]))
        .mockReturnValueOnce(leanExec([pendingToMember]));
      ctx.requests.create.mockResolvedValue([{ toObject: () => makeRequest({ groupId }) }]);

      await ctx.service.send(sender, target._id, now);

      expect(ctx.intents.updateMany).toHaveBeenCalledWith(
        { _id: { $in: [fromIntent._id, target._id] }, status: 'active' },
        { $set: { status: 'matched' }, $unset: { location: 1 } },
        expect.anything(),
      );
      expect(ctx.onRequestAccepted).toHaveBeenCalledWith(
        expect.objectContaining({
          endedIntents: [fromIntent, target],
          cancelled: [expect.objectContaining({ cancelReason: 'group_full' })],
        }),
      );
    });

    it('GROUP_FULL when the hostless group fills during the join', async () => {
      const ctx = setup();
      const { sender, target } = groupTarget(ctx, { _id: new Types.ObjectId() });
      ctx.groups.findOneAndUpdate.mockReturnValue(leanExec(null));

      await expectAppCode(ctx.service.send(sender, target._id, now), 'GROUP_FULL');
      expect(ctx.requests.create).not.toHaveBeenCalled();
    });

    it('GROUP_FULL for a group already at 4, ALREADY_IN_GROUP when I am in another group', async () => {
      const ctx = setup();
      const { sender, target } = groupTarget(ctx, { _id: new Types.ObjectId(), activeCount: 4 });
      await expectAppCode(ctx.service.send(sender, target._id, now), 'GROUP_FULL');

      const inGroup = { ...sender, activeGroupId: new Types.ObjectId() } as unknown as User;
      await expectAppCode(ctx.service.send(inGroup, target._id, now), 'ALREADY_IN_GROUP');
    });

    it('TARGET_NOT_AVAILABLE when the immediate-join target left the group meanwhile', async () => {
      const ctx = setup();
      const { sender, target } = groupTarget(ctx, { _id: new Types.ObjectId() });
      ctx.intents.findById
        .mockReturnValueOnce(leanExec(target))
        .mockReturnValueOnce(leanExec({ ...target, groupId: null }));

      await expectAppCode(ctx.service.send(sender, target._id, now), 'TARGET_NOT_AVAILABLE');
    });

    it('hides a group when any member is blocked or hidden for me', async () => {
      const ctx = setup();
      const blocked = new Types.ObjectId();
      const { sender, target } = groupTarget(ctx, {
        _id: new Types.ObjectId(),
        members: [{ userId: blocked, state: 'active' } as unknown as Group['members'][number]],
      });
      ctx.visibility.excludedUserIdsFor.mockResolvedValue(new Set([blocked.toHexString()]));

      await expectAppCode(ctx.service.send(sender, target._id, now), 'TARGET_NOT_AVAILABLE');
    });

    it.each([
      ['moderation-hidden', { ...ACTIVE_STANDING, moderation: { hiddenFromNearby: true } }],
      ['suspended', { ...ACTIVE_STANDING, status: 'suspended' }],
    ])('hides a group (TARGET_NOT_AVAILABLE) when a member is %s', async (_label, standing) => {
      const ctx = setup();
      const bad = new Types.ObjectId();
      const { sender, target } = groupTarget(ctx, {
        _id: new Types.ObjectId(),
        members: [
          { userId: new Types.ObjectId(), state: 'active' },
          { userId: bad, state: 'active' },
        ] as unknown as Group['members'],
      });
      ctx.users.find.mockImplementation((filter: { _id: { $in: Types.ObjectId[] } }) =>
        leanExec(
          filter._id.$in.map((_id) => ({
            _id,
            ...(_id.equals(bad) ? standing : ACTIVE_STANDING),
          })),
        ),
      );

      await expectAppCode(ctx.service.send(sender, target._id, now), 'TARGET_NOT_AVAILABLE');
      expect(ctx.groups.findOneAndUpdate).not.toHaveBeenCalled();
    });

    it('re-checks blocks with every member inside the join transaction', async () => {
      const ctx = setup();
      const other = new Types.ObjectId();
      const { sender, target } = groupTarget(ctx, {
        _id: new Types.ObjectId(),
        members: [{ userId: other, state: 'active' }] as unknown as Group['members'],
      });
      // Not blocked when routing, blocked by the time the transaction runs.
      ctx.visibility.excludedUserIdsFor
        .mockResolvedValueOnce(new Set<string>())
        .mockResolvedValueOnce(new Set([other.toHexString()]));

      await expectAppCode(ctx.service.send(sender, target._id, now), 'TARGET_NOT_AVAILABLE');
      expect(ctx.groups.findById).toHaveBeenLastCalledWith(target.groupId);
      expect(ctx.groups.findOneAndUpdate).not.toHaveBeenCalled();
    });

    it('INTENT_REQUIRED when my own intent ended before the join transaction', async () => {
      const ctx = setup();
      const { sender, target, fromIntent } = groupTarget(ctx, { _id: new Types.ObjectId() });
      ctx.intents.findById.mockImplementation((id: Types.ObjectId) =>
        leanExec(id.equals(fromIntent._id) ? { ...fromIntent, status: 'cancelled' } : target),
      );

      await expectAppCode(ctx.service.send(sender, target._id, now), 'INTENT_REQUIRED');
      expect(ctx.groups.findOneAndUpdate).not.toHaveBeenCalled();
    });

    it('an immediate join only matches a group that still has no host', async () => {
      const ctx = setup();
      const groupId = new Types.ObjectId();
      const { sender, target } = groupTarget(ctx, { _id: groupId });
      ctx.groups.findOneAndUpdate.mockReturnValue(
        leanExec({ _id: groupId, activeCount: 3, members: [], hostId: null }),
      );
      ctx.requests.create.mockResolvedValue([{ toObject: () => makeRequest({ groupId }) }]);

      await ctx.service.send(sender, target._id, now);

      expect(ctx.groups.findOneAndUpdate).toHaveBeenCalledWith(
        expect.objectContaining({ _id: groupId, hostId: null }),
        expect.anything(),
        expect.anything(),
      );
    });

    it('falls back to a pending request to the host when a host is chosen during the join', async () => {
      const ctx = setup();
      const groupId = new Types.ObjectId();
      const hostId = new Types.ObjectId();
      const { sender, target, fromIntent } = groupTarget(ctx, { _id: groupId });
      ctx.groups.findOneAndUpdate.mockReturnValue(leanExec(null));
      ctx.groups.findOne.mockReturnValue(leanExec({ hostId }));
      const hostIntent = makeIntent({ userId: hostId, groupId });
      ctx.intents.findOne
        .mockReturnValueOnce(leanExec(fromIntent))
        .mockReturnValueOnce(leanExec(hostIntent));
      const created = makeRequest({ toUserId: hostId, groupId });
      ctx.requests.create.mockResolvedValue([{ toObject: () => created }]);

      const result = await ctx.service.send(sender, target._id, now);

      expect(result).toBe(created);
      expect(ctx.requests.create).toHaveBeenLastCalledWith(
        [expect.objectContaining({ status: 'pending', toUserId: hostId, groupId })],
        { session: ctx.session },
      );
      expect(ctx.onRequestAccepted).not.toHaveBeenCalled();
      expect(ctx.onRequestCreated).toHaveBeenCalledWith(created);
    });

    it('TARGET_NOT_AVAILABLE (no fallback) when the guarded join misses a hostless group', async () => {
      const ctx = setup();
      const { sender, target } = groupTarget(ctx, { _id: new Types.ObjectId() });
      ctx.groups.findOneAndUpdate.mockReturnValue(leanExec(null));
      ctx.groups.findOne.mockReturnValue(leanExec({ hostId: null }));

      await expectAppCode(ctx.service.send(sender, target._id, now), 'TARGET_NOT_AVAILABLE');
    });

    it('routes a request for a hosted group to the host as a pending request', async () => {
      const ctx = setup();
      const groupId = new Types.ObjectId();
      const hostId = new Types.ObjectId();
      const { sender, target } = groupTarget(ctx, { _id: groupId, hostId, status: 'open' });
      const hostIntent = makeIntent({ userId: hostId, groupId });
      ctx.intents.findOne
        .mockReturnValueOnce(leanExec(makeIntent({ userId: sender._id })))
        .mockReturnValueOnce(leanExec(hostIntent));
      const created = makeRequest({ toUserId: hostId, groupId });
      ctx.requests.create.mockResolvedValue([{ toObject: () => created }]);

      await ctx.service.send(sender, target._id, now);

      expect(ctx.requests.create).toHaveBeenCalledWith(
        [
          expect.objectContaining({
            status: 'pending',
            toUserId: hostId,
            toIntentId: hostIntent._id,
            groupId,
          }),
        ],
        { session: ctx.session },
      );
      expect(ctx.onRequestCreated).toHaveBeenCalledWith(created);
    });

    it("asks the host through the member's find-more search when the host's own search ended", async () => {
      const ctx = setup();
      const groupId = new Types.ObjectId();
      const hostId = new Types.ObjectId();
      const { sender, target } = groupTarget(ctx, { _id: groupId, hostId, status: 'open' });
      ctx.intents.findOne
        .mockReturnValueOnce(leanExec(makeIntent({ userId: sender._id })))
        .mockReturnValueOnce(leanExec(null));
      const created = makeRequest({ toUserId: hostId, groupId });
      ctx.requests.create.mockResolvedValue([{ toObject: () => created }]);

      await ctx.service.send(sender, target._id, now);

      expect(ctx.requests.create).toHaveBeenCalledWith(
        [expect.objectContaining({ toUserId: hostId, toIntentId: target._id, groupId })],
        { session: ctx.session },
      );
    });

    it('lets a host recruit a person, and GROUP_FULL when the host group has no room', async () => {
      const ctx = setup();
      const { targetIntent } = setupHappySend(ctx);
      const groupId = new Types.ObjectId();
      const host = {
        _id: new Types.ObjectId(),
        activeGroupId: groupId,
        moderation: { openReportCount: 0, hiddenFromNearby: false },
      } as unknown as User;
      ctx.groups.exists
        .mockReturnValueOnce(execOnly({ _id: groupId }))
        .mockReturnValueOnce(execOnly({ _id: groupId }))
        .mockReturnValueOnce(execOnly({ _id: groupId }))
        .mockReturnValueOnce(execOnly(null));

      await ctx.service.send(host, targetIntent._id, now);
      expect(ctx.requests.create).toHaveBeenCalledWith(
        [expect.objectContaining({ groupId, status: 'pending' })],
        expect.anything(),
      );
      await expectAppCode(ctx.service.send(host, targetIntent._id, now), 'GROUP_FULL');
    });

    it('a group member who is not host cannot send to a person', async () => {
      const ctx = setup();
      const { sender, targetIntent } = setupHappySend(ctx);
      const member = { ...sender, activeGroupId: new Types.ObjectId() } as unknown as User;
      await expectAppCode(ctx.service.send(member, targetIntent._id, now), 'ALREADY_IN_GROUP');
    });

    it('TARGET_NOT_AVAILABLE when the target group no longer exists', async () => {
      const ctx = setup();
      const { sender, target } = groupTarget(ctx, { _id: new Types.ObjectId() });
      ctx.groups.findById.mockReturnValue(leanExec(null));
      await expectAppCode(ctx.service.send(sender, target._id, now), 'TARGET_NOT_AVAILABLE');
    });
  });

  describe('decline and cancel', () => {
    it('declines own pending request and notifies resolved', async () => {
      const ctx = setup();
      const receiver = { _id: new Types.ObjectId() } as unknown as User;
      const declined = makeRequest({ toUserId: receiver._id, status: 'declined' });
      ctx.requests.findOneAndUpdate.mockReturnValueOnce(leanExec(declined));

      const result = await ctx.service.decline(receiver, declined._id, now);

      expect(result).toBe(declined);
      expect(ctx.onRequestResolved).toHaveBeenCalledWith(declined);
    });

    it('cancels own pending request with sender_cancelled reason', async () => {
      const ctx = setup();
      const sender = { _id: new Types.ObjectId() } as unknown as User;
      const cancelled = makeRequest({
        fromUserId: sender._id,
        status: 'cancelled',
        cancelReason: 'sender_cancelled',
      });
      ctx.requests.findOneAndUpdate.mockReturnValueOnce(leanExec(cancelled));

      const result = await ctx.service.cancel(sender, cancelled._id, now);

      expect(result).toBe(cancelled);
      expect(ctx.onRequestResolved).toHaveBeenCalledWith(cancelled);
    });

    it('throws NOT_FOUND when cancelling another users request or missing request', async () => {
      const ctx = setup();
      const user = { _id: new Types.ObjectId() } as unknown as User;

      await expectAppCode(
        ctx.service.cancel(user, new Types.ObjectId(), now),
        'NOT_FOUND',
        HttpStatus.NOT_FOUND,
      );
    });

    it('throws REQUEST_NOT_PENDING when request was already declined/accepted', async () => {
      const ctx = setup();
      const user = { _id: new Types.ObjectId() } as unknown as User;
      const existing = makeRequest({ fromUserId: user._id, status: 'accepted' });
      ctx.requests.findOne.mockReturnValueOnce(leanExec(existing));

      await expectAppCode(ctx.service.cancel(user, existing._id, now), 'REQUEST_NOT_PENDING');
    });

    it('throws REQUEST_EXPIRED and triggers expireDue when pending request is past expiresAt', async () => {
      const ctx = setup();
      const user = { _id: new Types.ObjectId() } as unknown as User;
      const existing = makeRequest({ fromUserId: user._id, status: 'pending' });
      ctx.requests.findOne.mockReturnValueOnce(leanExec(existing));

      await expectAppCode(ctx.service.cancel(user, existing._id, now), 'REQUEST_EXPIRED');
    });
  });

  describe('expireDue and cancelForIntent', () => {
    it('expireDue transitions overdue pending requests idempotently and swallows event errors', async () => {
      const ctx = setup();
      const id1 = new Types.ObjectId();
      const id2 = new Types.ObjectId();
      const expired1 = makeRequest({ _id: id1, status: 'expired' });
      ctx.requests.find.mockReturnValueOnce({
        limit: jest.fn().mockReturnValue(leanExec([{ _id: id1 }, { _id: id2 }])),
      });
      ctx.requests.findOneAndUpdate
        .mockReturnValueOnce(leanExec(expired1))
        .mockReturnValueOnce(leanExec(null));
      ctx.onRequestResolved.mockRejectedValueOnce(new Error('notify failed'));

      const result = await ctx.service.expireDue(now);

      expect(result).toEqual([expired1]);
      expect(ctx.onRequestResolved).toHaveBeenCalledTimes(1);
    });

    it('cancelForIntent cancels all pending requests referencing the intent', async () => {
      const ctx = setup();
      const intentId = new Types.ObjectId();
      const reqId = new Types.ObjectId();
      const cancelled = makeRequest({
        _id: reqId,
        status: 'cancelled',
        cancelReason: 'intent_ended',
      });
      ctx.requests.find.mockReturnValueOnce(leanExec([{ _id: reqId }]));
      ctx.requests.findOneAndUpdate.mockReturnValueOnce(leanExec(cancelled));

      const result = await ctx.service.cancelForIntent(intentId, now);

      expect(result).toEqual([cancelled]);
      expect(ctx.requests.find).toHaveBeenCalledWith(
        { $or: [{ fromIntentId: intentId }, { toIntentId: intentId }], status: 'pending' },
        { _id: 1 },
      );
      expect(ctx.onRequestResolved).toHaveBeenCalledWith(cancelled);
    });
  });

  describe('getForUser and list', () => {
    it('getForUser returns found request and throws NOT_FOUND otherwise', async () => {
      const ctx = setup();
      const user = { _id: new Types.ObjectId() } as unknown as User;
      const req = makeRequest({ fromUserId: user._id });

      ctx.requests.findOne.mockReturnValueOnce(leanExec(req));
      await expect(ctx.service.getForUser(user, req._id)).resolves.toBe(req);

      ctx.requests.findOne.mockReturnValueOnce(leanExec(null));
      await expectAppCode(ctx.service.getForUser(user, req._id), 'NOT_FOUND', HttpStatus.NOT_FOUND);
    });

    it('list filters by direction and optional status', async () => {
      const ctx = setup();
      const user = { _id: new Types.ObjectId() } as unknown as User;
      const req = makeRequest({ toUserId: user._id });
      const limitMock = jest.fn().mockReturnValue(leanExec([req]));
      const sortMock = jest.fn().mockReturnValue({ limit: limitMock });
      ctx.requests.find.mockReturnValueOnce({ sort: sortMock });

      const result = await ctx.service.list(user, 'in', 'pending');

      expect(result).toEqual([req]);
      expect(ctx.requests.find).toHaveBeenCalledWith({ toUserId: user._id, status: 'pending' });
      expect(sortMock).toHaveBeenCalledWith({ createdAt: -1 });
      expect(limitMock).toHaveBeenCalledWith(50);
    });
  });
});
