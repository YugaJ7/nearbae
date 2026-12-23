import { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { User } from '../users/user.schema';
import type { RatingPrompt } from './rating-prompt.schema';
import { RatingsService } from './ratings.service';

function makeSession(withTransactionImpl?: (fn: () => Promise<void>) => Promise<void>) {
  return {
    withTransaction: jest.fn(withTransactionImpl ?? ((fn: () => Promise<void>) => fn())),
    endSession: jest.fn().mockResolvedValue(undefined),
  };
}

function makePromptFindOne(prompt: RatingPrompt | null) {
  const exec = jest.fn().mockResolvedValue(prompt);
  const lean = jest.fn().mockReturnValue({ exec });
  const session = jest.fn().mockReturnValue({ lean });
  return jest.fn().mockReturnValue({ session });
}

describe('RatingsService', () => {
  const userId = new Types.ObjectId();
  const targetA = new Types.ObjectId();
  const targetB = new Types.ObjectId();
  const promptId = new Types.ObjectId();
  const user = { _id: userId } as unknown as User;
  const now = new Date('2026-12-08T10:00:00.000Z');

  const openPrompt: RatingPrompt = {
    _id: promptId,
    userId,
    orderRef: new Types.ObjectId().toHexString(),
    platform: 'blinkit',
    closedAt: new Date('2026-12-08T09:00:00.000Z'),
    expiresAt: new Date('2026-12-09T09:00:00.000Z'),
    targets: [
      { userId: targetA, firstName: 'Neha', avatar: { type: 'initial', value: 'N' } },
      { userId: targetB, firstName: 'Kunal', avatar: { type: 'preset', value: 'blue' } },
    ],
  };

  it('lists unexpired prompts for the caller', async () => {
    const exec = jest.fn().mockResolvedValue([openPrompt]);
    const lean = jest.fn().mockReturnValue({ exec });
    const sort = jest.fn().mockReturnValue({ lean });
    const find = jest.fn().mockReturnValue({ sort });

    const service = new RatingsService({} as never, { find } as never, {} as never, {} as never);

    const res = await service.listPrompts(user, now);

    expect(find).toHaveBeenCalledWith({ userId, expiresAt: { $gt: now } });
    expect(res.items).toHaveLength(1);
    expect(res.items[0]?.id).toBe(promptId.toHexString());
    expect(res.items[0]?.targets[0]?.userId).toBe(targetA.toHexString());
  });

  it('rejects duplicate toUserId or tags on negative rating with VALIDATION_FAILED', async () => {
    const service = new RatingsService({} as never, {} as never, {} as never, {} as never);

    await expect(
      service.submit(user, promptId, [
        { toUserId: targetA.toHexString(), positive: true },
        { toUserId: targetA.toHexString(), positive: false },
      ]),
    ).rejects.toMatchObject({ code: 'VALIDATION_FAILED' });

    await expect(
      service.submit(user, promptId, [
        { toUserId: targetA.toHexString(), positive: false, tags: ['friendly'] },
      ]),
    ).rejects.toMatchObject({ code: 'VALIDATION_FAILED' });
  });

  it('throws NOT_FOUND when prompt is missing or expired', async () => {
    const session = makeSession();
    const connection = { startSession: jest.fn().mockResolvedValue(session) };
    const findOne = makePromptFindOne(null);

    const service = new RatingsService(
      connection as never,
      { findOne } as never,
      {} as never,
      {} as never,
    );

    await expect(
      service.submit(user, promptId, [{ toUserId: targetA.toHexString(), positive: true }], now),
    ).rejects.toBeInstanceOf(AppException);
    expect(session.endSession).toHaveBeenCalled();
  });

  it('throws RATING_NOT_ALLOWED when a target is not on the prompt', async () => {
    const session = makeSession();
    const connection = { startSession: jest.fn().mockResolvedValue(session) };
    const findOne = makePromptFindOne(openPrompt);

    const service = new RatingsService(
      connection as never,
      { findOne } as never,
      {} as never,
      {} as never,
    );

    await expect(
      service.submit(
        user,
        promptId,
        [{ toUserId: new Types.ObjectId().toHexString(), positive: true }],
        now,
      ),
    ).rejects.toMatchObject({ code: 'RATING_NOT_ALLOWED' });
  });

  it('inserts ratings, increments user stats, and deletes the prompt in one transaction', async () => {
    const session = makeSession();
    const connection = { startSession: jest.fn().mockResolvedValue(session) };
    const findOne = makePromptFindOne(openPrompt);
    const deleteOne = jest
      .fn()
      .mockReturnValue({ exec: jest.fn().mockResolvedValue({ deletedCount: 1 }) });
    const insertMany = jest.fn().mockResolvedValue([]);
    const updateOne = jest
      .fn()
      .mockReturnValue({ exec: jest.fn().mockResolvedValue({ modifiedCount: 1 }) });

    const service = new RatingsService(
      connection as never,
      { findOne, deleteOne } as never,
      { insertMany } as never,
      { updateOne } as never,
    );

    await service.submit(
      user,
      promptId,
      [
        { toUserId: targetA.toHexString(), positive: true, tags: ['paid_on_time'] },
        { toUserId: targetB.toHexString(), positive: false },
      ],
      now,
    );

    expect(insertMany).toHaveBeenCalledWith(
      [
        {
          orderRef: openPrompt.orderRef,
          fromUserId: userId,
          toUserId: targetA,
          positive: true,
          tags: ['paid_on_time'],
        },
        {
          orderRef: openPrompt.orderRef,
          fromUserId: userId,
          toUserId: targetB,
          positive: false,
          tags: [],
        },
      ],
      { session },
    );
    expect(updateOne).toHaveBeenCalledWith(
      { _id: targetA },
      { $inc: { 'stats.ratingUp': 1 } },
      { session },
    );
    expect(updateOne).toHaveBeenCalledWith(
      { _id: targetB },
      { $inc: { 'stats.ratingDown': 1 } },
      { session },
    );
    expect(deleteOne).toHaveBeenCalledWith({ _id: promptId }, { session });
  });

  it('treats duplicate-key race on ratings insert as 204 success', async () => {
    const session = makeSession();
    const connection = { startSession: jest.fn().mockResolvedValue(session) };
    const findOne = makePromptFindOne(openPrompt);
    const insertMany = jest.fn().mockRejectedValue({ code: 11000 });
    const raceDelete = jest.fn().mockReturnValue({ exec: jest.fn().mockResolvedValue({}) });

    const service = new RatingsService(
      connection as never,
      { findOne, deleteOne: raceDelete } as never,
      { insertMany } as never,
      {} as never,
    );

    await expect(
      service.submit(user, promptId, [{ toUserId: targetA.toHexString(), positive: true }], now),
    ).resolves.toBeUndefined();
    expect(raceDelete).toHaveBeenCalledWith({ _id: promptId, userId: user._id });
    expect(session.endSession).toHaveBeenCalled();
  });

  it('skips by deleting only the caller prompt', async () => {
    const exec = jest.fn().mockResolvedValue({ deletedCount: 0 });
    const deleteOne = jest.fn().mockReturnValue({ exec });
    const service = new RatingsService(
      {} as never,
      { deleteOne } as never,
      {} as never,
      {} as never,
    );

    await service.skip(user, promptId);
    expect(deleteOne).toHaveBeenCalledWith({ _id: promptId, userId });
  });
});
