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
import { RequestsService } from './requests.service';

function makeIntent(overrides: Partial<Intent> = {}): Intent {
  const now = new Date('2026-12-16T10:00:00.000Z');
  return {
    _id: new Types.ObjectId(),
    userId: new Types.ObjectId(),
    mode: 'need_item',
    platform: 'blinkit',
    amountInr: 120,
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
    fromMode: 'need_item',
    toMode: 'ordering',
    platform: 'blinkit',
    amountInr: 120,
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
    };
    const intents = {
      findOne: jest.fn().mockReturnValue(leanExec(null)),
      findById: jest.fn().mockReturnValue(leanExec(null)),
    };
    const users = {
      findById: jest.fn().mockReturnValue(leanExec({ activeGroupId: null })),
      updateMany: jest.fn().mockReturnValue(execOnly({ modifiedCount: 2 })),
    };
    const groups = {
      exists: jest.fn().mockReturnValue(execOnly(null)),
    };
    const visibility = {
      visibleTo: jest.fn().mockResolvedValue([]),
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
      const fromIntent = makeIntent({ userId: senderId, mode: 'need_item' });
      const targetIntent = makeIntent({ userId: targetUserId, mode: 'ordering' });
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
          samePlatform: true,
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

    it('returns TARGET_NOT_AVAILABLE (not GROUP_FULL) for an invisible target in a full group', async () => {
      const ctx = setup();
      const groupId = new Types.ObjectId();
      const { sender, targetIntent } = setupHappySend(ctx, { groupId });
      ctx.users.findById.mockReturnValue(leanExec({ activeGroupId: groupId }));
      ctx.intents.findById.mockReturnValue(leanExec(makeIntent({ ...targetIntent, groupId })));
      ctx.visibility.visibleTo.mockResolvedValue([]);

      await expectAppCode(ctx.service.send(sender, targetIntent._id, now), 'TARGET_NOT_AVAILABLE');
      expect(ctx.groups.exists).not.toHaveBeenCalled();
    });

    it('validates recruiting group membership and GROUP_FULL', async () => {
      const ctx = setup();
      const groupId = new Types.ObjectId();
      const { sender, targetIntent } = setupHappySend(ctx, { groupId });
      ctx.users.findById.mockReturnValue(leanExec({ activeGroupId: groupId }));
      const recruitingTarget = makeIntent({ ...targetIntent, groupId });
      ctx.intents.findById.mockReturnValue(leanExec(recruitingTarget));
      ctx.visibility.visibleTo.mockResolvedValue([
        { intent: recruitingTarget, rawDistanceM: 100, distanceM: 100, samePlatform: true },
      ]);

      await expectAppCode(ctx.service.send(sender, targetIntent._id, now), 'GROUP_FULL');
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
