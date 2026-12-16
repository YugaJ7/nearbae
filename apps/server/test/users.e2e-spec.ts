import { getModelToken, MongooseModule } from '@nestjs/mongoose';
import { Test, type TestingModule } from '@nestjs/testing';
import type { Model } from 'mongoose';

import { USER_MODEL, type User } from '../src/users/user.schema';
import { type NewUser, UsersRepository } from '../src/users/users.repository';
import { UsersModule } from '../src/users/users.module';

function newUser(uid: string, email = `${uid}@abes.ac.in`): NewUser {
  return {
    firebaseUid: uid,
    email,
    emailDomain: 'abes.ac.in',
    emailVerified: true,
    avatar: { type: 'initial', value: 'teal' },
  };
}

describe('UsersRepository (MongoDB)', () => {
  let moduleRef: TestingModule;
  let repository: UsersRepository;
  let users: Model<User>;

  beforeAll(async () => {
    const uri = process.env.MONGODB_URI;
    if (uri === undefined) {
      throw new Error('MONGODB_URI is set by test/support/global-setup.ts');
    }
    moduleRef = await Test.createTestingModule({
      imports: [MongooseModule.forRoot(uri, { dbName: 'nearbae-users-e2e' }), UsersModule],
    }).compile();
    repository = moduleRef.get(UsersRepository);
    users = moduleRef.get(getModelToken(USER_MODEL));
    await users.syncIndexes();
  });

  afterEach(async () => {
    await users.deleteMany({});
  });

  afterAll(async () => {
    await users.db.dropDatabase();
    await moduleRef.close();
  });

  it('creates a user with schema defaults on first provision', async () => {
    const result = await repository.provision(newUser('uid-a'));

    expect(result.kind).toBe('created');
    if (result.kind !== 'created') return;
    expect(result.user).toMatchObject({
      firebaseUid: 'uid-a',
      email: 'uid-a@abes.ac.in',
      status: 'active',
      activeGroupId: null,
      stats: { ratingUp: 0, ratingDown: 0, ordersPooled: 0, feesSavedInr: 0 },
      settings: {
        notifications: {
          nearby_orders: true,
          requests: true,
          order_updates: true,
          order_runs: true,
          messages: true,
        },
        theme: 'system',
      },
      moderation: { openReportCount: 0, hiddenFromNearby: false },
    });
    expect(result.user.createdAt).toBeInstanceOf(Date);
    expect(result.user.legal).toBeUndefined();
  });

  it('returns the stored user on a repeat provision without overwriting it', async () => {
    await repository.provision(newUser('uid-b'));
    await users.updateOne({ firebaseUid: 'uid-b' }, { $set: { name: 'Neha' } });

    const result = await repository.provision({
      ...newUser('uid-b'),
      avatar: { type: 'initial', value: 'coral' },
    });

    expect(result.kind).toBe('existing');
    if (result.kind !== 'existing') return;
    expect(result.user.name).toBe('Neha');
    expect(result.user.avatar.value).toBe('teal');
  });

  it('creates exactly one user when first sessions race', async () => {
    const results = await Promise.all(
      Array.from({ length: 5 }, () => repository.provision(newUser('uid-race'))),
    );

    expect(results.filter((r) => r.kind === 'created')).toHaveLength(1);
    expect(results.every((r) => r.kind !== 'email_taken')).toBe(true);
    await expect(users.countDocuments({ firebaseUid: 'uid-race' })).resolves.toBe(1);
  });

  it('reports an email already held by another uid', async () => {
    await repository.provision(newUser('uid-c', 'shared@abes.ac.in'));

    await expect(repository.provision(newUser('uid-d', 'shared@abes.ac.in'))).resolves.toEqual({
      kind: 'email_taken',
    });
  });

  it('lets soft-deleted users (uid and email unset) coexist under the partial unique indexes', async () => {
    await users.create([
      { ...newUser('x'), firebaseUid: undefined, email: undefined, status: 'deleted' },
      { ...newUser('y'), firebaseUid: undefined, email: undefined, status: 'deleted' },
    ]);

    const result = await repository.provision(newUser('uid-e'));

    expect(result.kind).toBe('created');
    await expect(users.countDocuments({ status: 'deleted' })).resolves.toBe(2);
  });

  it('finds users by uid and by id', async () => {
    const result = await repository.provision(newUser('uid-f'));
    if (result.kind !== 'created') throw new Error('expected created');

    await expect(repository.findByFirebaseUid('uid-f')).resolves.toMatchObject({
      email: 'uid-f@abes.ac.in',
    });
    await expect(repository.findById(result.user._id.toHexString())).resolves.toMatchObject({
      firebaseUid: 'uid-f',
    });
    await expect(repository.findByFirebaseUid('missing')).resolves.toBeNull();
  });

  it('rejects values outside the schema enums', async () => {
    await expect(
      users.create({ ...newUser('uid-g'), gender: 'unknown' as unknown as 'other' }),
    ).rejects.toThrow(/gender/);
  });

  it('reads stored documents that still contain extra legacy settings fields without throwing', async () => {
    await users.collection.insertOne({
      ...newUser('uid-legacy'),
      status: 'active',
      stats: { ratingUp: 0, ratingDown: 0, ordersPooled: 0, feesSavedInr: 0 },
      settings: {
        notifications: {
          nearby_orders: true,
          requests: true,
          order_updates: true,
          order_runs: true,
          messages: true,
        },
        legacyRemovedSetting: true,
        theme: 'system',
      },
      moderation: { openReportCount: 0, hiddenFromNearby: false },
      createdAt: new Date(),
      updatedAt: new Date(),
    });

    await expect(repository.findByFirebaseUid('uid-legacy')).resolves.toMatchObject({
      firebaseUid: 'uid-legacy',
      settings: { theme: 'system' },
    });
  });
});
