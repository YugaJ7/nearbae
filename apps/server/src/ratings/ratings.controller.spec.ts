import { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import type { OnboardingGate } from '../users/onboarding-gate';
import type { User } from '../users/user.schema';
import { RatingsController } from './ratings.controller';
import type { RatingsService } from './ratings.service';

describe('RatingsController', () => {
  const identity: VerifiedIdentity = {
    uid: 'u1',
    email: 'u1@example.com',
    emailVerified: true,
    signInProvider: 'password',
    adminClaim: false,
  };
  const user = { _id: new Types.ObjectId() } as unknown as User;
  const promptId = new Types.ObjectId();

  it('rejects invalid promptId on submit and skip with VALIDATION_FAILED', async () => {
    const gate = {
      requireActiveUser: jest.fn().mockResolvedValue(user),
    } as unknown as OnboardingGate;
    const service = {
      listPrompts: jest.fn(),
      submit: jest.fn(),
      skip: jest.fn(),
    } as unknown as RatingsService;
    const controller = new RatingsController(service, gate);

    await expect(
      controller.submitRatings(identity, 'bad-id', {
        ratings: [{ toUserId: new Types.ObjectId().toHexString(), positive: true }],
      }),
    ).rejects.toBeInstanceOf(AppException);

    await expect(controller.skipRatings(identity, 'bad-id')).rejects.toBeInstanceOf(AppException);
  });

  it('forwards list, submit, and skip with parsed promptId', async () => {
    const gate = {
      requireActiveUser: jest.fn().mockResolvedValue(user),
    } as unknown as OnboardingGate;
    const listPrompts = jest.fn().mockResolvedValue({ items: [] });
    const submit = jest.fn().mockResolvedValue(undefined);
    const skip = jest.fn().mockResolvedValue(undefined);
    const controller = new RatingsController(
      { listPrompts, submit, skip } as unknown as RatingsService,
      gate,
    );

    const listRes = await controller.listRatingPrompts(identity);
    expect(listRes).toEqual({ items: [] });
    expect(listPrompts).toHaveBeenCalledWith(user);

    const entries = [{ toUserId: new Types.ObjectId().toHexString(), positive: true }];
    await controller.submitRatings(identity, promptId.toHexString(), { ratings: entries });
    expect(submit).toHaveBeenCalledWith(user, promptId, entries);

    await controller.skipRatings(identity, promptId.toHexString());
    expect(skip).toHaveBeenCalledWith(user, promptId);
  });
});
