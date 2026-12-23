import { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import type { Group } from '../groups/group.schema';
import type { OnboardingGate } from '../users/onboarding-gate';
import type { User } from '../users/user.schema';
import type { Request } from './request.schema';
import type { RequestAcceptService } from './request-accept.service';
import { RequestsController } from './requests.controller';
import type { RequestsService } from './requests.service';

function makeQueryModel(result: unknown) {
  return {
    find: jest.fn().mockReturnValue({
      lean: jest.fn().mockReturnValue({
        exec: jest.fn().mockResolvedValue(result),
      }),
    }),
  };
}

describe('RequestsController', () => {
  const identity: VerifiedIdentity = {
    uid: 'u1',
    email: 'u1@example.com',
    emailVerified: true,
    signInProvider: 'password',
    adminClaim: false,
  };
  const fromUserId = new Types.ObjectId();
  const toUserId = new Types.ObjectId();
  const fromIntentId = new Types.ObjectId();
  const toIntentId = new Types.ObjectId();
  const requestId = new Types.ObjectId();
  const groupId = new Types.ObjectId();
  const now = new Date('2026-12-08T21:04:00.000Z');
  const expiresAt = new Date('2026-12-08T21:05:00.000Z');

  const user = { _id: fromUserId } as unknown as User;

  const sampleRequest: Request = {
    _id: requestId,
    fromUserId,
    toUserId,
    fromIntentId,
    toIntentId,

    platform: 'blinkit',
    fromCartValueInr: 34,
    fromGapInr: 165,
    distanceM: 30,
    groupId: null,
    status: 'pending',
    cancelReason: null,
    expiresAt,
    respondedAt: null,
    purgeAt: new Date(expiresAt.getTime() + 86_400_000),
    createdAt: now,
    updatedAt: now,
  };

  const sampleGroup: Group = {
    _id: groupId,
    origin: 'match',
    platform: 'blinkit',
    hostId: toUserId,
    hostUpiId: 'neha@oksbi',
    members: [
      {
        userId: toUserId,
        role: 'host',
        state: 'active',
        items: [],
        cartValueInr: 0,
        gapInr: 0,
        shareInr: 170,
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
      {
        userId: fromUserId,
        role: 'joiner',
        state: 'active',
        items: [],
        cartValueInr: 0,
        gapInr: 0,
        shareInr: 34,
        feeSavedInr: 0,
        payment: {
          status: 'pending',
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
    activeCount: 2,
    status: 'open',
    version: 1,
    freeDeliveryThresholdInr: 199,
    hostNeededSince: null,
    hostNudgeSentAt: null,
    meetingPoint: null,
    orderPlacedAt: null,
    remindersSent: 0,
    closeReason: null,
    createdAt: now,
    updatedAt: now,
  };

  function makeController(
    overrides: {
      requestsService?: Partial<RequestsService>;
      acceptService?: Partial<RequestAcceptService>;
    } = {},
  ) {
    const requireOnboardedUser = jest.fn().mockResolvedValue(user);
    const requireActiveUser = jest.fn().mockResolvedValue(user);
    const gate = {
      requireOnboardedUser,
      requireActiveUser,
    } as unknown as OnboardingGate;
    const usersModel = makeQueryModel([
      {
        _id: fromUserId,
        name: 'Aditi',
        avatar: { type: 'initial', value: 'blue' },
        stats: { ratingUp: 1, ratingDown: 0, ordersPooled: 0, feesSavedInr: 0 },
      },
      {
        _id: toUserId,
        name: 'Neha',
        avatar: { type: 'preset', value: 'fox' },
        stats: { ratingUp: 5, ratingDown: 0, ordersPooled: 2, feesSavedInr: 0 },
      },
    ]);
    const controller = new RequestsController(
      overrides.requestsService as RequestsService,
      overrides.acceptService as RequestAcceptService,
      gate,
      usersModel as never,
    );
    return { controller, requireOnboardedUser, requireActiveUser };
  }

  it('sendRequest requires onboarded user and returns mapped RequestDto', async () => {
    const send = jest.fn().mockResolvedValue(sampleRequest);
    const { controller, requireOnboardedUser } = makeController({ requestsService: { send } });

    const res = await controller.sendRequest(identity, { toIntentId: toIntentId.toHexString() });
    expect(requireOnboardedUser).toHaveBeenCalledWith(identity);
    expect(send).toHaveBeenCalledWith(user, toIntentId);
    expect(res.id).toBe(requestId.toHexString());
    expect(res.fromCartValueInr).toBe(34);
    expect(res.fromGapInr).toBe(165);
    expect(res.joinedImmediately).toBe(false);
  });

  it('listRequests requires active user and handles empty and non-empty lists', async () => {
    const list = jest.fn().mockResolvedValueOnce([]).mockResolvedValueOnce([sampleRequest]);
    const { controller, requireActiveUser } = makeController({ requestsService: { list } });

    const empty = await controller.listRequests(identity, { direction: 'in' });
    expect(empty).toEqual({ items: [] });
    expect(requireActiveUser).toHaveBeenCalledWith(identity);

    const nonEmpty = await controller.listRequests(identity, {
      direction: 'out',
      status: 'pending',
    });
    expect(nonEmpty.items).toHaveLength(1);
    expect(list).toHaveBeenCalledWith(user, 'out', 'pending');
  });

  it('getRequest validates requestId and delegates to getForUser', async () => {
    const getForUser = jest.fn().mockResolvedValue(sampleRequest);
    const { controller } = makeController({ requestsService: { getForUser } });

    await expect(controller.getRequest(identity, 'bad')).rejects.toBeInstanceOf(AppException);
    const res = await controller.getRequest(identity, requestId.toHexString());
    expect(res.id).toBe(requestId.toHexString());
    expect(getForUser).toHaveBeenCalledWith(user, requestId);
  });

  it('acceptRequest requires onboarded user and returns RequestAcceptedDto', async () => {
    const accept = jest.fn().mockResolvedValue({
      request: { ...sampleRequest, status: 'accepted', groupId },
      group: sampleGroup,
      endedIntents: [],
      cancelled: [],
    });
    const { controller, requireOnboardedUser } = makeController({ acceptService: { accept } });

    await expect(controller.acceptRequest(identity, 'bad')).rejects.toBeInstanceOf(AppException);
    const res = await controller.acceptRequest(identity, requestId.toHexString());
    expect(requireOnboardedUser).toHaveBeenCalledWith(identity);
    expect(res.request.status).toBe('accepted');
    expect(res.group.id).toBe(groupId.toHexString());
  });

  it('declineRequest and cancelRequest require active user and validate requestId', async () => {
    const decline = jest.fn().mockResolvedValue({ ...sampleRequest, status: 'declined' });
    const cancel = jest.fn().mockResolvedValue({
      ...sampleRequest,
      status: 'cancelled',
      cancelReason: 'sender_cancelled',
    });
    const { controller } = makeController({ requestsService: { decline, cancel } });

    await expect(controller.declineRequest(identity, 'bad')).rejects.toBeInstanceOf(AppException);
    const declined = await controller.declineRequest(identity, requestId.toHexString());
    expect(declined.status).toBe('declined');

    await expect(controller.cancelRequest(identity, 'bad')).rejects.toBeInstanceOf(AppException);
    const cancelled = await controller.cancelRequest(identity, requestId.toHexString());
    expect(cancelled.status).toBe('cancelled');
    expect(cancelled.cancelReason).toBe('sender_cancelled');
  });
});
