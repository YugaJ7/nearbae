import { Types } from 'mongoose';

import { alreadyInGroup, planMembership } from './membership-plan';

describe('planMembership', () => {
  const groupA = new Types.ObjectId();
  const groupB = new Types.ObjectId();

  it('creates a group with receiver as host when receiver is ordering and neither is in a group', () => {
    const plan = planMembership(
      { activeGroupId: null, intent: { mode: 'need_item', groupId: null } },
      { activeGroupId: null, intent: { mode: 'ordering', groupId: null } },
    );
    expect(plan).toEqual({ kind: 'create', hostSide: 'to' });
  });

  it('creates a group with receiver as host when both are ordering', () => {
    const plan = planMembership(
      { activeGroupId: null, intent: { mode: 'ordering', groupId: null } },
      { activeGroupId: null, intent: { mode: 'ordering', groupId: null } },
    );
    expect(plan).toEqual({ kind: 'create', hostSide: 'to' });
  });

  it('creates a group with sender as host when only sender is ordering', () => {
    const plan = planMembership(
      { activeGroupId: null, intent: { mode: 'ordering', groupId: null } },
      { activeGroupId: null, intent: { mode: 'need_item', groupId: null } },
    );
    expect(plan).toEqual({ kind: 'create', hostSide: 'from' });
  });

  it('creates a host_needed group when both are need_item', () => {
    const plan = planMembership(
      { activeGroupId: null, intent: { mode: 'need_item', groupId: null } },
      { activeGroupId: null, intent: { mode: 'need_item', groupId: null } },
    );
    expect(plan).toEqual({ kind: 'create', hostSide: null });
  });

  it('joins receiver group when receiver hosts its own group', () => {
    const plan = planMembership(
      { activeGroupId: null, intent: { mode: 'need_item', groupId: null } },
      { activeGroupId: groupA, intent: { mode: 'ordering', groupId: groupA } },
    );
    expect(plan).toEqual({ kind: 'join', groupId: groupA, joinerSide: 'from' });
  });

  it('joins sender group when sender hosts its own group', () => {
    const plan = planMembership(
      { activeGroupId: groupA, intent: { mode: 'ordering', groupId: groupA } },
      { activeGroupId: null, intent: { mode: 'need_item', groupId: null } },
    );
    expect(plan).toEqual({ kind: 'join', groupId: groupA, joinerSide: 'to' });
  });

  it('throws ALREADY_IN_GROUP when both are in groups', () => {
    expect(() =>
      planMembership(
        { activeGroupId: groupA, intent: { mode: 'ordering', groupId: groupA } },
        { activeGroupId: groupB, intent: { mode: 'ordering', groupId: groupB } },
      ),
    ).toThrow(alreadyInGroup().message);
  });

  it('throws ALREADY_IN_GROUP when receiver is in a group it does not host', () => {
    expect(() =>
      planMembership(
        { activeGroupId: null, intent: { mode: 'need_item', groupId: null } },
        { activeGroupId: groupA, intent: { mode: 'need_item', groupId: null } },
      ),
    ).toThrow(alreadyInGroup().message);
  });

  it('throws ALREADY_IN_GROUP when sender is in a group it does not host', () => {
    expect(() =>
      planMembership(
        { activeGroupId: groupA, intent: { mode: 'need_item', groupId: groupB } },
        { activeGroupId: null, intent: { mode: 'need_item', groupId: null } },
      ),
    ).toThrow(alreadyInGroup().message);
  });
});
