import { mongo, Types, type Model } from 'mongoose';

import type { Circle } from './circle.schema';
import { CirclesRepository } from './circles.repository';
import type { Membership } from './membership.schema';
import { storedCircle, storedMembership } from './testing/circle.fixtures';

function duplicateKeyError(keyPattern: Record<string, 1>): mongo.MongoServerError {
  return new mongo.MongoServerError({
    message: 'E11000 duplicate key',
    code: 11000,
    keyPattern,
  });
}

function makeModels() {
  const exec = jest.fn();
  const limit = jest.fn(() => ({ lean: () => ({ exec }), exec }));
  const sort = jest.fn(() => ({ limit }));
  const find = jest.fn(() => ({ sort, limit, lean: () => ({ exec }) }));
  const findOne = jest.fn(() => ({ lean: () => ({ exec }) }));
  const findById = jest.fn(() => ({ lean: () => ({ exec }) }));
  const findOneAndUpdate = jest.fn(() => ({ exec }));
  const findOneAndDelete = jest.fn(() => ({ lean: () => ({ exec }) }));
  const updateOne = jest.fn(() => ({ exec }));
  const aggregate = jest.fn(() => ({ exec }));
  const create = jest.fn();
  const countDocuments = jest.fn(() => ({ exec }));

  const circleModel = {
    find,
    findOne,
    findById,
    findOneAndUpdate,
    updateOne,
    aggregate,
    create,
  } as unknown as Model<Circle>;

  const membershipModel = {
    find,
    findOne,
    findOneAndDelete,
    create,
    countDocuments,
  } as unknown as Model<Membership>;

  return {
    circleModel,
    membershipModel,
    exec,
    find,
    sort,
    limit,
    findOne,
    findOneAndUpdate,
    findOneAndDelete,
    aggregate,
    create,
    countDocuments,
  };
}

describe('CirclesRepository', () => {
  it('search uses $geoNear first stage with womenOnly filter when near is provided', async () => {
    const m = makeModels();
    const circle = storedCircle();
    m.exec.mockResolvedValue([{ ...circle, distanceM: 123.4 }]);

    const repo = new CirclesRepository(m.circleModel, m.membershipModel);
    const hits = await repo.search({
      near: { lat: 28.6331, lng: 77.4465 },
      query: 'ABES',
      excludeWomenOnly: true,
      limit: 10,
    });

    expect(hits).toHaveLength(1);
    expect(hits[0]?.distanceM).toBe(123.4);
    expect(m.aggregate).toHaveBeenCalledWith([
      {
        $geoNear: {
          near: { type: 'Point', coordinates: [77.4465, 28.6331] },
          distanceField: 'distanceM',
          spherical: true,
          maxDistance: 50_000,
          query: {
            status: 'active',
            womenOnly: { $ne: true },
            $or: [{ name: /ABES/i }, { landmark: /ABES/i }],
          },
        },
      },
      { $limit: 10 },
    ]);
  });

  it('search uses $text query sorted by textScore when only query is provided', async () => {
    const m = makeModels();
    const circle = storedCircle();
    m.exec.mockResolvedValue([circle]);

    const repo = new CirclesRepository(m.circleModel, m.membershipModel);
    const hits = await repo.search({
      query: 'hostel',
      excludeWomenOnly: false,
      limit: 20,
    });

    expect(hits).toEqual([{ circle, distanceM: null }]);
    expect(m.find).toHaveBeenCalledWith(
      { status: 'active', $text: { $search: 'hostel' } },
      { score: { $meta: 'textScore' } },
    );
    expect(m.sort).toHaveBeenCalledWith({ score: { $meta: 'textScore' } });
    expect(m.limit).toHaveBeenCalledWith(20);
  });

  it('createCircle returns duplicate_invite_code on inviteCode E11000', async () => {
    const m = makeModels();
    m.create.mockRejectedValue(duplicateKeyError({ inviteCode: 1 }));
    const repo = new CirclesRepository(m.circleModel, m.membershipModel);
    const creatorId = new Types.ObjectId();

    const result = await repo.createCircle({
      name: 'Test Circle',
      type: 'hostel',
      city: 'Ghaziabad',
      location: { type: 'Point', coordinates: [77.4465, 28.6331] },
      inviteCode: '7KQ2M9XR',
      emailDomains: [],
      womenOnly: false,
      adminIds: [creatorId],
      memberCount: 1,
      status: 'active',
      createdBy: creatorId,
    });
    expect(result).toBe('duplicate_invite_code');
  });

  it('createMembership returns already_member on E11000', async () => {
    const m = makeModels();
    m.create.mockRejectedValue(duplicateKeyError({ userId: 1, circleId: 1 }));
    const repo = new CirclesRepository(m.circleModel, m.membershipModel);

    const result = await repo.createMembership({
      userId: new Types.ObjectId(),
      circleId: new Types.ObjectId(),
      role: 'member',
      verifiedBy: 'code',
    });
    expect(result).toBe('already_member');
  });

  it('findByIds skips query when ids array is empty', async () => {
    const m = makeModels();
    const repo = new CirclesRepository(m.circleModel, m.membershipModel);
    await expect(repo.findByIds([])).resolves.toEqual([]);
    expect(m.find).not.toHaveBeenCalled();
  });

  it('deleteMembership uses findOneAndDelete lean', async () => {
    const m = makeModels();
    const membership = storedMembership();
    m.exec.mockResolvedValue(membership);
    const repo = new CirclesRepository(m.circleModel, m.membershipModel);

    await expect(repo.deleteMembership(membership.userId, membership.circleId)).resolves.toBe(
      membership,
    );
    expect(m.findOneAndDelete).toHaveBeenCalledWith({
      userId: membership.userId,
      circleId: membership.circleId,
    });
  });
});
