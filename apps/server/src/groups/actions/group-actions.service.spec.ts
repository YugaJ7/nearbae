import { HttpStatus, Logger } from '@nestjs/common';
import { type Model, Types } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import type { Intent } from '../../intents/intent.schema';
import type { NearbyFanout } from '../../realtime/nearby-fanout';
import type { User } from '../../users/user.schema';
import type { GroupCloser } from '../close/group-closer';
import type { GroupDecision, GroupMutator } from '../group-mutator';
import type { Group, GroupMemberDoc } from '../group.schema';
import type { GroupTimers } from '../lifecycle/group-timers';
import { groupFixture, memberFixture, paymentFixture } from '../testing/group.fixtures';
import type { GroupActionMessages } from './group-action-messages';
import { GroupActionsService } from './group-actions.service';

describe('GroupActionsService', () => {
  const hostId = new Types.ObjectId();
  const joinerId = new Types.ObjectId();
  const hostUser = { _id: hostId, upiId: 'host@oksbi', name: 'Neha Sharma' } as unknown as User;
  const joinerUser = { _id: joinerId, name: 'Kunal Verma' } as unknown as User;

  function setup() {
    const mutate = jest.fn();
    const close = jest.fn().mockResolvedValue(null);
    const send = jest.fn().mockResolvedValue({ status: 'sent', sent: 1, failed: 0 });
    const updateMany = jest
      .fn()
      .mockReturnValue({ exec: jest.fn().mockResolvedValue({ modifiedCount: 1 }) });
    const liveIntents: unknown[] = [{ _id: 'intent-1' }];
    const find = jest.fn().mockReturnValue({
      lean: () => ({ exec: jest.fn().mockResolvedValue(liveIntents) }),
    });
    const onIntentMatched = jest.fn().mockResolvedValue(undefined);
    const groups = { findById: jest.fn(), updateOne: jest.fn() };
    const messages = {
      post: jest.fn().mockResolvedValue(undefined),
      postWithMemberName: jest.fn().mockResolvedValue(undefined),
    };
    const timers = { disarm: jest.fn(), armDeliveryReminders: jest.fn() };
    const warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);

    const service = new GroupActionsService(
      { mutate } as unknown as GroupMutator,
      { close } as unknown as GroupCloser,
      groups as unknown as Model<Group>,
      { updateMany, find } as unknown as Model<Intent>,
      { send },
      { onIntentMatched } as unknown as NearbyFanout,
      messages as unknown as GroupActionMessages,
      timers as unknown as GroupTimers,
    );

    return {
      service,
      mutate,
      close,
      groups,
      updateMany,
      send,
      find,
      onIntentMatched,
      messages,
      timers,
      warn,
    };
  }

  /** The mutator runs the real decision on `current`; a write returns `result` as committed. */
  function decideOn(mutate: jest.Mock, current: Group, result: Group = current): void {
    mutate.mockImplementation(
      (_groupId: Types.ObjectId, userId: Types.ObjectId, decide: GroupDecision) => {
        const me = current.members.find((m) => m.state === 'active' && m.userId.equals(userId));
        const write = decide(current, me as GroupMemberDoc);
        return Promise.resolve({
          group: write === null ? current : result,
          changed: write !== null,
        });
      },
    );
  }

  function findByIdReturns(groups: { findById: jest.Mock }, group: Group | null): void {
    groups.findById.mockReturnValue({
      lean: jest.fn().mockReturnValue({ exec: jest.fn().mockResolvedValue(group) }),
    });
  }

  function updateOneMatches(groups: { updateOne: jest.Mock }, ...matched: number[]): void {
    for (const count of matched) {
      groups.updateOne.mockReturnValueOnce({
        exec: jest.fn().mockResolvedValue({ matchedCount: count, modifiedCount: count }),
      });
    }
  }

  function openGroup(joiner: Partial<GroupMemberDoc> = {}, overrides: Partial<Group> = {}): Group {
    return groupFixture({
      status: 'open',
      hostId,
      hostUpiId: 'host@oksbi',
      members: [
        memberFixture({ userId: hostId, role: 'host' }),
        memberFixture({ userId: joinerId, shareInr: 40, ...joiner }),
      ],
      ...overrides,
    });
  }

  afterEach(() => {
    jest.restoreAllMocks();
  });

  describe('becomeHost', () => {
    it('disarms the host-dropout timers and posts host_changed with the first name', async () => {
      const { service, mutate, messages, timers } = setup();
      const group = groupFixture({
        status: 'host_needed',
        members: [memberFixture({ userId: hostId }), memberFixture({ userId: joinerId })],
      });
      decideOn(mutate, group);

      await service.becomeHost(hostUser, group._id);

      expect(timers.disarm).toHaveBeenCalledWith(group._id.toHexString());
      expect(messages.post).toHaveBeenCalledWith(group._id, 'host_changed', { name: 'Neha' });
    });

    it('changes nothing when the caller already hosts', async () => {
      const { service, mutate, messages, timers } = setup();
      const group = openGroup();
      decideOn(mutate, group);

      await expect(service.becomeHost(hostUser, group._id)).resolves.toBe(group);

      expect(timers.disarm).not.toHaveBeenCalled();
      expect(messages.post).not.toHaveBeenCalled();
    });
  });

  describe('setMeetingPoint', () => {
    it('posts meeting_point_set with the stored label', async () => {
      const { service, mutate, messages } = setup();
      const group = openGroup();
      const saved = {
        ...group,
        meetingPoint: { label: 'Main gate', note: null, setBy: joinerId, setAt: new Date() },
      };
      decideOn(mutate, group, saved);

      await service.setMeetingPoint(joinerUser, group._id, { label: ' Main gate ' });

      expect(messages.post).toHaveBeenCalledWith(group._id, 'meeting_point_set', {
        label: 'Main gate',
      });
    });

    it('posts nothing when the meeting point is unchanged', async () => {
      const { service, mutate, messages } = setup();
      const group = openGroup(
        {},
        { meetingPoint: { label: 'Main gate', note: null, setBy: hostId, setAt: new Date() } },
      );
      decideOn(mutate, group);

      await service.setMeetingPoint(joinerUser, group._id, { label: 'Main gate' });

      expect(messages.post).not.toHaveBeenCalled();
    });
  });

  describe('setMyItems', () => {
    const confirmed = paymentFixture({ status: 'confirmed', method: 'upi', sentAt: new Date() });

    it('posts share_changed when a share that was already set changes, paid or not', async () => {
      for (const payment of [confirmed, paymentFixture()]) {
        const { service, mutate, messages } = setup();
        const group = openGroup({ payment });
        decideOn(mutate, group);

        await service.setMyItems(joinerUser, group._id, {
          items: [{ name: 'Paneer', quantity: 1, amountInr: 90 }],
        });

        expect(messages.post).toHaveBeenCalledWith(group._id, 'share_changed', { name: 'Kunal' });
      }
    });

    it('posts nothing for the first share entry', async () => {
      const { service, mutate, messages } = setup();
      const group = openGroup({ shareInr: 0 });
      decideOn(mutate, group);

      await service.setMyItems(joinerUser, group._id, {
        items: [{ name: 'Paneer', quantity: 1, amountInr: 90 }],
      });

      expect(messages.post).not.toHaveBeenCalled();
    });

    it('posts nothing for an item edit with the same share', async () => {
      const { service, mutate, messages } = setup();
      const group = openGroup({ payment: confirmed });
      decideOn(mutate, group);

      await service.setMyItems(joinerUser, group._id, {
        items: [{ name: 'Brown bread', quantity: 1, amountInr: 40 }],
      });

      expect(messages.post).not.toHaveBeenCalled();
    });

    it('follows the decision that was written when the mutator re-decides after a race', async () => {
      const { service, mutate, messages } = setup();
      const stale = openGroup({ payment: confirmed });
      const fresh = openGroup({ shareInr: 90 });
      mutate.mockImplementation(
        (_groupId: Types.ObjectId, _userId: Types.ObjectId, decide: GroupDecision) => {
          decide(stale, stale.members[1] as GroupMemberDoc);
          decide(fresh, fresh.members[1] as GroupMemberDoc);
          return Promise.resolve({ group: fresh, changed: true });
        },
      );

      await service.setMyItems(joinerUser, stale._id, {
        items: [{ name: 'Paneer', quantity: 1, amountInr: 90 }],
      });

      expect(messages.post).not.toHaveBeenCalled();
    });
  });

  describe('payments', () => {
    it('confirmPayment posts payment_confirmed with the payer only when the payment changed', async () => {
      const { service, mutate, messages } = setup();
      const sent = openGroup({ payment: paymentFixture({ status: 'sent', method: 'upi' }) });
      decideOn(mutate, sent);
      await service.confirmPayment(hostUser, sent._id, joinerId);
      expect(messages.postWithMemberName).toHaveBeenCalledWith(
        sent._id,
        'payment_confirmed',
        joinerId,
      );

      const alreadyConfirmed = openGroup({
        payment: paymentFixture({ status: 'confirmed', method: 'upi' }),
      });
      decideOn(mutate, alreadyConfirmed);
      await service.confirmPayment(hostUser, alreadyConfirmed._id, joinerId);
      expect(messages.postWithMemberName).toHaveBeenCalledTimes(1);
    });

    it('posts no system message for payment sent, cash proposed or rejected', async () => {
      const { service, mutate, messages } = setup();
      decideOn(mutate, openGroup());
      await service.markMyPayment(joinerUser, new Types.ObjectId(), 'upi');
      await service.markMyPayment(joinerUser, new Types.ObjectId(), 'cash');
      decideOn(mutate, openGroup({ payment: paymentFixture({ status: 'sent', method: 'upi' }) }));
      await service.rejectPayment(hostUser, new Types.ObjectId(), joinerId);

      expect(mutate).toHaveBeenCalledTimes(3);
      expect(messages.post).not.toHaveBeenCalled();
      expect(messages.postWithMemberName).not.toHaveBeenCalled();
    });
  });

  describe('remindPayment', () => {
    it('writes only lastRemindedAt with a guarded positional update, then pushes', async () => {
      const { service, groups, send, messages } = setup();
      const group = openGroup();
      findByIdReturns(groups, group);
      updateOneMatches(groups, 1);

      await service.remindPayment(hostUser, group._id, joinerId);

      expect(groups.updateOne).toHaveBeenCalledTimes(1);
      const [filter, update, options] = groups.updateOne.mock.calls[0] as [
        Record<string, unknown>,
        { $set: Record<string, unknown> },
        Record<string, unknown>,
      ];
      expect(filter).toMatchObject({ _id: group._id, status: 'open', hostId });
      expect(filter).toHaveProperty('members.$elemMatch', {
        userId: joinerId,
        state: 'active',
        role: 'joiner',
        'payment.status': { $in: ['pending', 'cash_proposed'] },
        $or: [
          { 'payment.lastRemindedAt': null },
          { 'payment.lastRemindedAt': { $lte: expect.any(Date) as Date } },
        ],
      });
      expect(filter).not.toHaveProperty('version');
      expect(Object.keys(update)).toEqual(['$set']);
      expect(Object.keys(update.$set)).toEqual(['members.$[target].payment.lastRemindedAt']);
      expect(options).toEqual({
        arrayFilters: [{ 'target.userId': joinerId, 'target.state': 'active' }],
      });
      expect(send).toHaveBeenCalledWith(
        expect.objectContaining({
          userId: joinerId,
          category: 'order_updates',
          route: `/groups/${group._id.toHexString()}`,
        }),
      );
      expect(messages.post).not.toHaveBeenCalled();
    });

    it('re-reads and retries once when the guard no longer matches', async () => {
      const { service, groups, send } = setup();
      const group = openGroup();
      findByIdReturns(groups, group);
      updateOneMatches(groups, 0, 1);

      await service.remindPayment(hostUser, group._id, joinerId);

      expect(groups.findById).toHaveBeenCalledTimes(2);
      expect(groups.updateOne).toHaveBeenCalledTimes(2);
      expect(send).toHaveBeenCalledTimes(1);
    });

    it('throws SERVICE_UNAVAILABLE when the guard never matches', async () => {
      const { service, groups, send } = setup();
      const group = openGroup();
      findByIdReturns(groups, group);
      updateOneMatches(groups, 0, 0);

      const err = await service
        .remindPayment(hostUser, group._id, joinerId)
        .catch((e: unknown) => e);
      expect(err).toBeInstanceOf(AppException);
      expect((err as AppException).code).toBe('SERVICE_UNAVAILABLE');
      expect((err as AppException).getStatus()).toBe(HttpStatus.SERVICE_UNAVAILABLE);
      expect(send).not.toHaveBeenCalled();
    });

    it('answers REMIND_TOO_SOON from the rules without writing', async () => {
      const { service, groups, send } = setup();
      const group = openGroup({ payment: paymentFixture({ lastRemindedAt: new Date() }) });
      findByIdReturns(groups, group);

      const err = await service
        .remindPayment(hostUser, group._id, joinerId)
        .catch((e: unknown) => e);
      expect((err as AppException).code).toBe('REMIND_TOO_SOON');
      expect(groups.updateOne).not.toHaveBeenCalled();
      expect(send).not.toHaveBeenCalled();
    });
  });

  describe('markItemUnavailable', () => {
    it("posts item_unavailable with the item owner's name only when the flag changed", async () => {
      const { service, mutate, messages } = setup();
      const group = openGroup();
      decideOn(mutate, group);
      await service.markItemUnavailable(hostUser, group._id, joinerId);
      expect(messages.postWithMemberName).toHaveBeenCalledWith(
        group._id,
        'item_unavailable',
        joinerId,
      );

      decideOn(mutate, openGroup({ itemUnavailable: true }));
      await service.markItemUnavailable(hostUser, group._id, joinerId);
      expect(messages.postWithMemberName).toHaveBeenCalledTimes(1);
    });

    it.each(['sent', 'confirmed'] as const)(
      'also reminds the host about the refund when the payment was %s',
      async (status) => {
        const { service, mutate, messages } = setup();
        const group = openGroup({ payment: paymentFixture({ status, method: 'upi' }) });
        decideOn(mutate, group);

        await service.markItemUnavailable(hostUser, group._id, joinerId);

        expect(messages.postWithMemberName).toHaveBeenLastCalledWith(
          group._id,
          'refund_item_unavailable',
          joinerId,
        );
      },
    );
  });

  describe('markOrderPlaced', () => {
    it('arms delivery reminders, posts order_placed and ends linked intents as matched', async () => {
      const { service, mutate, updateMany, find, onIntentMatched, messages, timers } = setup();
      const placedAt = new Date('2026-12-18T21:30:00.000Z');
      const group = groupFixture({ status: 'ordered', hostId, orderPlacedAt: placedAt });
      mutate.mockResolvedValue({ group, changed: true });

      const result = await service.markOrderPlaced(hostUser, group._id);

      expect(result).toBe(group);
      expect(timers.armDeliveryReminders).toHaveBeenCalledWith(group._id.toHexString(), placedAt);
      expect(messages.post).toHaveBeenCalledWith(group._id, 'order_placed', { name: 'Neha' });
      expect(find).toHaveBeenCalledWith({ groupId: group._id, status: 'active' });
      expect(onIntentMatched).toHaveBeenCalledWith({ _id: 'intent-1' });
      expect(updateMany).toHaveBeenCalledWith(
        { _id: { $in: ['intent-1'] }, status: 'active' },
        {
          $set: { status: 'matched', expiresAt: expect.any(Date) as Date },
          $unset: { location: 1 },
        },
      );
    });
  });

  describe('markReceived', () => {
    const now = new Date();
    const host = memberFixture({ userId: hostId, role: 'host', receivedAt: null });
    const joiner = memberFixture({ userId: joinerId, receivedAt: now });
    const closeGuard = {
      status: 'ordered',
      members: { $not: { $elemMatch: { state: 'active', receivedAt: null } } },
    };

    function fullGroup(): Group {
      return groupFixture({
        status: 'ordered',
        version: 5,
        hostId,
        members: [{ ...host, receivedAt: now }, joiner],
      });
    }

    it('closes the group as completed only when every active member has received', async () => {
      const { service, mutate, close, timers } = setup();
      const partialGroup = groupFixture({
        status: 'ordered',
        version: 4,
        hostId,
        members: [host, joiner],
      });
      mutate.mockResolvedValueOnce({ group: partialGroup, changed: true });

      await service.markReceived(joinerUser, partialGroup._id);
      expect(close).not.toHaveBeenCalled();

      const full = fullGroup();
      mutate.mockResolvedValueOnce({ group: full, changed: true });
      close.mockResolvedValueOnce({ group: full, reason: 'completed' });

      const snapshot = await service.markReceived(hostUser, full._id);
      expect(snapshot).toBe(full);
      expect(close).toHaveBeenCalledWith(
        full._id,
        'completed',
        closeGuard,
        expect.any(Date) as Date,
      );
      expect(timers.disarm).toHaveBeenCalledWith(full._id.toHexString());
    });

    it('still answers with the received snapshot when the completed close throws', async () => {
      const { service, mutate, close, timers, warn } = setup();
      const full = fullGroup();
      mutate.mockResolvedValue({ group: full, changed: true });
      close.mockRejectedValue(new Error('transaction aborted'));

      await expect(service.markReceived(hostUser, full._id)).resolves.toBe(full);

      expect(warn).toHaveBeenCalledWith(
        { groupId: full._id.toHexString(), err: 'Error' },
        'completed close failed after the last received; left for the sweeper',
      );
      expect(timers.disarm).not.toHaveBeenCalled();
    });

    it('retries the close when the caller already received and everyone has', async () => {
      const { service, mutate, close, groups } = setup();
      const full = fullGroup();
      mutate.mockRejectedValue(
        new AppException('ALREADY_RECEIVED', 'already', HttpStatus.CONFLICT),
      );
      findByIdReturns(groups, full);

      await expect(service.markReceived(hostUser, full._id)).resolves.toBe(full);

      expect(close).toHaveBeenCalledWith(
        full._id,
        'completed',
        closeGuard,
        expect.any(Date) as Date,
      );
    });
  });
});
