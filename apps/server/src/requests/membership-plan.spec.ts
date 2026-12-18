import { Types } from 'mongoose';

import type { GroupMemberDoc } from '../groups/group.schema';
import {
  alreadyInGroup,
  groupFull,
  type PlanParty,
  planMembership,
  planSend,
  type RoutableGroup,
} from './membership-plan';

const free: PlanParty = { activeGroupId: null, hostsActiveGroup: false };

function inGroup(hosts: boolean, groupId = new Types.ObjectId()): PlanParty {
  return { activeGroupId: groupId, hostsActiveGroup: hosts };
}

function group(overrides: Partial<RoutableGroup> = {}): RoutableGroup {
  return {
    _id: new Types.ObjectId(),
    status: 'host_needed',
    activeCount: 2,
    members: [] as GroupMemberDoc[],
    hostId: null,
    freeDeliveryThresholdInr: 199,
    ...overrides,
  };
}

describe('planMembership (ADR 0033 #3)', () => {
  it('creates a hostless group when nobody is in a group', () => {
    expect(planMembership(free, free)).toEqual({ kind: 'create' });
  });

  it('joins the receiver host’s group', () => {
    const host = inGroup(true);
    expect(planMembership(free, host)).toEqual({
      kind: 'join',
      groupId: host.activeGroupId,
      joinerSide: 'from',
    });
  });

  it('joins the sender host’s group (host recruited the receiver)', () => {
    const host = inGroup(true);
    expect(planMembership(host, free)).toEqual({
      kind: 'join',
      groupId: host.activeGroupId,
      joinerSide: 'to',
    });
  });

  it('rejects both sides in groups, or a side in a group it does not host', () => {
    expect(() => planMembership(inGroup(true), inGroup(true))).toThrow(alreadyInGroup());
    expect(() => planMembership(free, inGroup(false))).toThrow(alreadyInGroup());
    expect(() => planMembership(inGroup(false), free)).toThrow(alreadyInGroup());
  });
});

describe('planSend (ADR 0033 #5, #6)', () => {
  it('routes a person target to a normal pending request', () => {
    expect(planSend(free, null)).toEqual({ kind: 'person', groupId: null });
  });

  it('lets a host recruit a person into their group', () => {
    const host = inGroup(true);
    expect(planSend(host, null)).toEqual({ kind: 'person', groupId: host.activeGroupId });
  });

  it('rejects a non-host group member sending to a person', () => {
    expect(() => planSend(inGroup(false), null)).toThrow(alreadyInGroup());
  });

  it('joins a hostless group immediately', () => {
    const g = group();
    expect(planSend(free, g)).toEqual({ kind: 'join', groupId: g._id });
  });

  it('routes a hosted group to its host', () => {
    const hostId = new Types.ObjectId();
    const g = group({ hostId, status: 'open' });
    expect(planSend(free, g)).toEqual({ kind: 'host', groupId: g._id, hostId });
  });

  it('GROUP_FULL for a full or non-recruiting group', () => {
    expect(() => planSend(free, group({ activeCount: 4 }))).toThrow(groupFull());
    expect(() => planSend(free, group({ status: 'ordered' }))).toThrow(groupFull());
  });

  it('ALREADY_IN_GROUP wins over GROUP_FULL when I am in another group', () => {
    expect(() => planSend(inGroup(true), group({ activeCount: 4 }))).toThrow(alreadyInGroup());
    try {
      planSend(inGroup(false), group());
    } catch (error: unknown) {
      expect(error).toMatchObject({ code: 'ALREADY_IN_GROUP' });
    }
  });
});
