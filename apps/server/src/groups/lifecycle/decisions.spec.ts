import { HttpStatus } from '@nestjs/common';
import { Types } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import type { Group, GroupMemberDoc } from '../group.schema';
import { groupFixture, memberFixture, paymentFixture } from '../testing/group.fixtures';
import { decideLeave, type LeaveDecision, requireFindMoreAllowed } from './decisions';

const NOW = new Date('2026-12-18T21:00:00.000Z');
const EARLIER = new Date('2026-12-18T20:30:00.000Z');

function hostMember(): GroupMemberDoc {
  return memberFixture({ role: 'host', payment: paymentFixture({ status: 'not_applicable' }) });
}

function thrown(fn: () => unknown): AppException {
  try {
    fn();
  } catch (err: unknown) {
    if (err instanceof AppException) return err;
    throw err;
  }
  throw new Error('expected an AppException');
}

function mutateOf(decision: LeaveDecision): Extract<LeaveDecision, { kind: 'mutate' }> {
  if (decision.kind !== 'mutate') throw new Error(`expected mutate, got ${decision.kind}`);
  return decision;
}

function membersOf(decision: LeaveDecision): GroupMemberDoc[] {
  const set = mutateOf(decision).write.update.$set as Record<string, unknown>;
  return set.members as GroupMemberDoc[];
}

/** An open group of the host plus one joiner per given payment. */
function openGroup(joiners: GroupMemberDoc[]): { host: GroupMemberDoc; group: Group } {
  const host = hostMember();
  const group = groupFixture({
    status: 'open',
    hostId: host.userId,
    hostUpiId: 'host@upi',
    hostNeededSince: null,
    members: [host, ...joiners],
  });
  return { host, group };
}

describe('decideLeave', () => {
  it('throws LEAVE_NOT_ALLOWED when group is ordered', () => {
    const host = hostMember();
    const joiner = memberFixture();
    const group = groupFixture({ status: 'ordered', hostId: host.userId, members: [host, joiner] });

    const error = thrown(() => decideLeave(group, joiner, NOW));
    expect(error.code).toBe('LEAVE_NOT_ALLOWED');
    expect(error.getStatus()).toBe(HttpStatus.CONFLICT);
  });

  it('throws 404 when group is closed', () => {
    const m1 = memberFixture();
    const group = groupFixture({ status: 'closed', members: [m1, memberFixture()] });

    const error = thrown(() => decideLeave(group, m1, NOW));
    expect(error.code).toBe('NOT_FOUND');
    expect(error.getStatus()).toBe(HttpStatus.NOT_FOUND);
  });

  it('returns close when a joiner leaves and fewer than 2 active members remain', () => {
    const { group } = openGroup([memberFixture()]);
    const joiner = group.members[1];
    if (joiner === undefined) throw new Error('fixture');

    expect(decideLeave({ ...group, version: 4 }, joiner, NOW)).toEqual({
      kind: 'close',
      version: 4,
      refundsDue: null,
    });
  });

  it('the host leaving with exactly one joiner keeps the group alive in host_needed', () => {
    const joiner = memberFixture({
      shareInr: 90,
      payment: paymentFixture({ status: 'confirmed' }),
    });
    const { host, group } = openGroup([joiner]);

    const decision = mutateOf(decideLeave(group, host, NOW));

    expect(decision.write.update.$set).toMatchObject({ status: 'host_needed', activeCount: 1 });
    expect(membersOf(decision)[1]?.payment.status).toBe('pending');
    expect(decision.refundsDue).toEqual({
      hostId: host.userId,
      payers: [{ userId: joiner.userId, amountInr: 90 }],
    });
  });

  it('a host who is alone in the group closes it by leaving', () => {
    const { host, group } = openGroup([]);

    expect(decideLeave({ ...group, version: 7 }, host, NOW)).toEqual({
      kind: 'close',
      version: 7,
      refundsDue: null,
    });
  });

  it.each(['sent', 'confirmed'] as const)(
    'a joiner whose UPI payment was %s leaves: the host owes them a refund',
    (status) => {
      const payer = memberFixture({ shareInr: 120, payment: paymentFixture({ status }) });
      const refundsDue = (group: Group) => ({
        hostId: group.hostId,
        payers: [{ userId: payer.userId, amountInr: 120 }],
      });

      const { group: three } = openGroup([payer, memberFixture()]);
      expect(mutateOf(decideLeave(three, payer, NOW))).toMatchObject({
        wasHost: false,
        refundsDue: refundsDue(three),
      });

      // The same leave closes a group of two, and the refund is still due.
      const { group: two } = openGroup([payer]);
      expect(decideLeave(two, payer, NOW)).toMatchObject({
        kind: 'close',
        refundsDue: refundsDue(two),
      });
    },
  );

  it.each(['pending', 'cash_proposed', 'cash_agreed'] as const)(
    'a joiner with a %s payment leaves: nothing to refund',
    (status) => {
      const joiner = memberFixture({ payment: paymentFixture({ status }) });
      const { group } = openGroup([joiner, memberFixture()]);

      expect(mutateOf(decideLeave(group, joiner, NOW)).refundsDue).toBeNull();
    },
  );

  it('marks joiner left and decrements activeCount when >= 2 remain', () => {
    const j1 = memberFixture();
    const { group } = openGroup([j1, memberFixture()]);

    const decision = mutateOf(decideLeave(group, j1, NOW));

    expect(decision.write.change).toEqual({
      kind: 'member_left',
      actorId: j1.userId,
      targetId: j1.userId,
    });
    expect(decision.refundsDue).toBeNull();
    const set = decision.write.update.$set as Record<string, unknown>;
    expect(set.activeCount).toBe(2);
    expect(set.status).toBeUndefined();
    const members = membersOf(decision);
    expect(members[1]?.state).toBe('left');
    expect(members[1]?.leftAt).toEqual(NOW);
    expect(members[0]?.state).toBe('active');
    expect(members[2]?.state).toBe('active');
  });

  it('a joiner leaving never resets the other payments', () => {
    const j1 = memberFixture();
    const paid = memberFixture({
      payment: paymentFixture({ status: 'confirmed', method: 'upi', confirmedAt: NOW }),
    });
    const { group } = openGroup([j1, paid]);

    const members = membersOf(decideLeave(group, j1, NOW));

    expect(members[2]?.payment.status).toBe('confirmed');
  });

  it('host leaves with >= 2 remaining: host_needed, host fields cleared', () => {
    const { host, group } = openGroup([memberFixture(), memberFixture()]);

    const decision = mutateOf(decideLeave(group, host, NOW));

    expect(decision.write.change).toEqual({
      kind: 'host_needed',
      actorId: host.userId,
      targetId: host.userId,
    });
    const set = decision.write.update.$set as Record<string, unknown>;
    expect(set).toMatchObject({
      status: 'host_needed',
      hostId: null,
      hostUpiId: null,
      hostNeededSince: NOW,
      hostNudgeSentAt: null,
      activeCount: 2,
    });
    expect(membersOf(decision)[0]).toMatchObject({ state: 'left', leftAt: NOW });
  });

  it.each([
    ['sent', 'upi'],
    ['cash_proposed', 'cash'],
    ['confirmed', 'upi'],
    ['cash_agreed', 'cash'],
  ] as const)('host leaves: a %s payment goes back to pending', (status, method) => {
    const payer = memberFixture({
      payment: paymentFixture({
        status,
        method,
        sentAt: EARLIER,
        confirmedAt: status === 'confirmed' || status === 'cash_agreed' ? EARLIER : null,
        lastRemindedAt: EARLIER,
      }),
    });
    const { host, group } = openGroup([payer, memberFixture()]);

    const members = membersOf(decideLeave(group, host, NOW));

    expect(members[1]?.payment).toEqual({
      status: 'pending',
      method: null,
      sentAt: null,
      confirmedAt: null,
      // The reminder throttle survives the reset.
      lastRemindedAt: EARLIER,
    });
    expect(members[2]?.payment.status).toBe('pending');
  });

  it.each(['sent', 'confirmed'] as const)(
    'host leaves after a joiner payment was %s: a refund is due',
    (status) => {
      const { host, group } = openGroup([
        memberFixture({ payment: paymentFixture({ status }) }),
        memberFixture(),
      ]);

      expect(mutateOf(decideLeave(group, host, NOW)).refundsDue?.payers).toHaveLength(1);
    },
  );

  it('host leaves when payments are only pending or cash: no refund is due', () => {
    const { host, group } = openGroup([
      memberFixture({ payment: paymentFixture({ status: 'cash_agreed', method: 'cash' }) }),
      memberFixture({ payment: paymentFixture({ status: 'cash_proposed', method: 'cash' }) }),
    ]);

    expect(mutateOf(decideLeave(group, host, NOW)).refundsDue).toBeNull();
  });

  it('ignores the payments of members who already left', () => {
    const gone = memberFixture({
      state: 'left',
      leftAt: EARLIER,
      payment: paymentFixture({ status: 'confirmed' }),
    });
    const { host, group } = openGroup([gone, memberFixture(), memberFixture()]);

    const decision = mutateOf(decideLeave(group, host, NOW));

    expect(decision.refundsDue).toBeNull();
    expect(membersOf(decision)[1]?.payment.status).toBe('confirmed');
  });
});

describe('requireFindMoreAllowed', () => {
  it('throws NOT_FOUND for a missing group', () => {
    expect(thrown(() => requireFindMoreAllowed(null, new Types.ObjectId())).code).toBe('NOT_FOUND');
  });

  it('throws NOT_FOUND for a caller who is not an active member', () => {
    const { group } = openGroup([memberFixture()]);

    expect(thrown(() => requireFindMoreAllowed(group, new Types.ObjectId())).code).toBe(
      'NOT_FOUND',
    );
  });

  it.each(['ordered', 'closed'] as const)('throws GROUP_NOT_OPEN when %s', (status) => {
    const { host, group } = openGroup([memberFixture()]);

    expect(thrown(() => requireFindMoreAllowed({ ...group, status }, host.userId)).code).toBe(
      'GROUP_NOT_OPEN',
    );
  });

  it('throws GROUP_FULL with four active members', () => {
    const { host, group } = openGroup([memberFixture(), memberFixture(), memberFixture()]);

    const error = thrown(() => requireFindMoreAllowed(group, host.userId));
    expect(error.code).toBe('GROUP_FULL');
    expect(error.getStatus()).toBe(HttpStatus.CONFLICT);
  });

  it('returns the caller member entry for a host_needed or open group with room', () => {
    const joiner = memberFixture();
    const { group } = openGroup([joiner]);

    expect(requireFindMoreAllowed(group, joiner.userId)).toBe(joiner);
    expect(
      requireFindMoreAllowed({ ...group, status: 'host_needed', hostId: null }, joiner.userId),
    ).toBe(joiner);
  });
});
