import { Types } from 'mongoose';

import type { IntentEventsPort } from '../intents/intent-events.port';
import type { Intent } from '../intents/intent.schema';
import type { User } from '../users/user.schema';
import { DevSeedService } from './dev-seed.service';
import type { SeedAutoResponder } from './seed-auto-responder';

describe('DevSeedService', () => {
  function makeDeps() {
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
      intentEvents,
      autoResponder as unknown as SeedAutoResponder,
    );

    return {
      service,
      usersModel,
      intentsModel,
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
    }
  });

  it('clear deletes only isSeed: true intents then users and resets autoResponder', async () => {
    const { service, usersModel, intentsModel, autoResponder } = makeDeps();
    await service.clear();

    expect(intentsModel.deleteMany).toHaveBeenCalledWith({ isSeed: true });
    expect(usersModel.deleteMany).toHaveBeenCalledWith({ isSeed: true });
    expect(autoResponder.reset).toHaveBeenCalledTimes(1);
  });
});
