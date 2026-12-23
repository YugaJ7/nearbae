import { Types } from 'mongoose';

import type { GroupMemberDoc } from '../../groups/group.schema';
import type { Intent } from '../../intents/intent.schema';
import {
  activeMemberIds,
  foldSightings,
  type GroupForNearby,
  isRecruiting,
  summariseGroup,
} from './nearby-entries';

function member(name: string, cartValueInr: number, state: 'active' | 'left' = 'active') {
  const userId = new Types.ObjectId();
  const doc = { userId, role: 'joiner', state, cartValueInr } as unknown as GroupMemberDoc;
  return { doc, id: userId.toHexString(), name };
}

function group(overrides: Partial<GroupForNearby> = {}): GroupForNearby {
  return {
    _id: new Types.ObjectId(),
    status: 'host_needed',
    activeCount: 2,
    members: [],
    hostId: null,
    freeDeliveryThresholdInr: null,
    ...overrides,
  };
}

describe('nearby-entries', () => {
  describe('isRecruiting', () => {
    it('is true for open / host_needed groups with fewer than 4 members', () => {
      expect(isRecruiting(group())).toBe(true);
      expect(isRecruiting(group({ status: 'open', activeCount: 3 }))).toBe(true);
    });

    it('is false for a full group or one that stopped recruiting', () => {
      expect(isRecruiting(group({ activeCount: 4 }))).toBe(false);
      expect(isRecruiting(group({ status: 'ordered' }))).toBe(false);
      expect(isRecruiting(group({ status: 'closed' }))).toBe(false);
    });
  });

  describe('summariseGroup', () => {
    it('sums active carts and subtracts them from the highest threshold', () => {
      const riya = member('Riya Sharma', 60);
      const kunal = member('Kunal', 90);
      const left = member('Gone', 500, 'left');
      const g = group({
        members: [riya.doc, kunal.doc, left.doc],
        freeDeliveryThresholdInr: 199,
      });
      const summary = summariseGroup(
        g,
        new Map([
          [riya.id, riya.name],
          [kunal.id, kunal.name],
        ]),
      );
      expect(summary).toEqual({
        groupId: g._id.toHexString(),
        memberCount: 2,
        memberFirstNames: ['Riya', 'Kunal'],
        combinedCartInr: 150,
        remainingGapInr: 49,
        hasHost: false,
      });
      expect(activeMemberIds(g)).toEqual([riya.id, kunal.id]);
    });

    it('never goes below 0, caps names at 3 and reports a host', () => {
      const m = [member('A', 100), member('B', 100), member('C', 100)];
      const summary = summariseGroup(
        group({
          members: m.map((x) => x.doc),
          activeCount: 3,
          freeDeliveryThresholdInr: 199,
          hostId: new Types.ObjectId(),
        }),
        new Map(),
      );
      expect(summary.remainingGapInr).toBe(0);
      expect(summary.memberFirstNames).toEqual(['Someone', 'Someone', 'Someone']);
      expect(summary.hasHost).toBe(true);
    });

    it('treats a missing threshold as no remaining gap', () => {
      const a = member('A', 70);
      expect(summariseGroup(group({ members: [a.doc] }), new Map()).remainingGapInr).toBe(0);
    });
  });

  describe('foldSightings', () => {
    const intent = (hex: string) => ({ _id: new Types.ObjectId(hex) }) as Intent;

    it('returns null when no member is visible', () => {
      expect(foldSightings([])).toBeNull();
    });

    it('keeps the closest distance and the oldest intent as a stable anchor', () => {
      const older = intent('000000000000000000000001');
      const newer = intent('000000000000000000000002');
      const folded = foldSightings([
        { intent: newer, distanceM: 20 },
        { intent: older, distanceM: 80 },
      ]);
      expect(folded?.anchor).toBe(older);
      expect(folded?.distanceM).toBe(20);
    });
  });
});
