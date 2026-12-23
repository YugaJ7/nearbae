import { Types } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import type { ErrorCode } from '../../common/errors/error-code';
import type { GroupWrite } from '../group-mutator';
import type { Group, GroupMemberDoc, PaymentStatus } from '../group.schema';
import { groupFixture, memberFixture, paymentFixture } from '../testing/group.fixtures';
import {
  decideBecomeHost,
  decideMarkItemUnavailable,
  decideMarkOrderPlaced,
  decideMarkReceived,
  decideSetMeetingPoint,
  decideSetMyItems,
} from './decisions';

const NOW = new Date('2026-12-18T21:10:00.000Z');
const REMINDED_AT = new Date('2026-12-18T21:00:00.000Z');
const RESETTABLE: readonly PaymentStatus[] = ['sent', 'cash_proposed', 'confirmed', 'cash_agreed'];

type Doc = Readonly<Record<string, unknown>>;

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

function setOf(write: GroupWrite | null): Doc {
  return assertWrite(write).update.$set ?? {};
}

function setPath(target: Doc, path: readonly string[], value: unknown): Doc {
  const [head, ...rest] = path;
  if (head === undefined) return target;
  if (rest.length === 0) return { ...target, [head]: value };
  return { ...target, [head]: setPath(target[head] as Doc, rest, value) };
}

/** The group after a decision's `$set` (top-level fields and `members.<i>.<path>` entries). */
function applyWrite(group: Group, write: GroupWrite | null): Group {
  return Object.entries(setOf(write)).reduce<Group>((acc, [path, value]) => {
    const [root, index, ...rest] = path.split('.');
    if (root !== 'members' || index === undefined) return { ...acc, [path]: value };
    const members = acc.members.map((m, i) =>
      i === Number(index)
        ? (setPath(m as unknown as Doc, rest, value) as unknown as GroupMemberDoc)
        : m,
    );
    return { ...acc, members };
  }, group);
}

describe('group action decisions', () => {
  describe('decideBecomeHost', () => {
    it('promotes a member in host_needed -> open, clears hostNeededSince, and pins hostUpiId', () => {
      const m1 = memberFixture();
      const m2 = memberFixture({ payment: paymentFixture({ status: 'sent', method: 'upi' }) });
      const group = groupFixture({
        status: 'host_needed',
        hostId: null,
        hostNeededSince: NOW,
        hostNudgeSentAt: NOW,
        members: [m1, m2],
      });

      const write = assertWrite(decideBecomeHost(group, m1.userId, 'm1@okicici'));
      const next = applyWrite(group, write);
      expect(next.status).toBe('open');
      expect(next.hostId).toEqual(m1.userId);
      expect(next.hostUpiId).toBe('m1@okicici');
      expect(next.hostNeededSince).toBeNull();
      expect(next.hostNudgeSentAt).toBeNull();
      const [first, second] = next.members;
      expect(first?.role).toBe('host');
      expect(first?.payment.status).toBe('not_applicable');
      expect(second?.role).toBe('joiner');
      expect(second?.payment.status).toBe('pending');
      expect(write.change).toEqual({ kind: 'host_changed', actorId: m1.userId });
    });

    it.each(RESETTABLE)(
      'resets another active member from %s to pending, keeping the reminder throttle',
      (status) => {
        const newHost = memberFixture({ payment: paymentFixture({ status: 'sent' }) });
        const other = memberFixture({
          payment: paymentFixture({
            status,
            method: status.startsWith('cash') ? 'cash' : 'upi',
            sentAt: NOW,
            confirmedAt: status === 'confirmed' || status === 'cash_agreed' ? NOW : null,
            lastRemindedAt: REMINDED_AT,
          }),
        });
        const group = groupFixture({ status: 'host_needed', members: [newHost, other] });

        const write = decideBecomeHost(group, newHost.userId, null);
        const next = applyWrite(group, write);
        expect(next.members[0]?.payment).toEqual(paymentFixture({ status: 'not_applicable' }));
        expect(next.members[1]?.payment).toEqual(
          paymentFixture({ status: 'pending', lastRemindedAt: REMINDED_AT }),
        );
        expect(setOf(write)).toHaveProperty(['members.1.payment.status'], 'pending');
        expect(setOf(write)).not.toHaveProperty(['members.1.payment.lastRemindedAt']);
      },
    );

    it('leaves pending payments and members who left untouched', () => {
      const newHost = memberFixture();
      const pending = memberFixture({ payment: paymentFixture({ lastRemindedAt: REMINDED_AT }) });
      const left = memberFixture({
        state: 'left',
        leftAt: NOW,
        payment: paymentFixture({ status: 'confirmed', method: 'upi' }),
      });
      const group = groupFixture({ status: 'host_needed', members: [newHost, pending, left] });

      const set = setOf(decideBecomeHost(group, newHost.userId, null));
      expect(Object.keys(set).filter((k) => k.startsWith('members.1.'))).toEqual([]);
      expect(Object.keys(set).filter((k) => k.startsWith('members.2.'))).toEqual([]);
    });

    it('allows host change in open when unlocked: demotes the old host, resets cash proposed to them', () => {
      const host = memberFixture({ role: 'host' });
      const caller = memberFixture({ payment: paymentFixture({ status: 'cash_proposed' }) });
      const cashToOldHost = memberFixture({
        payment: paymentFixture({ status: 'cash_proposed', method: 'cash', sentAt: NOW }),
      });
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        hostUpiId: 'old@upi',
        members: [host, caller, cashToOldHost],
      });

      const next = applyWrite(group, decideBecomeHost(group, caller.userId, null));
      expect(next.hostId).toEqual(caller.userId);
      expect(next.hostUpiId).toBeNull();
      const [first, second, third] = next.members;
      expect(first?.role).toBe('joiner');
      expect(first?.payment.status).toBe('pending');
      expect(second?.role).toBe('host');
      expect(second?.payment.status).toBe('not_applicable');
      expect(third?.payment).toEqual(paymentFixture({ status: 'pending' }));
    });

    it('writes member fields by index, never the whole members array', () => {
      const rejoined = memberFixture();
      const leftEntry = { ...rejoined, state: 'left' as const, leftAt: NOW };
      const other = memberFixture();
      const group = groupFixture({ status: 'host_needed', members: [leftEntry, other, rejoined] });

      const write = decideBecomeHost(group, rejoined.userId, null);
      const set = setOf(write);
      expect(set).not.toHaveProperty('members');
      expect(set['members.2.role']).toBe('host');
      expect(set).not.toHaveProperty(['members.0.role']);
      expect(applyWrite(group, write).members[0]?.state).toBe('left');
    });

    it('returns null if caller is already the host in open, and throws HOST_CHANGE_LOCKED when locked', () => {
      const host = memberFixture({ role: 'host' });
      const paidJoiner = memberFixture({
        payment: paymentFixture({ status: 'sent', method: 'upi' }),
      });
      const otherJoiner = memberFixture();
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        members: [host, paidJoiner, otherJoiner],
      });

      expect(decideBecomeHost(group, host.userId, 'host@upi')).toBeNull();
      expectAppError(
        () => decideBecomeHost(group, otherJoiner.userId, 'other@upi'),
        'HOST_CHANGE_LOCKED',
        409,
      );
      expectAppError(() => decideBecomeHost(group, new Types.ObjectId(), null), 'NOT_FOUND', 404);
      expectAppError(
        () => decideBecomeHost({ ...group, status: 'ordered' }, otherJoiner.userId, null),
        'GROUP_NOT_OPEN',
        409,
      );
    });
  });

  describe('decideSetMeetingPoint', () => {
    it('sets trimmed meetingPoint for any member in every live status', () => {
      const host = memberFixture({ role: 'host' });
      const group = groupFixture({ status: 'ordered', hostId: host.userId, members: [host] });

      const write = assertWrite(
        decideSetMeetingPoint(group, host.userId, { label: '  Main Gate ', note: '   ' }, NOW),
      );
      expect(write.update.$set).toEqual({
        meetingPoint: { label: 'Main Gate', note: null, setBy: host.userId, setAt: NOW },
      });
      expect(write.change).toEqual({ kind: 'meeting_point', actorId: host.userId });

      const hostless = memberFixture();
      expect(
        decideSetMeetingPoint(
          groupFixture({ status: 'host_needed', members: [hostless, memberFixture()] }),
          hostless.userId,
          { label: 'Gate' },
          NOW,
        ),
      ).not.toBeNull();

      expectAppError(
        () =>
          decideSetMeetingPoint(
            { ...group, status: 'closed' },
            host.userId,
            { label: 'Gate', note: 'Guard' },
            NOW,
          ),
        'GROUP_NOT_OPEN',
        409,
      );
    });

    it('is a no-op when the label and note are unchanged, a write when either changes', () => {
      const host = memberFixture({ role: 'host' });
      const joiner = memberFixture();
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        members: [host, joiner],
        meetingPoint: { label: 'Main Gate', note: null, setBy: host.userId, setAt: NOW },
      });

      expect(
        decideSetMeetingPoint(group, joiner.userId, { label: ' Main Gate ', note: ' ' }, NOW),
      ).toBeNull();
      expect(
        decideSetMeetingPoint(group, joiner.userId, { label: 'Main Gate', note: 'Guard' }, NOW),
      ).not.toBeNull();
      expect(
        decideSetMeetingPoint(group, joiner.userId, { label: 'Back Gate' }, NOW),
      ).not.toBeNull();
    });
  });

  describe('decideSetMyItems', () => {
    it('replaces items, computes shareInr from amountInr when omitted, resets settled payment, clears itemUnavailable', () => {
      const host = memberFixture({ role: 'host' });
      const joiner = memberFixture({
        shareInr: 50,
        itemUnavailable: true,
        payment: paymentFixture({ status: 'confirmed', method: 'upi', sentAt: NOW }),
      });
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        members: [host, joiner],
      });

      const decision = decideSetMyItems(group, joiner.userId, [
        { name: 'Milk', quantity: 2, amountInr: 68 },
        { name: 'Bread', quantity: 1, amountInr: null },
      ]);
      const updated = applyWrite(group, decision.write).members[1];
      expect(updated?.items).toHaveLength(2);
      expect(updated?.shareInr).toBe(68);
      expect(updated?.itemUnavailable).toBe(false);
      expect(updated?.payment.status).toBe('pending');
      expect(decision.shareChanged).toBe(true);
      expect(decision.write.change).toEqual({ kind: 'items_changed', actorId: joiner.userId });
      expect(setOf(decision.write)).not.toHaveProperty('members');
    });

    it.each(RESETTABLE)('resets a %s payment to pending when the share changes', (status) => {
      const host = memberFixture({ role: 'host' });
      const joiner = memberFixture({
        shareInr: 80,
        payment: paymentFixture({
          status,
          method: status.startsWith('cash') ? 'cash' : 'upi',
          sentAt: NOW,
          lastRemindedAt: REMINDED_AT,
        }),
      });
      const group = groupFixture({ status: 'open', hostId: host.userId, members: [host, joiner] });

      const decision = decideSetMyItems(
        group,
        joiner.userId,
        [{ name: 'Paneer', quantity: 1, amountInr: 90 }],
        undefined,
      );
      expect(decision.shareChanged).toBe(true);
      expect(applyWrite(group, decision.write).members[1]?.payment).toEqual(
        paymentFixture({ status: 'pending', lastRemindedAt: REMINDED_AT }),
      );
      expect(setOf(decision.write)).not.toHaveProperty(['members.1.payment.lastRemindedAt']);
    });

    it('keeps the payment when only the items change (same share) and reports no share change', () => {
      const host = memberFixture({ role: 'host' });
      const confirmed = paymentFixture({ status: 'confirmed', method: 'upi', sentAt: NOW });
      const joiner = memberFixture({ shareInr: 40, payment: confirmed });
      const group = groupFixture({ status: 'open', hostId: host.userId, members: [host, joiner] });

      const decision = decideSetMyItems(group, joiner.userId, [
        { name: 'Whole wheat bread', quantity: 1, amountInr: 40 },
      ]);
      expect(decision.shareChanged).toBe(false);
      expect(applyWrite(group, decision.write).members[1]?.payment).toEqual(confirmed);
    });

    it('reports a changed share, but not a first entry, without touching pending or host payments', () => {
      const host = memberFixture({ role: 'host', shareInr: 10 });
      const joiner = memberFixture({ shareInr: 0 });
      const group = groupFixture({ status: 'open', hostId: host.userId, members: [host, joiner] });
      const items = [{ name: 'Chips', quantity: 1, amountInr: 20 }];

      const joinerDecision = decideSetMyItems(group, joiner.userId, items);
      expect(joinerDecision.shareChanged).toBe(false);
      expect(applyWrite(group, joinerDecision.write).members[1]?.payment.status).toBe('pending');

      const hostDecision = decideSetMyItems(group, host.userId, items);
      expect(hostDecision.shareChanged).toBe(true);
      expect(applyWrite(group, hostDecision.write).members[0]?.payment.status).toBe(
        'not_applicable',
      );
    });

    it('uses shareInr override when provided and rejects share > 20000 or ordered status', () => {
      const joiner = memberFixture();
      const group = groupFixture({ status: 'host_needed', members: [joiner] });

      const decision = decideSetMyItems(
        group,
        joiner.userId,
        [{ name: 'Milk', quantity: 1, amountInr: 30 }],
        45,
      );
      expect(applyWrite(group, decision.write).members[0]?.shareInr).toBe(45);

      expectAppError(
        () =>
          decideSetMyItems(group, joiner.userId, [
            { name: 'Expensive', quantity: 1, amountInr: 20001 },
          ]),
        'VALIDATION_FAILED',
        400,
      );
      expectAppError(
        () => decideSetMyItems({ ...group, status: 'ordered' }, joiner.userId, []),
        'GROUP_NOT_OPEN',
        409,
      );
    });
  });

  describe('decideMarkItemUnavailable', () => {
    it('sets itemUnavailable on active joiner in open, idempotent if already true', () => {
      const host = memberFixture({ role: 'host' });
      const joiner = memberFixture({ itemUnavailable: false });
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        members: [host, joiner],
      });

      const write = assertWrite(decideMarkItemUnavailable(group, host.userId, joiner.userId));
      expect(setOf(write)).toEqual({ 'members.1.itemUnavailable': true });
      expect(applyWrite(group, write).members[1]?.itemUnavailable).toBe(true);
      expect(write.change).toEqual({
        kind: 'item_unavailable',
        actorId: host.userId,
        targetId: joiner.userId,
      });

      expect(
        decideMarkItemUnavailable(
          { ...group, members: [host, { ...joiner, itemUnavailable: true }] },
          host.userId,
          joiner.userId,
        ),
      ).toBeNull();

      expectAppError(
        () => decideMarkItemUnavailable(group, joiner.userId, joiner.userId),
        'NOT_HOST',
        403,
      );
      expectAppError(
        () => decideMarkItemUnavailable(group, host.userId, host.userId),
        'NOT_FOUND',
        404,
      );
      expectAppError(
        () =>
          decideMarkItemUnavailable({ ...group, status: 'ordered' }, host.userId, joiner.userId),
        'GROUP_NOT_OPEN',
        409,
      );
    });
  });

  describe('decideMarkOrderPlaced', () => {
    it('transitions open -> ordered when ready, otherwise throws payment-rules error', () => {
      const host = memberFixture({ role: 'host' });
      const joiner = memberFixture({
        items: [{ name: 'Milk', quantity: 1, amountInr: 34 }],
        payment: paymentFixture({ status: 'confirmed', method: 'upi' }),
      });
      const group = groupFixture({
        status: 'open',
        hostId: host.userId,
        members: [host, joiner],
      });

      const write = decideMarkOrderPlaced(group, host.userId, NOW);
      expect(write.update.$set).toEqual({
        status: 'ordered',
        orderPlacedAt: NOW,
        remindersSent: 0,
      });
      expect(write.change).toEqual({ kind: 'order_placed', actorId: host.userId });

      expectAppError(() => decideMarkOrderPlaced(group, joiner.userId, NOW), 'NOT_HOST', 403);
      expectAppError(
        () =>
          decideMarkOrderPlaced(
            {
              ...group,
              members: [host, { ...joiner, payment: paymentFixture({ status: 'pending' }) }],
            },
            host.userId,
            NOW,
          ),
        'PAYMENTS_NOT_SETTLED',
        409,
      );
    });
  });

  describe('decideMarkReceived', () => {
    it('sets receivedAt in ordered, rejects non-ordered or duplicate calls', () => {
      const host = memberFixture({ role: 'host' });
      const joiner = memberFixture();
      const group = groupFixture({
        status: 'ordered',
        hostId: host.userId,
        members: [host, joiner],
      });

      const write = decideMarkReceived(group, joiner.userId, NOW);
      expect(setOf(write)).toEqual({ 'members.1.receivedAt': NOW });
      expect(write.change).toEqual({ kind: 'received', actorId: joiner.userId });

      expectAppError(
        () =>
          decideMarkReceived(
            { ...group, members: [host, { ...joiner, receivedAt: NOW }] },
            joiner.userId,
            NOW,
          ),
        'ALREADY_RECEIVED',
        409,
      );
      expectAppError(
        () => decideMarkReceived({ ...group, status: 'open' }, joiner.userId, NOW),
        'GROUP_NOT_ORDERED',
        409,
      );
    });
  });
});
