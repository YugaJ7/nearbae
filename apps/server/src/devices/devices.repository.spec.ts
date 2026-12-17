import { Types, type Model } from 'mongoose';

import type { Device } from './device.schema';
import { DevicesRepository } from './devices.repository';

function mockExec<T>(value: T): { exec: jest.Mock<Promise<T>, []> } {
  return { exec: jest.fn<Promise<T>, []>().mockResolvedValue(value) };
}

function makeModel() {
  const findOneAndUpdate = jest.fn();
  const deleteOne = jest.fn();
  const deleteMany = jest.fn();
  const leanExec = jest.fn();
  const find = jest.fn(() => ({ lean: () => ({ exec: leanExec }) }));

  const model = {
    findOneAndUpdate,
    deleteOne,
    deleteMany,
    find,
  } as unknown as Model<Device>;

  return { model, findOneAndUpdate, deleteOne, deleteMany, find, leanExec };
}

describe('DevicesRepository', () => {
  it('upsert updates or inserts a device token for the user', async () => {
    const { model, findOneAndUpdate } = makeModel();
    findOneAndUpdate.mockReturnValue(mockExec({}));
    const repo = new DevicesRepository(model);
    const userId = new Types.ObjectId();
    const now = new Date('2026-12-16T10:00:00.000Z');

    await repo.upsert(userId, { token: 'fcm-1', platform: 'android', appVersion: '1.0.0' }, now);

    expect(findOneAndUpdate).toHaveBeenCalledWith(
      { token: 'fcm-1' },
      {
        $set: {
          userId,
          platform: 'android',
          appVersion: '1.0.0',
          lastSeenAt: now,
        },
      },
      { upsert: true, returnDocument: 'after', runValidators: true, lean: true },
    );
  });

  it('upsert defaults now to the current date when omitted', async () => {
    const { model, findOneAndUpdate } = makeModel();
    findOneAndUpdate.mockReturnValue(mockExec({}));
    const repo = new DevicesRepository(model);
    const userId = new Types.ObjectId();

    await repo.upsert(userId, { token: 'fcm-2', platform: 'ios', appVersion: '1.2.3' });

    const [, update] = findOneAndUpdate.mock.calls[0] as [
      unknown,
      { $set: { lastSeenAt: unknown } },
    ];
    expect(update.$set.lastSeenAt).toBeInstanceOf(Date);
  });

  it('remove deletes only a token owned by userId and returns whether a row was removed', async () => {
    const { model, deleteOne } = makeModel();
    deleteOne.mockReturnValueOnce(mockExec({ deletedCount: 1 }));
    deleteOne.mockReturnValueOnce(mockExec({ deletedCount: 0 }));
    const repo = new DevicesRepository(model);
    const userId = new Types.ObjectId();

    await expect(repo.remove(userId, 'fcm-1')).resolves.toBe(true);
    expect(deleteOne).toHaveBeenCalledWith({ userId, token: 'fcm-1' });

    await expect(repo.remove(userId, 'missing')).resolves.toBe(false);
  });

  it('tokensFor returns all token strings for userId', async () => {
    const { model, find, leanExec } = makeModel();
    leanExec.mockResolvedValue([{ token: 't1' }, { token: 't2' }]);
    const repo = new DevicesRepository(model);
    const userId = new Types.ObjectId();

    await expect(repo.tokensFor(userId)).resolves.toEqual(['t1', 't2']);
    expect(find).toHaveBeenCalledWith({ userId }, { token: 1, _id: 0 });
  });

  it('removeTokens skips the database when given an empty list', async () => {
    const { model, deleteMany } = makeModel();
    const repo = new DevicesRepository(model);

    await expect(repo.removeTokens([])).resolves.toBe(0);
    expect(deleteMany).not.toHaveBeenCalled();
  });

  it('removeTokens deletes matching tokens and returns deletedCount', async () => {
    const { model, deleteMany } = makeModel();
    deleteMany.mockReturnValue(mockExec({ deletedCount: 2 }));
    const repo = new DevicesRepository(model);

    await expect(repo.removeTokens(['bad-1', 'bad-2'])).resolves.toBe(2);
    expect(deleteMany).toHaveBeenCalledWith({ token: { $in: ['bad-1', 'bad-2'] } });
  });

  it('keepNewest deletes devices beyond the newest N and returns the count', async () => {
    const { model, find, deleteMany } = makeModel();
    const extraIds = [new Types.ObjectId(), new Types.ObjectId()];
    const skip = jest.fn().mockReturnValue({
      lean: () => ({ exec: jest.fn().mockResolvedValue(extraIds.map((_id) => ({ _id }))) }),
    });
    const sort = jest.fn().mockReturnValue({ skip });
    find.mockReturnValue({ sort } as never);
    deleteMany.mockReturnValue(mockExec({ deletedCount: 2 }));
    const repo = new DevicesRepository(model);
    const userId = new Types.ObjectId();

    await expect(repo.keepNewest(userId, 10)).resolves.toBe(2);

    expect(find).toHaveBeenCalledWith({ userId }, { _id: 1 });
    expect(sort).toHaveBeenCalledWith({ lastSeenAt: -1 });
    expect(skip).toHaveBeenCalledWith(10);
    expect(deleteMany).toHaveBeenCalledWith({ _id: { $in: extraIds } });
  });

  it('keepNewest deletes nothing when the user is under the cap', async () => {
    const { model, find, deleteMany } = makeModel();
    const skip = jest
      .fn()
      .mockReturnValue({ lean: () => ({ exec: jest.fn().mockResolvedValue([]) }) });
    find.mockReturnValue({ sort: jest.fn().mockReturnValue({ skip }) } as never);
    const repo = new DevicesRepository(model);

    await expect(repo.keepNewest(new Types.ObjectId(), 10)).resolves.toBe(0);
    expect(deleteMany).not.toHaveBeenCalled();
  });
});
