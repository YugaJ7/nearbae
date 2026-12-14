import { mongo, Types, type Model } from 'mongoose';

import { storedUser } from './testing/user.fixtures';
import type { User } from './user.schema';
import { type NewUser, UsersRepository } from './users.repository';

function mockExec<T>(value: T): { exec: jest.Mock<Promise<T>, []> } {
  return { exec: jest.fn<Promise<T>, []>().mockResolvedValue(value) };
}

function makeModel() {
  const leanResult = jest.fn();
  const findOne = jest.fn(() => ({ lean: () => ({ exec: leanResult }) }));
  const findById = jest.fn(() => ({ lean: () => ({ exec: leanResult }) }));
  const findOneAndUpdate = jest.fn();
  const model = {
    findOne,
    findById,
    findOneAndUpdate,
  } as unknown as Model<User>;
  return { model, findOne, findById, findOneAndUpdate, leanResult };
}

function makeNewUser(): NewUser {
  return {
    firebaseUid: 'uid-1',
    email: 'a@example.com',
    emailDomain: 'example.com',
    emailVerified: true,
    avatar: { type: 'initial', value: 'blue' },
  };
}

function duplicateKeyError(keyPattern: Record<string, 1>): mongo.MongoServerError {
  return new mongo.MongoServerError({
    message: 'E11000 duplicate key',
    code: 11000,
    keyPattern,
  });
}

describe('UsersRepository', () => {
  it('findByFirebaseUid queries lean by firebaseUid', async () => {
    const { model, findOne, leanResult } = makeModel();
    const user = storedUser();
    leanResult.mockResolvedValue(user);

    const repo = new UsersRepository(model);
    await expect(repo.findByFirebaseUid('uid-1')).resolves.toBe(user);
    expect(findOne).toHaveBeenCalledWith({ firebaseUid: 'uid-1' });
  });

  it('findById queries lean by id', async () => {
    const { model, findById, leanResult } = makeModel();
    const user = storedUser();
    leanResult.mockResolvedValue(user);

    const repo = new UsersRepository(model);
    await expect(repo.findById('id-1')).resolves.toBe(user);
    expect(findById).toHaveBeenCalledWith('id-1');
  });

  describe('provision', () => {
    it('returns created when upsert inserts a new document', async () => {
      const { model, findOneAndUpdate } = makeModel();
      const user = storedUser();
      findOneAndUpdate.mockReturnValue(
        mockExec({ value: user, lastErrorObject: { updatedExisting: false } }),
      );

      const repo = new UsersRepository(model);
      await expect(repo.provision(makeNewUser())).resolves.toEqual({ kind: 'created', user });
      expect(findOneAndUpdate).toHaveBeenCalledWith(
        { firebaseUid: 'uid-1' },
        { $setOnInsert: makeNewUser() },
        {
          upsert: true,
          returnDocument: 'after',
          includeResultMetadata: true,
          runValidators: true,
          lean: true,
        },
      );
    });

    it('returns existing when upsert matched an existing document', async () => {
      const { model, findOneAndUpdate } = makeModel();
      const user = storedUser();
      findOneAndUpdate.mockReturnValue(
        mockExec({ value: user, lastErrorObject: { updatedExisting: true } }),
      );

      const repo = new UsersRepository(model);
      await expect(repo.provision(makeNewUser())).resolves.toEqual({ kind: 'existing', user });
    });

    it('throws when upsert returns no document', async () => {
      const { model, findOneAndUpdate } = makeModel();
      findOneAndUpdate.mockReturnValue(mockExec({ value: null, lastErrorObject: {} }));

      const repo = new UsersRepository(model);
      await expect(repo.provision(makeNewUser())).rejects.toThrow('Upsert returned no document');
    });

    it('returns email_taken on duplicate email error', async () => {
      const { model, findOneAndUpdate } = makeModel();
      findOneAndUpdate.mockReturnValue({
        exec: jest.fn().mockRejectedValue(duplicateKeyError({ email: 1 })),
      });

      const repo = new UsersRepository(model);
      await expect(repo.provision(makeNewUser())).resolves.toEqual({ kind: 'email_taken' });
    });

    it('re-reads winner on duplicate firebaseUid race', async () => {
      const { model, findOneAndUpdate, findOne, leanResult } = makeModel();
      const winner = storedUser();
      findOneAndUpdate.mockReturnValue({
        exec: jest.fn().mockRejectedValue(duplicateKeyError({ firebaseUid: 1 })),
      });
      leanResult.mockResolvedValue(winner);

      const repo = new UsersRepository(model);
      await expect(repo.provision(makeNewUser())).resolves.toEqual({
        kind: 'existing',
        user: winner,
      });
      expect(findOne).toHaveBeenCalledWith({ firebaseUid: 'uid-1' });
    });

    it('rethrows duplicate key error if winner cannot be re-read', async () => {
      const { model, findOneAndUpdate, leanResult } = makeModel();
      const error = duplicateKeyError({ firebaseUid: 1 });
      findOneAndUpdate.mockReturnValue({
        exec: jest.fn().mockRejectedValue(error),
      });
      leanResult.mockResolvedValue(null);

      const repo = new UsersRepository(model);
      await expect(repo.provision(makeNewUser())).rejects.toBe(error);
    });

    it('rethrows non-duplicate errors', async () => {
      const { model, findOneAndUpdate } = makeModel();
      const error = new Error('network down');
      findOneAndUpdate.mockReturnValue({
        exec: jest.fn().mockRejectedValue(error),
      });

      const repo = new UsersRepository(model);
      await expect(repo.provision(makeNewUser())).rejects.toBe(error);
    });
  });

  it('recordLegalAcceptance updates active user legal field', async () => {
    const { model, findOneAndUpdate } = makeModel();
    const userId = new Types.ObjectId();
    const legal: NonNullable<User['legal']> = {
      termsVersion: '2026-01-01',
      privacyVersion: '2026-01-01',
      acceptedAt: new Date(),
      ageConfirmedAt: new Date(),
    };
    const updated = storedUser({ _id: userId, legal });
    findOneAndUpdate.mockReturnValue(mockExec(updated));

    const repo = new UsersRepository(model);
    await expect(repo.recordLegalAcceptance(userId, legal)).resolves.toBe(updated);
    expect(findOneAndUpdate).toHaveBeenCalledWith(
      { _id: userId, status: 'active' },
      { $set: { legal } },
      { returnDocument: 'after', runValidators: true, lean: true },
    );
  });

  it('updateProfile sends $set and $unset when both are provided', async () => {
    const { model, findOneAndUpdate } = makeModel();
    const userId = new Types.ObjectId();
    const updated = storedUser({ _id: userId, name: 'Ada' });
    findOneAndUpdate.mockReturnValue(mockExec(updated));

    const repo = new UsersRepository(model);
    await expect(repo.updateProfile(userId, { name: 'Ada' }, ['upiId'])).resolves.toBe(updated);
    expect(findOneAndUpdate).toHaveBeenCalledWith(
      { _id: userId, status: 'active' },
      { $set: { name: 'Ada' }, $unset: { upiId: 1 } },
      { returnDocument: 'after', runValidators: true, lean: true },
    );
  });

  it('updateProfile omits empty $set and $unset keys', async () => {
    const { model, findOneAndUpdate } = makeModel();
    const userId = new Types.ObjectId();
    findOneAndUpdate.mockReturnValue(mockExec(null));

    const repo = new UsersRepository(model);
    await expect(repo.updateProfile(userId, {}, [])).resolves.toBeNull();
    expect(findOneAndUpdate).toHaveBeenCalledWith(
      { _id: userId, status: 'active' },
      {},
      { returnDocument: 'after', runValidators: true, lean: true },
    );
  });

  it('replaceSettings updates active user settings field', async () => {
    const { model, findOneAndUpdate } = makeModel();
    const userId = new Types.ObjectId();
    const settings: User['settings'] = {
      notifications: {
        nearby_orders: false,
        requests: true,
        order_updates: false,
        order_runs: true,
        messages: false,
      },
      womenOnlyRadar: true,
      verifiedOnly: true,
      theme: 'dark',
    };
    const updated = storedUser({ _id: userId, settings });
    findOneAndUpdate.mockReturnValue(mockExec(updated));

    const repo = new UsersRepository(model);
    await expect(repo.replaceSettings(userId, settings)).resolves.toBe(updated);
    expect(findOneAndUpdate).toHaveBeenCalledWith(
      { _id: userId, status: 'active', gender: 'female' },
      { $set: { settings } },
      { returnDocument: 'after', runValidators: true, lean: true },
    );
  });

  it('replaceSettings without womenOnlyRadar does not filter on gender', async () => {
    const { model, findOneAndUpdate } = makeModel();
    const userId = new Types.ObjectId();
    findOneAndUpdate.mockReturnValue(mockExec(null));
    const settings = { ...storedUser().settings, womenOnlyRadar: false };

    await new UsersRepository(model).replaceSettings(userId, settings);
    expect(findOneAndUpdate).toHaveBeenCalledWith(
      { _id: userId, status: 'active' },
      { $set: { settings } },
      { returnDocument: 'after', runValidators: true, lean: true },
    );
  });
});
