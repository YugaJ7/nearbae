import { mongo, Types, type Model } from 'mongoose';

import type { Intent } from './intent.schema';
import { IntentsRepository } from './intents.repository';

function duplicateKeyError(): mongo.MongoServerError {
  return new mongo.MongoServerError({
    message: 'E11000 duplicate key',
    code: 11000,
    keyPattern: { userId: 1 },
  });
}

function makeModel() {
  const exec = jest.fn();
  const findById = jest.fn(() => ({ lean: () => ({ exec }) }));
  const findOne = jest.fn(() => ({ lean: () => ({ exec }) }));
  const findOneAndUpdate = jest.fn(() => ({ lean: () => ({ exec }) }));
  const create = jest.fn();
  const updateMany = jest.fn(() => ({ exec }));
  const find = jest.fn(() => ({ lean: () => ({ exec }) }));
  const updateOne = jest.fn(() => ({ exec }));

  const model = {
    findById,
    findOne,
    findOneAndUpdate,
    create,
    updateMany,
    find,
    updateOne,
  } as unknown as Model<Intent>;

  return { model, exec, findById, findOne, findOneAndUpdate, create, updateMany, find, updateOne };
}

function sampleIntent(): Intent {
  const now = new Date('2026-12-08T21:00:00.000Z');
  return {
    _id: new Types.ObjectId(),
    userId: new Types.ObjectId(),
    groupId: null,
    mode: 'need_item',
    platform: 'blinkit',
    itemName: 'Amul milk',
    amountInr: 34,
    cartValueInr: null,
    freeDeliveryThresholdInr: null,
    deliveryFeeInr: null,
    radiusM: 50,
    location: { type: 'Point', coordinates: [77.4465, 28.6331] },
    landmark: 'Block C',
    status: 'active',
    renewCount: 0,
    expiresAt: new Date('2026-12-08T21:30:00.000Z'),
    createdAt: now,
    updatedAt: now,
  };
}

describe('IntentsRepository', () => {
  it('create returns created intent on success', async () => {
    const m = makeModel();
    const intent = sampleIntent();
    m.create.mockResolvedValue({ toObject: () => intent });

    const repo = new IntentsRepository(m.model);
    const result = await repo.create({
      userId: intent.userId,
      mode: 'need_item',
      platform: 'blinkit',
      itemName: 'Amul milk',
      amountInr: 34,
      radiusM: 50,
      location: { type: 'Point', coordinates: [77.4465, 28.6331] },
      expiresAt: intent.expiresAt,
    });

    expect(result).toEqual({ kind: 'created', intent });
  });

  it('create maps MongoDB duplicate-key error 11000 to already_active', async () => {
    const m = makeModel();
    m.create.mockRejectedValue(duplicateKeyError());

    const repo = new IntentsRepository(m.model);
    const result = await repo.create({
      userId: new Types.ObjectId(),
      mode: 'need_item',
      platform: 'blinkit',
      itemName: 'Amul milk',
      amountInr: 34,
      radiusM: 50,
      location: { type: 'Point', coordinates: [77.4465, 28.6331] },
      expiresAt: new Date(),
    });

    expect(result).toEqual({ kind: 'already_active' });
  });

  it('create rethrows non-11000 errors', async () => {
    const m = makeModel();
    m.create.mockRejectedValue(new Error('network down'));

    const repo = new IntentsRepository(m.model);
    await expect(
      repo.create({
        userId: new Types.ObjectId(),
        mode: 'need_item',
        platform: 'blinkit',
        itemName: 'Amul milk',
        amountInr: 34,
        radiusM: 50,
        location: { type: 'Point', coordinates: [77.4465, 28.6331] },
        expiresAt: new Date(),
      }),
    ).rejects.toThrow('network down');
  });

  it('findActiveByUserId queries active and non-expired intents', async () => {
    const m = makeModel();
    const intent = sampleIntent();
    m.exec.mockResolvedValue(intent);

    const repo = new IntentsRepository(m.model);
    const now = new Date('2026-12-08T21:10:00.000Z');
    const found = await repo.findActiveByUserId(intent.userId, now);

    expect(found).toEqual(intent);
    expect(m.findOne).toHaveBeenCalledWith({
      userId: intent.userId,
      status: 'active',
      expiresAt: { $gt: now },
    });
  });

  it('findById queries by _id', async () => {
    const m = makeModel();
    const intent = sampleIntent();
    m.exec.mockResolvedValue(intent);

    const repo = new IntentsRepository(m.model);
    const found = await repo.findById(intent._id);
    expect(found).toEqual(intent);
    expect(m.findById).toHaveBeenCalledWith(intent._id);
  });

  it('updateActive applies $set with active & non-expired guard', async () => {
    const m = makeModel();
    const intent = sampleIntent();
    m.exec.mockResolvedValue(intent);

    const repo = new IntentsRepository(m.model);
    const now = new Date('2026-12-08T21:10:00.000Z');
    const updated = await repo.updateActive(intent._id, intent.userId, now, { radiusM: 100 });

    expect(updated).toEqual(intent);
    expect(m.findOneAndUpdate).toHaveBeenCalledWith(
      { _id: intent._id, userId: intent.userId, status: 'active', expiresAt: { $gt: now } },
      { $set: { radiusM: 100 } },
      { returnDocument: 'after', runValidators: true },
    );
  });

  it('renewActive sets new expiresAt and increments renewCount', async () => {
    const m = makeModel();
    const intent = sampleIntent();
    m.exec.mockResolvedValue({ ...intent, renewCount: 1 });

    const repo = new IntentsRepository(m.model);
    const now = new Date('2026-12-08T21:10:00.000Z');
    const next = new Date('2026-12-08T21:40:00.000Z');
    const renewed = await repo.renewActive(intent._id, intent.userId, now, next);

    expect(renewed?.renewCount).toBe(1);
    expect(m.findOneAndUpdate).toHaveBeenCalledWith(
      { _id: intent._id, userId: intent.userId, status: 'active', expiresAt: { $gt: now } },
      { $set: { expiresAt: next }, $inc: { renewCount: 1 } },
      { returnDocument: 'after' },
    );
  });

  it('stopActive sets status=cancelled, expiresAt=now, and unsets location', async () => {
    const m = makeModel();
    const intent = sampleIntent();
    m.exec.mockResolvedValue({ ...intent, status: 'cancelled' });

    const repo = new IntentsRepository(m.model);
    const now = new Date('2026-12-08T21:10:00.000Z');
    const stopped = await repo.stopActive(intent._id, intent.userId, now);

    expect(stopped?.status).toBe('cancelled');
    expect(m.findOneAndUpdate).toHaveBeenCalledWith(
      { _id: intent._id, userId: intent.userId, status: 'active', expiresAt: { $gt: now } },
      { $set: { status: 'cancelled', expiresAt: now }, $unset: { location: 1 } },
      { returnDocument: 'after' },
    );
  });

  describe('expireStale', () => {
    it('closes past-expiry active intents, unsets location and returns the pre-expiry snapshot', async () => {
      const { model, exec, find, updateOne } = makeModel();
      const stale = sampleIntent();
      const raced = sampleIntent();
      exec
        .mockResolvedValueOnce([stale, raced])
        .mockResolvedValueOnce({ modifiedCount: 1 })
        .mockResolvedValueOnce({ modifiedCount: 0 });
      const repository = new IntentsRepository(model);
      const userId = new Types.ObjectId();
      const now = new Date('2026-12-14T12:00:00Z');

      const closed = await repository.expireStale(userId, now);

      expect(find).toHaveBeenCalledWith({ userId, status: 'active', expiresAt: { $lte: now } });
      expect(updateOne).toHaveBeenCalledWith(
        { _id: stale._id, status: 'active', expiresAt: { $lte: now } },
        { $set: { status: 'expired', expiresAt: now }, $unset: { location: 1 } },
      );
      expect(closed).toHaveLength(1);
      expect(closed[0]).toMatchObject({
        _id: stale._id,
        status: 'expired',
        expiresAt: now,
        location: stale.location,
      });
    });
  });
});
