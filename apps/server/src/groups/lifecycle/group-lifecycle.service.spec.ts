import { HttpStatus } from '@nestjs/common';
import { Types } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import type { User } from '../../users/user.schema';
import type { GroupDecision } from '../group-mutator';
import type { Group, GroupMemberDoc } from '../group.schema';
import { groupFixture, memberFixture, paymentFixture } from '../testing/group.fixtures';
import { GroupLifecycleService } from './group-lifecycle.service';

const NOW = new Date('2026-12-18T21:00:00.000Z');

function makeUser(id: Types.ObjectId, activeGroupId: Types.ObjectId | null = null): User {
  return {
    _id: id,
    firebaseUid: `uid-${id.toHexString()}`,
    name: 'Test User',
    status: 'active',
    activeGroupId,
  } as unknown as User;
}

function leanExec(result: unknown) {
  return { lean: () => ({ exec: () => Promise.resolve(result) }) };
}

function hostMember(): GroupMemberDoc {
  return memberFixture({ role: 'host', payment: paymentFixture({ status: 'not_applicable' }) });
}

/** Every collaborator mocked; `mutate` runs the real decision against `group` (one attempt). */
function setup(group: Group, afterWrite: Group = group) {
  const events: string[] = [];
  const session = { id: 'session-1' };
  const endSession = jest.fn().mockResolvedValue(undefined);
  const withTransaction = jest.fn(async (work: () => Promise<void>) => {
    events.push('tx:start');
    await work();
    events.push('tx:commit');
  });
  const connection = {
    startSession: jest.fn().mockResolvedValue({ ...session, withTransaction, endSession }),
  };
  const groups = { findById: jest.fn(() => leanExec(group)) };
  const users = {
    updateOne: jest.fn(() => ({
      exec: () => {
        events.push('users.updateOne');
        return Promise.resolve({ modifiedCount: 1 });
      },
    })),
  };
  const liveIntent = { _id: new Types.ObjectId(), groupId: group._id, status: 'active' };
  const intentsSession = jest.fn(() => leanExec([liveIntent]));
  const intents = {
    find: jest.fn(() => ({ session: intentsSession })),
    updateMany: jest.fn(() => ({ exec: () => Promise.resolve({ modifiedCount: 1 }) })),
  };
  const mutator = {
    mutate: jest.fn((_groupId: Types.ObjectId, userId: Types.ObjectId, decide: GroupDecision) => {
      const me = group.members.find((m) => m.state === 'active' && m.userId.equals(userId));
      if (me === undefined) throw new Error('not a member');
      const write = decide(group, me);
      events.push('mutate');
      return Promise.resolve({ group: write === null ? group : afterWrite, changed: !!write });
    }),
    publish: jest.fn(() => {
      events.push('publish');
      return Promise.resolve();
    }),
  };
  const closer = { close: jest.fn() };
  const emitter = { leaveGroupRoom: jest.fn(() => events.push('leaveGroupRoom')) };
  const timers = { armHostDropout: jest.fn(), disarm: jest.fn() };
  const intentEvents = { onIntentStopped: jest.fn().mockResolvedValue(undefined) };
  const systemMessages = {
    post: jest.fn((_groupId: Types.ObjectId, key: string) => {
      events.push(`system:${key}`);
      return Promise.resolve({});
    }),
  };
  const refundReminders = {
    remindHost: jest.fn(() => {
      events.push('refund push');
      return Promise.resolve();
    }),
  };

  const service = new GroupLifecycleService(
    connection as never,
    groups as never,
    users as never,
    intents as never,
    mutator as never,
    closer as never,
    emitter as never,
    timers as never,
    intentEvents as never,
    systemMessages as never,
    refundReminders as never,
  );
  return {
    service,
    events,
    connection,
    endSession,
    users,
    intents,
    intentsSession,
    liveIntent,
    mutator,
    closer,
    emitter,
    timers,
    intentEvents,
    systemMessages,
    refundReminders,
  };
}

describe('GroupLifecycleService', () => {
  describe('closeGroup', () => {
    it('throws GROUP_NOT_HOST_NEEDED when the group is open', async () => {
      const host = hostMember();
      const joiner = memberFixture();
      const group = groupFixture({ status: 'open', hostId: host.userId, members: [host, joiner] });
      const { service } = setup(group);

      await expect(
        service.closeGroup(makeUser(joiner.userId), group._id, NOW),
      ).rejects.toMatchObject({ code: 'GROUP_NOT_HOST_NEEDED' });
    });

    it('closes a host_needed group as host_left and disarms its timers', async () => {
      const group = groupFixture({ status: 'host_needed' });
      const ctx = setup(group);
      ctx.closer.close.mockResolvedValue({
        group: { ...group, status: 'closed' },
        reason: 'host_left',
        ratingPromptIds: new Map(),
        endedIntents: [],
      });
      const [m1] = group.members;
      if (m1 === undefined) throw new Error('fixture');

      await ctx.service.closeGroup(makeUser(m1.userId), group._id, NOW);

      expect(ctx.closer.close).toHaveBeenCalledWith(
        group._id,
        'host_left',
        { status: 'host_needed' },
        NOW,
      );
      expect(ctx.timers.disarm).toHaveBeenCalledWith(group._id.toHexString());
    });
  });

  describe('leaveGroup', () => {
    function openGroupOfThree(joinerPayments: GroupMemberDoc['payment']['status'][]) {
      const host = hostMember();
      const joiners = joinerPayments.map((status) =>
        memberFixture({ payment: paymentFixture({ status, method: null }) }),
      );
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        hostUpiId: 'host@upi',
        hostNeededSince: null,
        members: [host, ...joiners],
        version: 5,
      });
      const afterHostLeft: Group = {
        ...group,
        status: 'host_needed',
        hostId: null,
        hostNeededSince: NOW,
        activeCount: joiners.length,
        version: 6,
      };
      return { host, joiners, group, afterHostLeft };
    }

    it('host leaves: one transaction (group, activeGroupId, intents), then events, timer and system messages', async () => {
      const { host, joiners, group, afterHostLeft } = openGroupOfThree(['sent', 'confirmed']);
      const ctx = setup(group, afterHostLeft);

      const res = await ctx.service.leaveGroup(makeUser(host.userId, group._id), group._id, NOW);

      expect(res).toBe(afterHostLeft);
      const session = (await ctx.connection.startSession.mock.results[0]?.value) as object;
      expect(ctx.mutator.mutate).toHaveBeenCalledWith(
        group._id,
        host.userId,
        expect.any(Function),
        session,
      );
      expect(ctx.users.updateOne).toHaveBeenCalledWith(
        { _id: host.userId, activeGroupId: group._id },
        { $set: { activeGroupId: null } },
        { session },
      );
      expect(ctx.intentsSession).toHaveBeenCalledWith(session);
      expect(ctx.intents.updateMany).toHaveBeenCalledWith(
        { _id: { $in: [ctx.liveIntent._id] }, status: 'active' },
        { $set: { status: 'cancelled', expiresAt: NOW }, $unset: { location: 1 } },
        { session },
      );
      // Nothing is published until the transaction has committed.
      expect(ctx.events).toEqual([
        'tx:start',
        'mutate',
        'users.updateOne',
        'tx:commit',
        'publish',
        'leaveGroupRoom',
        'system:member_left',
        'system:refund_reminder',
        'refund push',
      ]);
      expect(ctx.refundReminders.remindHost).toHaveBeenCalledWith(
        group._id,
        {
          hostId: host.userId,
          payers: joiners.map((j) => ({ userId: j.userId, amountInr: j.shareInr })),
        },
        false,
      );
      expect(ctx.mutator.publish).toHaveBeenCalledWith(afterHostLeft, {
        kind: 'host_needed',
        actorId: host.userId,
        targetId: host.userId,
      });
      expect(ctx.emitter.leaveGroupRoom).toHaveBeenCalledWith(
        host.userId.toHexString(),
        group._id.toHexString(),
      );
      expect(ctx.intentEvents.onIntentStopped).toHaveBeenCalledWith(
        expect.objectContaining({ _id: ctx.liveIntent._id, status: 'cancelled', expiresAt: NOW }),
      );
      expect(ctx.timers.armHostDropout).toHaveBeenCalledWith(group._id.toHexString(), NOW);
      expect(ctx.systemMessages.post).toHaveBeenNthCalledWith(1, group._id, 'member_left', {
        name: 'Test',
      });
      expect(ctx.systemMessages.post).toHaveBeenNthCalledWith(2, group._id, 'refund_reminder', {
        name: 'Test',
      });
      expect(ctx.endSession).toHaveBeenCalledTimes(1);
    });

    it('host leaves when nobody paid yet (only cash proposed): member_left without refund_reminder', async () => {
      const { host, group, afterHostLeft } = openGroupOfThree(['pending', 'cash_proposed']);
      const ctx = setup(group, afterHostLeft);

      await ctx.service.leaveGroup(makeUser(host.userId, group._id), group._id, NOW);

      expect(ctx.systemMessages.post).toHaveBeenCalledTimes(1);
      expect(ctx.systemMessages.post).toHaveBeenCalledWith(group._id, 'member_left', {
        name: 'Test',
      });
      expect(ctx.refundReminders.remindHost).not.toHaveBeenCalled();
    });

    it('a joiner who paid leaves: refund_due in the chat and a push to the host', async () => {
      const { host, joiners, group } = openGroupOfThree(['confirmed', 'pending']);
      const leaver = joiners[0];
      if (leaver === undefined) throw new Error('fixture');
      const ctx = setup(group, { ...group, activeCount: 2, version: 6 });

      await ctx.service.leaveGroup(makeUser(leaver.userId, group._id), group._id, NOW);

      expect(ctx.systemMessages.post).toHaveBeenNthCalledWith(2, group._id, 'refund_due', {
        name: 'Test',
      });
      expect(ctx.refundReminders.remindHost).toHaveBeenCalledWith(
        group._id,
        {
          hostId: host.userId,
          payers: [{ userId: leaver.userId, amountInr: leaver.shareInr }],
        },
        true,
      );
    });

    it('a joiner leaves an open group of three: member_left, no host-dropout timer', async () => {
      const { joiners, group } = openGroupOfThree(['pending', 'pending']);
      const leaver = joiners[0];
      if (leaver === undefined) throw new Error('fixture');
      const after: Group = { ...group, activeCount: 2, version: 6 };
      const ctx = setup(group, after);

      await ctx.service.leaveGroup(makeUser(leaver.userId, group._id), group._id, NOW);

      expect(ctx.mutator.publish).toHaveBeenCalledWith(after, {
        kind: 'member_left',
        actorId: leaver.userId,
        targetId: leaver.userId,
      });
      expect(ctx.timers.armHostDropout).not.toHaveBeenCalled();
      expect(ctx.systemMessages.post).toHaveBeenCalledTimes(1);
      expect(ctx.systemMessages.post).toHaveBeenCalledWith(group._id, 'member_left', {
        name: 'Test',
      });
    });

    it('a failed system message never fails the leave', async () => {
      const { host, group, afterHostLeft } = openGroupOfThree(['sent', 'pending']);
      const ctx = setup(group, afterHostLeft);
      ctx.systemMessages.post.mockRejectedValue(new Error('db down'));

      await expect(
        ctx.service.leaveGroup(makeUser(host.userId, group._id), group._id, NOW),
      ).resolves.toBe(afterHostLeft);
      expect(ctx.systemMessages.post).toHaveBeenCalledTimes(2);
    });

    it('a failed transaction publishes nothing and posts no system message', async () => {
      const { host, group, afterHostLeft } = openGroupOfThree(['sent', 'pending']);
      const ctx = setup(group, afterHostLeft);
      const failure = new Error('write conflict');
      ctx.users.updateOne.mockImplementation(() => ({ exec: () => Promise.reject(failure) }));

      await expect(
        ctx.service.leaveGroup(makeUser(host.userId, group._id), group._id, NOW),
      ).rejects.toBe(failure);
      expect(ctx.mutator.publish).not.toHaveBeenCalled();
      expect(ctx.emitter.leaveGroupRoom).not.toHaveBeenCalled();
      expect(ctx.timers.armHostDropout).not.toHaveBeenCalled();
      expect(ctx.systemMessages.post).not.toHaveBeenCalled();
      expect(ctx.endSession).toHaveBeenCalledTimes(1);
    });

    it('the last joiner leaving after paying closes the group and still reminds the host', async () => {
      const host = hostMember();
      const joiner = memberFixture({ payment: paymentFixture({ status: 'confirmed' }) });
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        members: [host, joiner],
        version: 4,
      });
      const ctx = setup(group);
      const closed = { ...group, status: 'closed' as const };
      ctx.closer.close.mockResolvedValue({
        group: closed,
        reason: 'not_enough_members',
        ratingPromptIds: new Map(),
        endedIntents: [],
      });

      const res = await ctx.service.leaveGroup(makeUser(joiner.userId, group._id), group._id, NOW);

      expect(res).toBe(closed);
      expect(ctx.closer.close).toHaveBeenCalledWith(
        group._id,
        'not_enough_members',
        { version: 4 },
        NOW,
      );
      expect(ctx.timers.disarm).toHaveBeenCalledWith(group._id.toHexString());
      expect(ctx.users.updateOne).not.toHaveBeenCalled();
      expect(ctx.mutator.publish).not.toHaveBeenCalled();
      expect(ctx.systemMessages.post).not.toHaveBeenCalled();
      expect(ctx.refundReminders.remindHost).toHaveBeenCalledWith(
        group._id,
        {
          hostId: host.userId,
          payers: [{ userId: joiner.userId, amountInr: joiner.shareInr }],
        },
        false,
      );
    });

    it('throws SERVICE_UNAVAILABLE when the close loses the race 3 times', async () => {
      const group = groupFixture({ status: 'host_needed' });
      const ctx = setup(group);
      ctx.closer.close.mockResolvedValue(null);
      const [m1] = group.members;
      if (m1 === undefined) throw new Error('fixture');

      const error: unknown = await ctx.service.leaveGroup(makeUser(m1.userId), group._id, NOW).then(
        () => null,
        (err: unknown) => err,
      );
      expect(error).toBeInstanceOf(AppException);
      expect((error as AppException).code).toBe('SERVICE_UNAVAILABLE');
      expect((error as AppException).getStatus()).toBe(HttpStatus.SERVICE_UNAVAILABLE);
      expect(ctx.closer.close).toHaveBeenCalledTimes(3);
    });
  });
});
