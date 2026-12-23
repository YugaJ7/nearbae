import { Types } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import type { ErrorCode } from '../../common/errors/error-code';
import type { GroupWrite } from '../group-mutator';
import type { GroupMemberDoc } from '../group.schema';
import { groupFixture, memberFixture, paymentFixture } from '../testing/group.fixtures';
import {
  assertReadyToOrder,
  confirmPayment,
  isHostChangeLocked,
  markPayment,
  rejectPayment,
  REMIND_INTERVAL_MS,
  remindPayment,
} from './payment-rules';

const NOW = new Date('2026-12-18T21:00:00.000Z');

function expectAppError(fn: () => unknown, code: ErrorCode, status?: number): void {
  let caught: unknown;
  try {
    fn();
  } catch (err: unknown) {
    caught = err;
  }
  expect(caught).toBeInstanceOf(AppException);
  expect((caught as AppException).code).toBe(code);
  if (status !== undefined) {
    expect((caught as AppException).getStatus()).toBe(status);
  }
}

function assertWrite(write: GroupWrite | null): GroupWrite {
  if (write === null) throw new Error('Expected GroupWrite, got null');
  return write;
}

function writtenMembers(write: GroupWrite | null): readonly GroupMemberDoc[] {
  const w = assertWrite(write);
  return (w.update.$set as { members: readonly GroupMemberDoc[] }).members;
}

describe('payment-rules', () => {
  describe('a joiner who left and rejoined (two member entries)', () => {
    it.each(['upi', 'cash'] as const)('%s payment changes only the active entry', (method) => {
      const host = memberFixture({ role: 'host' });
      const old = memberFixture({ state: 'left', leftAt: new Date() });
      const rejoined = memberFixture({ userId: old.userId, shareInr: 60 });
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        hostUpiId: 'host@oksbi',
        members: [old, host, rejoined],
      });

      const write = markPayment(group, old.userId, method, new Date());

      const members = (write?.update as { $set: { members: GroupMemberDoc[] } }).$set.members;
      expect(members[0]).toEqual(old);
      expect(members.filter((m) => m.state === 'active')).toHaveLength(2);
      expect(members[2]?.payment.status).toBe(method === 'upi' ? 'sent' : 'cash_proposed');
    });
  });

  describe('markPayment', () => {
    it('moves pending -> sent for UPI when host has UPI and shareInr >= 1', () => {
      const host = memberFixture({ role: 'host' });
      const joiner = memberFixture({
        shareInr: 50,
        payment: paymentFixture({ status: 'pending' }),
      });
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        hostUpiId: 'host@oksbi',
        members: [host, joiner],
      });

      const write = assertWrite(markPayment(group, joiner.userId, 'upi', NOW));
      const updated = writtenMembers(write)[1];
      expect(updated?.payment.status).toBe('sent');
      expect(updated?.payment.method).toBe('upi');
      expect(updated?.payment.sentAt).toEqual(NOW);
      expect(write.change).toEqual({
        kind: 'payment',
        actorId: joiner.userId,
        targetId: joiner.userId,
      });
    });

    it('moves cash_proposed -> sent for UPI and is idempotent when already sent', () => {
      const host = memberFixture({ role: 'host' });
      const joinerCash = memberFixture({
        shareInr: 50,
        payment: paymentFixture({ status: 'cash_proposed', method: 'cash' }),
      });
      const joinerSent = memberFixture({
        shareInr: 50,
        payment: paymentFixture({ status: 'sent', method: 'upi', sentAt: NOW }),
      });
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        hostUpiId: 'host@oksbi',
        members: [host, joinerCash, joinerSent],
      });

      const write = assertWrite(markPayment(group, joinerCash.userId, 'upi', NOW));
      const updated = writtenMembers(write)[1];
      expect(updated?.payment.status).toBe('sent');
      expect(updated?.payment.method).toBe('upi');

      expect(markPayment(group, joinerSent.userId, 'upi', NOW)).toBeNull();
    });

    it('moves pending or sent -> cash_proposed for cash and is idempotent when already cash_proposed', () => {
      const host = memberFixture({ role: 'host' });
      const jPending = memberFixture({ shareInr: 40 });
      const jSent = memberFixture({
        shareInr: 40,
        payment: paymentFixture({ status: 'sent', method: 'upi' }),
      });
      const jCash = memberFixture({
        shareInr: 40,
        payment: paymentFixture({ status: 'cash_proposed', method: 'cash' }),
      });
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        hostUpiId: null,
        members: [host, jPending, jSent, jCash],
      });

      const w1 = markPayment(group, jPending.userId, 'cash', NOW);
      expect(writtenMembers(w1)[1]?.payment.status).toBe('cash_proposed');
      const w2 = markPayment(group, jSent.userId, 'cash', NOW);
      expect(writtenMembers(w2)[2]?.payment.status).toBe('cash_proposed');
      expect(markPayment(group, jCash.userId, 'cash', NOW)).toBeNull();
    });

    it('rejects UPI when hostUpiId is null (HOST_HAS_NO_UPI)', () => {
      const host = memberFixture({ role: 'host' });
      const joiner = memberFixture({ shareInr: 40 });
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        hostUpiId: null,
        members: [host, joiner],
      });

      expectAppError(() => markPayment(group, joiner.userId, 'upi', NOW), 'HOST_HAS_NO_UPI', 409);
    });

    it('rejects when shareInr < 1 (SHARE_REQUIRED)', () => {
      const host = memberFixture({ role: 'host' });
      const joiner = memberFixture({ shareInr: 0 });
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        hostUpiId: 'host@oksbi',
        members: [host, joiner],
      });

      expectAppError(() => markPayment(group, joiner.userId, 'upi', NOW), 'SHARE_REQUIRED', 409);
      expectAppError(() => markPayment(group, joiner.userId, 'cash', NOW), 'SHARE_REQUIRED', 409);
    });

    it('rejects settled states with PAYMENT_STATE_INVALID and non-joiners/non-open groups', () => {
      const host = memberFixture({ role: 'host' });
      const jConfirmed = memberFixture({
        shareInr: 40,
        payment: paymentFixture({ status: 'confirmed', method: 'upi' }),
      });
      const jAgreed = memberFixture({
        shareInr: 40,
        payment: paymentFixture({ status: 'cash_agreed', method: 'cash' }),
      });
      const openGroup = groupFixture({
        status: 'open',
        hostId: host.userId,
        hostUpiId: 'host@oksbi',
        members: [host, jConfirmed, jAgreed],
      });

      expectAppError(
        () => markPayment(openGroup, jConfirmed.userId, 'upi', NOW),
        'PAYMENT_STATE_INVALID',
        409,
      );
      expectAppError(
        () => markPayment(openGroup, jConfirmed.userId, 'cash', NOW),
        'PAYMENT_STATE_INVALID',
        409,
      );
      expectAppError(
        () => markPayment(openGroup, jAgreed.userId, 'upi', NOW),
        'PAYMENT_STATE_INVALID',
        409,
      );
      expectAppError(
        () => markPayment(openGroup, jAgreed.userId, 'cash', NOW),
        'PAYMENT_STATE_INVALID',
        409,
      );
      expectAppError(() => markPayment(openGroup, host.userId, 'upi', NOW), 'NOT_JOINER', 403);
      expectAppError(
        () => markPayment(openGroup, new Types.ObjectId(), 'upi', NOW),
        'NOT_FOUND',
        404,
      );

      const orderedGroup = groupFixture({ ...openGroup, status: 'ordered' });
      expectAppError(
        () => markPayment(orderedGroup, jConfirmed.userId, 'upi', NOW),
        'GROUP_NOT_OPEN',
        409,
      );
    });
  });

  describe('confirmPayment', () => {
    it('confirms sent -> confirmed and cash_proposed -> cash_agreed, idempotent on settled', () => {
      const host = memberFixture({ role: 'host' });
      const jSent = memberFixture({
        shareInr: 50,
        payment: paymentFixture({ status: 'sent', method: 'upi' }),
      });
      const jCash = memberFixture({
        shareInr: 50,
        payment: paymentFixture({ status: 'cash_proposed', method: 'cash' }),
      });
      const jConfirmed = memberFixture({
        shareInr: 50,
        payment: paymentFixture({ status: 'confirmed', method: 'upi' }),
      });
      const jPending = memberFixture({ shareInr: 50 });
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        members: [host, jSent, jCash, jConfirmed, jPending],
      });

      const w1 = assertWrite(confirmPayment(group, host.userId, jSent.userId, NOW));
      const m1 = writtenMembers(w1)[1];
      expect(m1?.payment.status).toBe('confirmed');
      expect(m1?.payment.confirmedAt).toEqual(NOW);
      expect(w1.change).toEqual({
        kind: 'payment',
        actorId: host.userId,
        targetId: jSent.userId,
      });

      const w2 = confirmPayment(group, host.userId, jCash.userId, NOW);
      const m2 = writtenMembers(w2)[2];
      expect(m2?.payment.status).toBe('cash_agreed');
      expect(m2?.payment.confirmedAt).toEqual(NOW);

      expect(confirmPayment(group, host.userId, jConfirmed.userId, NOW)).toBeNull();
      expectAppError(
        () => confirmPayment(group, host.userId, jPending.userId, NOW),
        'PAYMENT_STATE_INVALID',
        409,
      );
      expectAppError(
        () => confirmPayment(group, host.userId, host.userId, NOW),
        'PAYMENT_STATE_INVALID',
        409,
      );
      expectAppError(() => confirmPayment(group, jSent.userId, jCash.userId, NOW), 'NOT_HOST', 403);
      expectAppError(
        () => confirmPayment(group, host.userId, new Types.ObjectId(), NOW),
        'NOT_FOUND',
        404,
      );
    });
  });

  describe('rejectPayment', () => {
    it('rejects sent / cash_proposed -> pending and clears method/timestamps', () => {
      const host = memberFixture({ role: 'host' });
      const jSent = memberFixture({
        shareInr: 50,
        payment: paymentFixture({ status: 'sent', method: 'upi', sentAt: NOW }),
      });
      const jCash = memberFixture({
        shareInr: 50,
        payment: paymentFixture({ status: 'cash_proposed', method: 'cash', sentAt: NOW }),
      });
      const jPending = memberFixture({ shareInr: 50 });
      const jConfirmed = memberFixture({
        shareInr: 50,
        payment: paymentFixture({
          status: 'confirmed',
          method: 'upi',
          sentAt: NOW,
          confirmedAt: NOW,
        }),
      });
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        members: [host, jSent, jCash, jPending, jConfirmed],
      });

      const w1 = rejectPayment(group, host.userId, jSent.userId);
      expect(writtenMembers(w1)[1]?.payment).toMatchObject({
        status: 'pending',
        method: null,
        sentAt: null,
        confirmedAt: null,
      });

      const w2 = rejectPayment(group, host.userId, jCash.userId);
      expect(writtenMembers(w2)[2]?.payment.status).toBe('pending');

      expect(rejectPayment(group, host.userId, jPending.userId)).toBeNull();
      expectAppError(
        () => rejectPayment(group, host.userId, jConfirmed.userId),
        'PAYMENT_STATE_INVALID',
        409,
      );
      expectAppError(() => rejectPayment(group, jSent.userId, jCash.userId), 'NOT_HOST', 403);
    });
  });

  describe('remindPayment', () => {
    it('sets lastRemindedAt for pending/cash_proposed and throttles within REMIND_INTERVAL_MS', () => {
      const host = memberFixture({ role: 'host' });
      const jPending = memberFixture({ shareInr: 50 });
      const remindedAt = new Date(NOW.getTime() - REMIND_INTERVAL_MS + 1000);
      const jCash = memberFixture({
        shareInr: 50,
        payment: paymentFixture({
          status: 'cash_proposed',
          lastRemindedAt: remindedAt,
        }),
      });
      const jSent = memberFixture({
        shareInr: 50,
        payment: paymentFixture({ status: 'sent' }),
      });
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        members: [host, jPending, jCash, jSent],
      });

      const nextMembers = remindPayment(group, host.userId, jPending.userId, NOW);
      expect(nextMembers[1]?.payment.lastRemindedAt).toEqual(NOW);

      expectAppError(
        () => remindPayment(group, host.userId, jCash.userId, NOW),
        'REMIND_TOO_SOON',
        429,
      );

      const afterInterval = new Date(remindedAt.getTime() + REMIND_INTERVAL_MS);
      const okMembers = remindPayment(group, host.userId, jCash.userId, afterInterval);
      expect(okMembers[2]?.payment.lastRemindedAt).toEqual(afterInterval);

      expectAppError(
        () => remindPayment(group, host.userId, jSent.userId, NOW),
        'PAYMENT_STATE_INVALID',
        409,
      );
      expectAppError(
        () => remindPayment(group, jPending.userId, jCash.userId, NOW),
        'NOT_HOST',
        403,
      );
    });
  });

  describe('isHostChangeLocked', () => {
    it('returns true only if an active joiner has sent, confirmed, or cash_agreed', () => {
      const host = memberFixture({ role: 'host' });
      const pending = memberFixture({ payment: paymentFixture({ status: 'pending' }) });
      const cashProposed = memberFixture({ payment: paymentFixture({ status: 'cash_proposed' }) });
      const leftConfirmed = memberFixture({
        state: 'left',
        payment: paymentFixture({ status: 'confirmed' }),
      });

      expect(
        isHostChangeLocked(
          groupFixture({ status: 'open', members: [host, pending, cashProposed, leftConfirmed] }),
        ),
      ).toBe(false);

      for (const status of ['sent', 'confirmed', 'cash_agreed'] as const) {
        const paid = memberFixture({ payment: paymentFixture({ status }) });
        expect(isHostChangeLocked(groupFixture({ status: 'open', members: [host, paid] }))).toBe(
          true,
        );
      }
    });
  });

  describe('assertReadyToOrder', () => {
    it('checks member count, items, unavailable flag, and payment settlement in order', () => {
      const hostNoItems = memberFixture({ role: 'host', items: [] });
      expectAppError(
        () => {
          assertReadyToOrder(groupFixture({ status: 'open', members: [hostNoItems] }));
        },
        'NOT_ENOUGH_MEMBERS',
        409,
      );

      const joinerNoItems = memberFixture({ items: [], itemUnavailable: true });
      expectAppError(
        () => {
          assertReadyToOrder(
            groupFixture({ status: 'open', members: [hostNoItems, joinerNoItems] }),
          );
        },
        'ITEMS_MISSING',
        409,
      );

      const joinerUnavailable = memberFixture({
        items: [{ name: 'Milk', quantity: 1, amountInr: 30 }],
        itemUnavailable: true,
        payment: paymentFixture({ status: 'pending' }),
      });
      expectAppError(
        () => {
          assertReadyToOrder(
            groupFixture({ status: 'open', members: [hostNoItems, joinerUnavailable] }),
          );
        },
        'ITEM_UNAVAILABLE_UNRESOLVED',
        409,
      );

      const joinerUnsettled = memberFixture({
        items: [{ name: 'Milk', quantity: 1, amountInr: 30 }],
        itemUnavailable: false,
        payment: paymentFixture({ status: 'sent' }),
      });
      expectAppError(
        () => {
          assertReadyToOrder(
            groupFixture({ status: 'open', members: [hostNoItems, joinerUnsettled] }),
          );
        },
        'PAYMENTS_NOT_SETTLED',
        409,
      );

      const joinerReady = memberFixture({
        items: [{ name: 'Milk', quantity: 1, amountInr: 30 }],
        itemUnavailable: false,
        payment: paymentFixture({ status: 'confirmed' }),
      });
      const leftEmpty = memberFixture({ state: 'left', items: [] });
      expect(() => {
        assertReadyToOrder(
          groupFixture({ status: 'open', members: [hostNoItems, joinerReady, leftEmpty] }),
        );
      }).not.toThrow();
    });
  });
});
