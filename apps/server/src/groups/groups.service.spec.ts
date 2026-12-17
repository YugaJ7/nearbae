import { HttpStatus } from '@nestjs/common';
import { type Connection, type Model, Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { Intent } from '../intents/intent.schema';
import type { User } from '../users/user.schema';
import type { Group } from './group.schema';
import { GroupsService } from './groups.service';

describe('GroupsService', () => {
  const userId = new Types.ObjectId();
  const groupId = new Types.ObjectId();
  const user = { _id: userId } as unknown as User;
  const group = {
    _id: groupId,
    status: 'open',
    members: [{ userId, state: 'active' }],
  } as unknown as Group;

  function setup(options?: {
    findOneResult?: Group | null;
    findOneAndDeleteResult?: Group | null;
  }) {
    const endSession = jest.fn().mockResolvedValue(undefined);
    const withTransaction = jest.fn(async (fn: () => Promise<void>) => fn());
    const session = { withTransaction, endSession };
    const startSession = jest.fn().mockResolvedValue(session);

    const groups = {
      findOne: jest.fn().mockReturnValue({
        lean: jest.fn().mockReturnValue({
          exec: jest.fn().mockResolvedValue(options?.findOneResult ?? null),
        }),
      }),
      findOneAndDelete: jest.fn().mockReturnValue({
        lean: jest.fn().mockReturnValue({
          exec: jest.fn().mockResolvedValue(options?.findOneAndDeleteResult ?? null),
        }),
      }),
    };
    const users = {
      updateMany: jest
        .fn()
        .mockReturnValue({ exec: jest.fn().mockResolvedValue({ modifiedCount: 2 }) }),
    };
    const endedIntent = { _id: new Types.ObjectId(), status: 'active' };
    const intents = {
      find: jest.fn().mockReturnValue({
        session: jest.fn().mockReturnValue({
          lean: jest.fn().mockReturnValue({ exec: jest.fn().mockResolvedValue([endedIntent]) }),
        }),
      }),
      updateMany: jest
        .fn()
        .mockReturnValue({ exec: jest.fn().mockResolvedValue({ modifiedCount: 1 }) }),
    };

    const service = new GroupsService(
      { startSession } as unknown as Connection,
      groups as unknown as Model<Group>,
      users as unknown as Model<User>,
      intents as unknown as Model<Intent>,
    );

    return {
      service,
      groups,
      users,
      intents,
      session,
      startSession,
      withTransaction,
      endSession,
      endedIntent,
    };
  }

  describe('getForMember', () => {
    it('returns the group when user is an active member', async () => {
      const { service, groups } = setup({ findOneResult: group });

      const result = await service.getForMember(user, groupId);

      expect(result).toBe(group);
      expect(groups.findOne).toHaveBeenCalledWith({
        _id: groupId,
        members: { $elemMatch: { userId, state: 'active' } },
      });
    });

    it('throws 404 NOT_FOUND when group is missing or user is not an active member', async () => {
      const { service } = setup({ findOneResult: null });

      const err = await service.getForMember(user, groupId).catch((e: unknown) => e);
      expect(err).toBeInstanceOf(AppException);
      expect((err as AppException).code).toBe('NOT_FOUND');
      expect((err as AppException).getStatus()).toBe(HttpStatus.NOT_FOUND);
    });
  });

  describe('closeForDev', () => {
    it('returns null and skips user/intent updates when group does not exist', async () => {
      const { service, users, intents, endSession } = setup({ findOneAndDeleteResult: null });

      const result = await service.closeForDev(groupId);

      expect(result).toBeNull();
      expect(users.updateMany).not.toHaveBeenCalled();
      expect(intents.updateMany).not.toHaveBeenCalled();
      expect(endSession).toHaveBeenCalledTimes(1);
    });

    it('deletes the group, clears members activeGroupId, and cancels active recruiting intents', async () => {
      const now = new Date('2026-12-16T12:00:00.000Z');
      const { service, groups, users, intents, session, endSession, endedIntent } = setup({
        findOneAndDeleteResult: group,
      });

      const result = await service.closeForDev(groupId, now);

      expect(result).toEqual({ group, endedIntents: [endedIntent] });
      expect(intents.find).toHaveBeenCalledWith({ groupId, status: 'active' });
      expect(groups.findOneAndDelete).toHaveBeenCalledWith({ _id: groupId }, { session });
      expect(users.updateMany).toHaveBeenCalledWith(
        { activeGroupId: groupId },
        { $set: { activeGroupId: null } },
        { session },
      );
      expect(intents.updateMany).toHaveBeenCalledWith(
        { groupId, status: 'active' },
        { $set: { status: 'cancelled', expiresAt: now }, $unset: { location: 1 } },
        { session },
      );
      expect(endSession).toHaveBeenCalledTimes(1);
    });
  });
});
