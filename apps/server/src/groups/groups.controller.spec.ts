import { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import type { OnboardingGate } from '../users/onboarding-gate';
import type { User } from '../users/user.schema';
import type { Group } from './group.schema';
import { GroupsController } from './groups.controller';
import type { GroupsService } from './groups.service';

function makeQueryModel(result: unknown) {
  return {
    find: jest.fn().mockReturnValue({
      lean: jest.fn().mockReturnValue({
        exec: jest.fn().mockResolvedValue(result),
      }),
    }),
  };
}

describe('GroupsController', () => {
  const identity: VerifiedIdentity = {
    uid: 'u1',
    email: 'u1@example.com',
    emailVerified: true,
    signInProvider: 'password',
    adminClaim: false,
  };
  const userId = new Types.ObjectId();
  const groupId = new Types.ObjectId();
  const user = { _id: userId } as unknown as User;
  const now = new Date('2026-12-08T21:04:10.000Z');

  it('rejects invalid groupId with VALIDATION_FAILED', async () => {
    const requireActiveUser = jest.fn().mockResolvedValue(user);
    const gate = { requireActiveUser } as unknown as OnboardingGate;
    const getForMember = jest.fn();
    const service = { getForMember } as unknown as GroupsService;
    const controller = new GroupsController(service, gate, makeQueryModel([]) as never);

    await expect(controller.getGroup(identity, 'not-an-object-id')).rejects.toBeInstanceOf(
      AppException,
    );
    expect(getForMember).not.toHaveBeenCalled();
  });

  it('returns mapped GroupDto for an active member', async () => {
    const requireActiveUser = jest.fn().mockResolvedValue(user);
    const gate = { requireActiveUser } as unknown as OnboardingGate;
    const group: Group = {
      _id: groupId,
      origin: 'match',
      platform: 'blinkit',
      hostId: userId,
      hostUpiId: 'u1@upi',
      members: [
        {
          userId,
          role: 'host',
          state: 'active',
          items: [],
          cartValueInr: 0,
          gapInr: 0,
          shareInr: 100,
          feeSavedInr: 0,
          payment: {
            status: 'not_applicable',
            method: null,
            sentAt: null,
            confirmedAt: null,
            lastRemindedAt: null,
          },
          itemUnavailable: false,
          receivedAt: null,
          joinedAt: now,
          leftAt: null,
        },
      ],
      activeCount: 1,
      status: 'open',
      version: 1,
      freeDeliveryThresholdInr: null,
      hostNeededSince: null,
      hostNudgeSentAt: null,
      meetingPoint: null,
      orderPlacedAt: null,
      remindersSent: 0,
      closeReason: null,
      createdAt: now,
      updatedAt: now,
    };
    const getForMember = jest.fn().mockResolvedValue(group);
    const service = { getForMember } as unknown as GroupsService;
    const usersModel = makeQueryModel([
      {
        _id: userId,
        name: 'Asha',
        avatar: { type: 'initial', value: 'blue' },
        stats: { ordersCompleted: 0, ratingUp: 1, ratingDown: 0 },
      },
    ]);
    const controller = new GroupsController(service, gate, usersModel as never);

    const dto = await controller.getGroup(identity, groupId.toHexString());
    expect(dto.id).toBe(groupId.toHexString());
    expect(dto.hostUpiId).toBe('u1@upi');
    expect(dto.members[0]?.user.name).toBe('Asha');
    expect(getForMember).toHaveBeenCalledWith(user, groupId);
  });
});
