import { HttpStatus } from '@nestjs/common';
import { mongo, Types } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import type { Intent } from '../../intents/intent.schema';
import { LocationFuzzer } from '../../intents/location-fuzz';
import type { User } from '../../users/user.schema';
import type { Group } from '../group.schema';
import { groupFixture, memberFixture } from '../testing/group.fixtures';
import { FindMoreService } from './find-more.service';

const NOW = new Date('2026-12-18T21:00:00.000Z');
const BODY = { location: { lat: 12.9716, lng: 77.5946 }, landmark: 'Block C lobby' };

function leanExec(result: unknown) {
  return { lean: () => ({ exec: () => Promise.resolve(result) }) };
}

function makeUser(id: Types.ObjectId): User {
  return {
    _id: id,
    firebaseUid: `uid-${id.toHexString()}`,
    name: 'Test User',
    status: 'active',
  } as unknown as User;
}

function duplicateKeyError(): mongo.MongoServerError {
  return new mongo.MongoServerError({ message: 'E11000 duplicate key', code: 11000 });
}

async function caught(promise: Promise<unknown>): Promise<AppException> {
  const error: unknown = await promise.then(
    () => null,
    (err: unknown) => err,
  );
  if (!(error instanceof AppException)) throw new Error('expected an AppException');
  return error;
}

/** An open group whose second member (a joiner) is the caller; `reload` is the re-check read. */
function setup(group: Group, reload: Group | null = group) {
  const caller = group.members[1];
  if (caller === undefined) throw new Error('fixture needs two members');
  const intentId = new Types.ObjectId();
  const created = (doc: Record<string, unknown>): Intent =>
    ({ ...doc, _id: intentId, createdAt: NOW, updatedAt: NOW }) as unknown as Intent;

  const groups = {
    findById: jest.fn().mockReturnValueOnce(leanExec(group)).mockReturnValueOnce(leanExec(reload)),
  };
  const intents = {
    create: jest.fn((doc: Record<string, unknown>) =>
      Promise.resolve({ toObject: () => created(doc) }),
    ),
  };
  const intentsRepo = {
    expireStale: jest.fn().mockResolvedValue([]),
    findActiveByUserId: jest.fn().mockResolvedValue(null),
  };
  const intentsService = { stop: jest.fn().mockResolvedValue(undefined) };
  const intentEvents = {
    onIntentCreated: jest.fn().mockResolvedValue(undefined),
    onIntentExpired: jest.fn().mockResolvedValue(undefined),
  };
  const release = jest.fn();
  const locationWrites = { reserve: jest.fn(() => release) };

  const service = new FindMoreService(
    groups as never,
    intents as never,
    intentsRepo as never,
    intentsService as never,
    intentEvents as never,
    new LocationFuzzer(0),
    locationWrites as never,
  );
  const user = makeUser(caller.userId);
  return {
    service,
    user,
    caller,
    intentId,
    groups,
    intents,
    intentsRepo,
    intentsService,
    intentEvents,
    release,
    locationWrites,
    findMore: () => service.findMore(user, group._id, BODY, NOW),
  };
}

function openGroup(): Group {
  const host = memberFixture({ role: 'host' });
  const joiner = memberFixture({ cartValueInr: 140, gapInr: 59 });
  return groupFixture({
    status: 'open',
    hostId: host.userId,
    hostNeededSince: null,
    members: [host, joiner],
  });
}

describe('FindMoreService.findMore', () => {
  it('creates an active intent for the group from the member snapshot', async () => {
    const group = openGroup();
    const ctx = setup(group);

    const dto = await ctx.findMore();

    expect(ctx.intents.create).toHaveBeenCalledWith(
      expect.objectContaining({
        userId: ctx.caller.userId,
        groupId: group._id,
        platform: group.platform,
        cartValueInr: 140,
        freeDeliveryGapInr: 59,
        radiusM: 50,
        landmark: 'Block C lobby',
        status: 'active',
        renewCount: 0,
      }),
    );
    expect(dto).toMatchObject({
      id: ctx.intentId.toHexString(),
      groupId: group._id.toHexString(),
      radiusM: 50,
      status: 'active',
    });
    expect(ctx.locationWrites.reserve).toHaveBeenCalledWith(ctx.caller.userId.toHexString(), NOW);
    expect(ctx.intentEvents.onIntentCreated).toHaveBeenCalledTimes(1);
    expect(ctx.intentsService.stop).not.toHaveBeenCalled();
    expect(ctx.groups.findById).toHaveBeenCalledTimes(2);
  });

  it('throws NOT_FOUND when the group does not exist', async () => {
    const group = openGroup();
    const ctx = setup(group);
    ctx.groups.findById.mockReset().mockReturnValue(leanExec(null));

    const error = await caught(ctx.findMore());

    expect(error.code).toBe('NOT_FOUND');
    expect(ctx.intents.create).not.toHaveBeenCalled();
  });

  it('throws GROUP_FULL when four members are already in', async () => {
    const group = openGroup();
    const full = { ...group, members: [...group.members, memberFixture(), memberFixture()] };
    const ctx = setup({ ...full, activeCount: 4 });

    const error = await caught(ctx.findMore());

    expect(error.code).toBe('GROUP_FULL');
    expect(error.getStatus()).toBe(HttpStatus.CONFLICT);
    expect(ctx.intents.create).not.toHaveBeenCalled();
  });

  it('throws GROUP_NOT_OPEN once the order is placed', async () => {
    const ctx = setup({ ...openGroup(), status: 'ordered' });

    const error = await caught(ctx.findMore());

    expect(error.code).toBe('GROUP_NOT_OPEN');
    expect(ctx.intents.create).not.toHaveBeenCalled();
  });

  it('fans out expired intents, then throws INTENT_ALREADY_ACTIVE for a live one', async () => {
    const ctx = setup(openGroup());
    const expired = { _id: new Types.ObjectId() };
    ctx.intentsRepo.expireStale.mockResolvedValue([expired]);
    ctx.intentsRepo.findActiveByUserId.mockResolvedValue({ _id: new Types.ObjectId() });

    const error = await caught(ctx.findMore());

    expect(error.code).toBe('INTENT_ALREADY_ACTIVE');
    expect(ctx.intentEvents.onIntentExpired).toHaveBeenCalledWith(expired);
    expect(ctx.locationWrites.reserve).not.toHaveBeenCalled();
  });

  it('throws THROTTLED from the location-write budget without creating an intent', async () => {
    const ctx = setup(openGroup());
    ctx.locationWrites.reserve.mockImplementation(() => {
      throw new AppException('THROTTLED', 'slow down', HttpStatus.TOO_MANY_REQUESTS);
    });

    const error = await caught(ctx.findMore());

    expect(error.code).toBe('THROTTLED');
    expect(ctx.intents.create).not.toHaveBeenCalled();
  });

  it('releases the location budget when the insert fails', async () => {
    const ctx = setup(openGroup());
    const failure = new Error('insert failed');
    ctx.intents.create.mockRejectedValue(failure);

    await expect(ctx.findMore()).rejects.toBe(failure);
    expect(ctx.release).toHaveBeenCalledTimes(1);
  });

  it('maps a duplicate-key insert to INTENT_ALREADY_ACTIVE and releases the budget', async () => {
    const ctx = setup(openGroup());
    ctx.intents.create.mockRejectedValue(duplicateKeyError());

    const error = await caught(ctx.findMore());

    expect(error.code).toBe('INTENT_ALREADY_ACTIVE');
    expect(ctx.release).toHaveBeenCalledTimes(1);
  });

  describe('race with a group change after the insert', () => {
    it('ends the new intent and throws NOT_FOUND when the group is gone', async () => {
      const ctx = setup(openGroup(), null);

      const error = await caught(ctx.findMore());

      expect(error.code).toBe('NOT_FOUND');
      expect(ctx.intentsService.stop).toHaveBeenCalledWith(ctx.user, ctx.intentId.toHexString());
      expect(ctx.intentEvents.onIntentCreated).not.toHaveBeenCalled();
    });

    it('ends the new intent and throws GROUP_NOT_OPEN when the group was ordered or closed', async () => {
      const group = openGroup();
      const ctx = setup(group, { ...group, status: 'closed' });

      const error = await caught(ctx.findMore());

      expect(error.code).toBe('GROUP_NOT_OPEN');
      expect(ctx.intentsService.stop).toHaveBeenCalledWith(ctx.user, ctx.intentId.toHexString());
      expect(ctx.intentEvents.onIntentCreated).not.toHaveBeenCalled();
    });

    it('still throws the group error when the close already ended the intent', async () => {
      const ctx = setup(openGroup(), null);
      ctx.intentsService.stop.mockRejectedValue(
        new AppException('INTENT_NOT_ACTIVE', 'not active', HttpStatus.CONFLICT),
      );

      const error = await caught(ctx.findMore());

      expect(error.code).toBe('NOT_FOUND');
    });

    it('still throws the group error when ending the intent fails unexpectedly', async () => {
      const ctx = setup(openGroup(), null);
      ctx.intentsService.stop.mockRejectedValue(new Error('db down'));

      const error = await caught(ctx.findMore());

      expect(error.code).toBe('NOT_FOUND');
    });
  });
});
