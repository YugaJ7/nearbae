import { Types } from 'mongoose';

import type { IntentEventsPort } from '../intents/intent-events.port';
import type { Intent } from '../intents/intent.schema';
import type { User } from '../users/user.schema';
import { DevSeedService } from './dev-seed.service';
import type { SeedAutoResponder } from './seed-auto-responder';

describe('DevSeedService', () => {
  function makeDeps(seedUsers: unknown[] = [], seedGroups: unknown[] = []) {
    const createdUsers: Record<string, unknown>[] = [];
    const createdIntents: Record<string, unknown>[] = [];

    const usersModel = {
      create: jest.fn((doc: Record<string, unknown>) => {
        createdUsers.push(doc);
        const obj = { ...doc, _id: new Types.ObjectId() } as unknown as User;
        return Promise.resolve({ toObject: () => obj });
      }),
      deleteMany: jest.fn().mockReturnValue({
        exec: jest.fn().mockResolvedValue({ deletedCount: 2 }),
      }),
      find: jest.fn().mockReturnValue({
        lean: () => ({ exec: jest.fn().mockResolvedValue(seedUsers) }),
      }),
      updateMany: jest.fn().mockReturnValue({ exec: jest.fn().mockResolvedValue({}) }),
    };

    const intentsModel = {
      create: jest.fn((doc: Record<string, unknown>) => {
        createdIntents.push(doc);
        const obj = { ...doc, _id: new Types.ObjectId() } as unknown as Intent;
        return Promise.resolve({ toObject: () => obj });
      }),
      deleteMany: jest.fn().mockReturnValue({
        exec: jest.fn().mockResolvedValue({ deletedCount: 2 }),
      }),
      findById: jest.fn().mockReturnValue({
        lean: () => ({ exec: jest.fn().mockResolvedValue(null) }),
      }),
      updateMany: jest.fn().mockReturnValue({ exec: jest.fn().mockResolvedValue({}) }),
    };

    const createdGroups: Record<string, unknown>[] = [];
    const groupsModel = {
      create: jest.fn((doc: Record<string, unknown>) => {
        createdGroups.push(doc);
        return Promise.resolve(doc);
      }),
      find: jest.fn().mockReturnValue({
        lean: () => ({ exec: jest.fn().mockResolvedValue(seedGroups) }),
      }),
      deleteMany: jest.fn().mockReturnValue({ exec: jest.fn().mockResolvedValue({}) }),
    };

    const onIntentCreated = jest.fn();
    const intentEvents: IntentEventsPort = {
      onIntentCreated,
      onIntentUpdated: jest.fn(),
      onIntentRenewed: jest.fn(),
      onIntentStopped: jest.fn(),
      onIntentExpiring: jest.fn(),
      onIntentExpired: jest.fn(),
    };

    const autoResponder = {
      configure: jest.fn(),
      reset: jest.fn(),
    } as unknown as jest.Mocked<Pick<SeedAutoResponder, 'configure' | 'reset'>>;

    const service = new DevSeedService(
      usersModel as never,
      intentsModel as never,
      groupsModel as never,
      intentEvents,
      autoResponder as unknown as SeedAutoResponder,
    );

    return {
      service,
      usersModel,
      intentsModel,
      groupsModel,
      createdGroups,
      onIntentCreated,
      autoResponder,
      createdUsers,
      createdIntents,
    };
  }

  it('creates count users and intents with isSeed: true and emits onIntentCreated', async () => {
    const { service, onIntentCreated, autoResponder, createdUsers, createdIntents } = makeDeps();
    const autoRespond = { enabled: true, minDelayS: 1, maxDelayS: 2, acceptRatio: 0.8 };
    const res = await service.seed(
      { lat: 28.6331, lng: 77.4465, count: 3, radiusM: 200, platforms: ['blinkit'], autoRespond },
      () => 0.5,
    );

    expect(res.userIds).toHaveLength(3);
    expect(res.intentIds).toHaveLength(3);
    expect(createdUsers).toHaveLength(3);
    expect(createdIntents).toHaveLength(3);
    expect(onIntentCreated).toHaveBeenCalledTimes(3);
    expect(autoResponder.configure).toHaveBeenCalledWith(res.userIds, autoRespond);

    for (const user of createdUsers) {
      expect(user.isSeed).toBe(true);
      expect(user.status).toBe('active');
      expect(user.emailVerified).toBe(true);
    }
    for (const intent of createdIntents) {
      expect(intent.isSeed).toBe(true);
      expect(intent.radiusM).toBe(200);
      expect(intent.platform).toBe('blinkit');
      expect(intent.status).toBe('active');
      expect(intent.cartValueInr).toEqual(expect.any(Number));
      expect(intent.freeDeliveryGapInr).toBeGreaterThanOrEqual(0);
      expect(intent).not.toHaveProperty('mode');
    }
  });

  it('forms hostless seed groups of 2–3 members on one platform', async () => {
    const { service, createdGroups, createdIntents, usersModel, intentsModel } = makeDeps();
    let n = 0;
    const res = await service.seed({ lat: 28.6331, lng: 77.4465, count: 10 }, () => {
      n += 0.137;
      return n % 1;
    });

    expect(res.intentIds).toHaveLength(10);
    expect(createdGroups).toHaveLength(2);
    for (const group of createdGroups) {
      const members = group.members as { shareInr: number }[];
      expect(group.hostId).toBeNull();
      expect(group.status).toBe('host_needed');
      expect(members.length).toBeGreaterThanOrEqual(2);
      expect(members.length).toBeLessThanOrEqual(3);
      expect(group.activeCount).toBe(members.length);
    }
    const firstSize = (createdGroups[0]?.members as unknown[]).length;
    const platforms = new Set(createdIntents.slice(0, firstSize).map((i) => i.platform));
    expect(platforms.size).toBe(1);
    expect(usersModel.updateMany).toHaveBeenCalledTimes(2);
    expect(intentsModel.updateMany).toHaveBeenCalledTimes(2);
  });

  it('clear removes seed groups and frees their members', async () => {
    const groupId = new Types.ObjectId();
    const { service, groupsModel, usersModel, intentsModel } = makeDeps(
      [{ _id: new Types.ObjectId() }],
      [{ _id: groupId }],
    );
    await service.clear();

    expect(groupsModel.deleteMany).toHaveBeenCalledWith({ _id: { $in: [groupId] } });
    expect(usersModel.updateMany).toHaveBeenCalledWith(
      { activeGroupId: { $in: [groupId] } },
      { $set: { activeGroupId: null } },
    );
    expect(intentsModel.updateMany).toHaveBeenCalledWith(
      { groupId: { $in: [groupId] } },
      { $set: { groupId: null } },
    );
  });

  it('clear deletes only isSeed: true intents then users and resets autoResponder', async () => {
    const { service, usersModel, intentsModel, autoResponder } = makeDeps();
    await service.clear();

    expect(intentsModel.deleteMany).toHaveBeenCalledWith({ isSeed: true });
    expect(usersModel.deleteMany).toHaveBeenCalledWith({ isSeed: true });
    expect(autoResponder.reset).toHaveBeenCalledTimes(1);
  });
});
