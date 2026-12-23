import { Types } from 'mongoose';

import type { PushMessage } from '../../notifications/push.types';
import type { PushSender } from '../../notifications/push-sender';
import { GroupCloser } from '../close/group-closer';
import type { Group } from '../group.schema';
import { groupFixture, memberFixture } from '../testing/group.fixtures';
import {
  DELIVERY_REMINDER_INTERVAL_MS,
  GROUP_SWEEP_INTERVAL_MS,
  GroupTimers,
  HOST_CLOSE_DELAY_MS,
  HOST_NUDGE_DELAY_MS,
  remindersDueBy,
} from './group-timers';

const BASE = new Date('2026-12-18T20:00:00.000Z');
const MINUTE_MS = 60_000;

/** No active member still waiting for delivery (the store's reading of `$not: {$elemMatch}`). */
function everyoneReceived(g: Group): boolean {
  return !g.members.some((m) => m.state === 'active' && m.receivedAt === null);
}

function createInMemoryGroupStore(initial: Group[]) {
  const store = new Map<string, Group>(initial.map((g) => [g._id.toHexString(), g]));

  const matchesFilter = (g: Group, filter: Record<string, unknown>): boolean => {
    for (const [k, v] of Object.entries(filter)) {
      if (k === '_id') {
        if (!g._id.equals(v as Types.ObjectId)) return false;
      } else if (k === 'status') {
        if (g.status !== v) return false;
      } else if (k === 'hostNudgeSentAt') {
        if (g.hostNudgeSentAt !== v) return false;
      } else if (k === 'hostNeededSince') {
        if (v instanceof Date) {
          if (g.hostNeededSince?.getTime() !== v.getTime()) return false;
        } else if (typeof v === 'object' && v !== null) {
          const cond = v as { $ne?: null; $lte?: Date; $gt?: Date };
          if (cond.$ne === null && g.hostNeededSince === null) return false;
          if (cond.$lte && (g.hostNeededSince === null || g.hostNeededSince > cond.$lte))
            return false;
          if (cond.$gt && (g.hostNeededSince === null || g.hostNeededSince <= cond.$gt))
            return false;
        }
      } else if (k === 'remindersSent') {
        if (typeof v === 'number') {
          if (g.remindersSent !== v) return false;
        } else if (typeof v === 'object' && v !== null) {
          const cond = v as { $lt?: number };
          if (cond.$lt !== undefined && !(g.remindersSent < cond.$lt)) return false;
        }
      } else if (k === 'members') {
        // Only the completed-close guard queries members.
        if (!everyoneReceived(g)) return false;
      } else if (k === 'orderPlacedAt') {
        if (typeof v === 'object' && v !== null) {
          const cond = v as { $ne?: null; $lte?: Date };
          if (cond.$ne === null && g.orderPlacedAt === null) return false;
          if (cond.$lte && (g.orderPlacedAt === null || g.orderPlacedAt > cond.$lte)) return false;
        }
      }
    }
    return true;
  };

  const model = {
    find: jest.fn((filter: Record<string, unknown>) => ({
      lean: () => ({
        exec: () => Promise.resolve([...store.values()].filter((g) => matchesFilter(g, filter))),
      }),
    })),
    findOneAndUpdate: jest.fn(
      (
        filter: Record<string, unknown>,
        update: { $set?: Partial<Group>; $inc?: { remindersSent?: number } },
      ) => ({
        lean: () => ({
          exec: () => {
            const found = [...store.values()].find((g) => matchesFilter(g, filter));
            if (found === undefined) return Promise.resolve(null);
            const next: Group = {
              ...found,
              ...(update.$set ?? {}),
              remindersSent:
                (update.$set?.remindersSent ?? found.remindersSent) +
                (update.$inc?.remindersSent ?? 0),
            };
            store.set(found._id.toHexString(), next);
            return Promise.resolve(next);
          },
        }),
      }),
    ),
  };

  return { store, model };
}

describe('GroupTimers', () => {
  beforeEach(() => {
    jest.useFakeTimers();
  });

  afterEach(() => {
    jest.useRealTimers();
  });

  it('sends host nudge once at +5 min and closes group at +10 min (idempotent)', async () => {
    const m1 = memberFixture();
    const m2 = memberFixture();
    const group = groupFixture({
      status: 'host_needed',
      hostNeededSince: BASE,
      hostNudgeSentAt: null,
      members: [m1, m2],
    });
    const { store, model } = createInMemoryGroupStore([group]);
    const sentPushes: PushMessage[] = [];
    const push: PushSender = {
      send: jest.fn((msg: PushMessage) => {
        sentPushes.push(msg);
        return Promise.resolve({ status: 'sent', sent: 1, failed: 0 });
      }),
    };
    const closeMock = jest.fn((id: Types.ObjectId) => {
      const g = store.get(id.toHexString());
      if (g === undefined) return Promise.resolve(null);
      store.delete(id.toHexString());
      return Promise.resolve({
        group: { ...g, status: 'closed' },
        reason: 'host_left',
        ratingPromptIds: new Map(),
        endedIntents: [],
      });
    });
    const closer = { close: closeMock } as unknown as GroupCloser;

    let clock = BASE;
    const timers = new GroupTimers(model as never, closer, push, () => clock, true);

    // Before +5 min: nothing happens
    clock = new Date(BASE.getTime() + HOST_NUDGE_DELAY_MS - 1_000);
    await timers.sweep();
    expect(sentPushes).toHaveLength(0);
    expect(closeMock).not.toHaveBeenCalled();

    // At +5 min: nudge sent to both active members once
    clock = new Date(BASE.getTime() + HOST_NUDGE_DELAY_MS);
    await timers.sweep();
    expect(sentPushes).toHaveLength(2);
    expect(sentPushes[0]).toMatchObject({
      category: 'order_updates',
      route: `/groups/${group._id.toHexString()}`,
      body: 'Pick a host to keep your order going',
    });
    expect(store.get(group._id.toHexString())?.version).toBe(1);

    // Re-sweep at +6 min: idempotent, no duplicate push
    clock = new Date(BASE.getTime() + HOST_NUDGE_DELAY_MS + 60_000);
    await timers.sweep();
    expect(sentPushes).toHaveLength(2);

    // At +10 min: GroupCloser.close called with host_left + hostNeededSince guard
    clock = new Date(BASE.getTime() + HOST_CLOSE_DELAY_MS);
    await timers.sweep();
    expect(closeMock).toHaveBeenCalledWith(
      group._id,
      'host_left',
      { status: 'host_needed', hostNeededSince: BASE },
      clock,
    );
    expect(store.has(group._id.toHexString())).toBe(false);

    // Subsequent sweep after close: nothing happens
    await timers.sweep();
    expect(closeMock).toHaveBeenCalledTimes(1);
    timers.onModuleDestroy();
  });

  it('sends up to 3 delivery reminders at +30/+60/+90 min only to unreceived members and stops after close', async () => {
    const receivedMember = memberFixture({ receivedAt: BASE });
    const pendingMember = memberFixture({ receivedAt: null });
    const group = groupFixture({
      status: 'ordered',
      orderPlacedAt: BASE,
      remindersSent: 0,
      members: [receivedMember, pendingMember],
    });
    const { store, model } = createInMemoryGroupStore([group]);
    const sentPushes: PushMessage[] = [];
    const push: PushSender = {
      send: jest.fn((msg: PushMessage) => {
        sentPushes.push(msg);
        return Promise.resolve({ status: 'sent', sent: 1, failed: 0 });
      }),
    };
    const closer = { close: jest.fn() } as unknown as GroupCloser;

    let clock = BASE;
    const timers = new GroupTimers(model as never, closer, push, () => clock, true);

    // +30 min -> reminder 1
    clock = new Date(BASE.getTime() + DELIVERY_REMINDER_INTERVAL_MS);
    await timers.sweep();
    expect(sentPushes).toHaveLength(1);
    expect(sentPushes[0]?.userId).toEqual(pendingMember.userId);
    expect(sentPushes[0]?.body).toBe('Has your order arrived? Tap to mark received');
    expect(store.get(group._id.toHexString())?.remindersSent).toBe(1);
    expect(store.get(group._id.toHexString())?.version).toBe(1);

    // Idempotent at +31 min
    clock = new Date(BASE.getTime() + DELIVERY_REMINDER_INTERVAL_MS + 60_000);
    await timers.sweep();
    expect(sentPushes).toHaveLength(1);

    // +60 min -> reminder 2
    clock = new Date(BASE.getTime() + 2 * DELIVERY_REMINDER_INTERVAL_MS);
    await timers.sweep();
    expect(sentPushes).toHaveLength(2);
    expect(store.get(group._id.toHexString())?.remindersSent).toBe(2);

    // +90 min -> reminder 3
    clock = new Date(BASE.getTime() + 3 * DELIVERY_REMINDER_INTERVAL_MS);
    await timers.sweep();
    expect(sentPushes).toHaveLength(3);
    expect(store.get(group._id.toHexString())?.remindersSent).toBe(3);

    // +120 min -> capped at 3
    clock = new Date(BASE.getTime() + 4 * DELIVERY_REMINDER_INTERVAL_MS);
    await timers.sweep();
    expect(sentPushes).toHaveLength(3);

    // Group closes (deleted): no more reminders
    store.delete(group._id.toHexString());
    await timers.sweep();
    expect(sentPushes).toHaveLength(3);
    timers.onModuleDestroy();
  });

  it('arms fake timers via onModuleInit and cleans up on onModuleDestroy', async () => {
    const group = groupFixture({
      status: 'host_needed',
      hostNeededSince: BASE,
      hostNudgeSentAt: null,
    });
    const { model } = createInMemoryGroupStore([group]);
    const push: PushSender = {
      send: jest.fn(() => Promise.resolve({ status: 'sent', sent: 1, failed: 0 })),
    };
    const closer = { close: jest.fn(() => Promise.resolve(null)) } as unknown as GroupCloser;

    jest.setSystemTime(BASE);
    const timers = new GroupTimers(model as never, closer, push, () => new Date(), true);
    timers.onModuleInit();
    timers.armHostDropout(group._id.toHexString(), BASE);
    timers.armDeliveryReminders(group._id.toHexString(), BASE);

    await jest.advanceTimersByTimeAsync(GROUP_SWEEP_INTERVAL_MS);
    expect(model.find).toHaveBeenCalled();

    timers.onModuleDestroy();
  });

  it('swallows errors in sweep so it never throws', async () => {
    const model = {
      find: jest.fn(() => ({
        lean: () => ({ exec: () => Promise.reject(new Error('db down')) }),
      })),
    };
    const push: PushSender = { send: jest.fn() };
    const closer = { close: jest.fn() } as unknown as GroupCloser;
    const timers = new GroupTimers(model as never, closer, push, () => BASE);

    await expect(timers.sweep(BASE)).resolves.toBeUndefined();
  });

  describe('delivery reminder catch-up after the server slept', () => {
    function orderedGroup(remindersSent = 0): Group {
      return groupFixture({
        status: 'ordered',
        orderPlacedAt: BASE,
        remindersSent,
        members: [memberFixture({ receivedAt: BASE }), memberFixture({ receivedAt: null })],
      });
    }

    function setup(group: Group) {
      const { store, model } = createInMemoryGroupStore([group]);
      const sentPushes: PushMessage[] = [];
      const push: PushSender = {
        send: jest.fn((msg: PushMessage) => {
          sentPushes.push(msg);
          return Promise.resolve({ status: 'sent', sent: 1, failed: 0 });
        }),
      };
      const closer = { close: jest.fn() } as unknown as GroupCloser;
      const timers = new GroupTimers(model as never, closer, push, () => BASE, true);
      const remindersSent = (): number | undefined =>
        store.get(group._id.toHexString())?.remindersSent;
      return { timers, sentPushes, remindersSent };
    }

    it('sends one push when all three reminders are overdue and marks them all sent', async () => {
      const { timers, sentPushes, remindersSent } = setup(orderedGroup());

      await timers.sweep(new Date(BASE.getTime() + 100 * MINUTE_MS));

      expect(sentPushes).toHaveLength(1);
      expect(remindersSent()).toBe(3);

      await timers.sweep(new Date(BASE.getTime() + 130 * MINUTE_MS));
      expect(sentPushes).toHaveLength(1);
      timers.onModuleDestroy();
    });

    it('catches up to the reminders due by now, then continues on schedule', async () => {
      const { timers, sentPushes, remindersSent } = setup(orderedGroup());

      await timers.sweep(new Date(BASE.getTime() + 65 * MINUTE_MS));
      expect(sentPushes).toHaveLength(1);
      expect(remindersSent()).toBe(2);

      await timers.sweep(new Date(BASE.getTime() + 80 * MINUTE_MS));
      expect(sentPushes).toHaveLength(1);

      await timers.sweep(new Date(BASE.getTime() + 90 * MINUTE_MS));
      expect(sentPushes).toHaveLength(2);
      expect(remindersSent()).toBe(3);
      timers.onModuleDestroy();
    });

    it('remindersDueBy counts whole 30 min intervals, capped at 3', () => {
      const at = (minutes: number) => new Date(BASE.getTime() + minutes * MINUTE_MS);
      expect(remindersDueBy(BASE, at(-5))).toBe(0);
      expect(remindersDueBy(BASE, at(29))).toBe(0);
      expect(remindersDueBy(BASE, at(30))).toBe(1);
      expect(remindersDueBy(BASE, at(61))).toBe(2);
      expect(remindersDueBy(BASE, at(90))).toBe(3);
      expect(remindersDueBy(BASE, at(500))).toBe(3);
    });
  });

  describe('completed-close recovery', () => {
    const GUARD = {
      status: 'ordered',
      members: { $not: { $elemMatch: { state: 'active', receivedAt: null } } },
    };

    function setup(groups: Group[], closeResult: 'closed' | 'lost_race' = 'closed') {
      const { model } = createInMemoryGroupStore(groups);
      const push: PushSender = {
        send: jest.fn(() => Promise.resolve({ status: 'sent', sent: 1, failed: 0 })),
      };
      const close = jest.fn((id: Types.ObjectId) =>
        Promise.resolve(
          closeResult === 'closed'
            ? { group: { _id: id, status: 'closed' }, reason: 'completed' }
            : null,
        ),
      );
      const closer = { close } as unknown as GroupCloser;
      const timers = new GroupTimers(model as never, closer, push, () => BASE, true);
      const disarm = jest.spyOn(timers, 'disarm');
      return { timers, close, disarm };
    }

    it('closes an ordered group whose active members all marked received', async () => {
      const done = groupFixture({
        status: 'ordered',
        orderPlacedAt: BASE,
        members: [
          memberFixture({ receivedAt: BASE }),
          memberFixture({ receivedAt: BASE }),
          memberFixture({ state: 'left', receivedAt: null }),
        ],
      });
      const waiting = groupFixture({
        status: 'ordered',
        orderPlacedAt: BASE,
        members: [memberFixture({ receivedAt: BASE }), memberFixture({ receivedAt: null })],
      });
      const { timers, close, disarm } = setup([done, waiting]);
      const now = new Date(BASE.getTime() + 5 * MINUTE_MS);

      await timers.sweep(now);

      expect(close).toHaveBeenCalledTimes(1);
      expect(close).toHaveBeenCalledWith(done._id, 'completed', GUARD, now);
      expect(disarm).toHaveBeenCalledWith(done._id.toHexString());
      timers.onModuleDestroy();
    });

    it('still closes the other groups when closing one of them fails', async () => {
      const received = () =>
        groupFixture({
          status: 'ordered',
          orderPlacedAt: BASE,
          members: [memberFixture({ receivedAt: BASE }), memberFixture({ receivedAt: BASE })],
        });
      const broken = received();
      const healthy = received();
      const { timers, close, disarm } = setup([broken, healthy]);
      close.mockRejectedValueOnce(new Error('transaction aborted'));

      await timers.sweep(BASE);

      expect(close).toHaveBeenCalledTimes(2);
      expect(disarm).toHaveBeenCalledTimes(1);
      expect(disarm).toHaveBeenCalledWith(healthy._id.toHexString());
      timers.onModuleDestroy();
    });

    it('is idempotent when the close already happened (guard no longer matches)', async () => {
      const done = groupFixture({
        status: 'ordered',
        orderPlacedAt: BASE,
        members: [memberFixture({ receivedAt: BASE }), memberFixture({ receivedAt: BASE })],
      });
      const { timers, close, disarm } = setup([done], 'lost_race');

      await expect(timers.sweep(BASE)).resolves.toBeUndefined();

      expect(close).toHaveBeenCalledTimes(1);
      expect(disarm).not.toHaveBeenCalled();
      timers.onModuleDestroy();
    });
  });

  it('runs the other sweep steps when one step fails', async () => {
    const group = groupFixture({
      status: 'ordered',
      orderPlacedAt: BASE,
      remindersSent: 0,
      members: [memberFixture({ receivedAt: null }), memberFixture({ receivedAt: null })],
    });
    const { model } = createInMemoryGroupStore([group]);
    // The first query (host close) fails; the delivery reminder step must still run.
    model.find.mockImplementationOnce(() => ({
      lean: () => ({ exec: () => Promise.reject(new Error('db down')) }),
    }));
    const send = jest.fn(() => Promise.resolve({ status: 'sent' as const, sent: 1, failed: 0 }));
    const push: PushSender = { send };
    const closer = { close: jest.fn() } as unknown as GroupCloser;
    const timers = new GroupTimers(model as never, closer, push, () => BASE, true);

    await timers.sweep(new Date(BASE.getTime() + DELIVERY_REMINDER_INTERVAL_MS));

    expect(send).toHaveBeenCalledTimes(2);
    timers.onModuleDestroy();
  });
});
