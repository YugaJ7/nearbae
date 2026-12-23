import { type Model, Types } from 'mongoose';

import type { Intent } from '../../intents/intent.schema';
import type { PushMessage } from '../../notifications/push.types';
import type { PushSender } from '../../notifications/push-sender';
import type { NearbyFanout } from '../../realtime/nearby-fanout';
import type { RealtimeEmitter } from '../../realtime/realtime-emitter';
import type { User } from '../../users/user.schema';
import { groupFixture, memberFixture, paymentFixture } from '../testing/group.fixtures';
import { GroupEventsAdapter } from './group-events.adapter';

function createSetup(authors: Array<{ _id: Types.ObjectId; name: string }> = []) {
  const emitToGroup = jest
    .fn<string, [string, string, object, string?]>()
    .mockReturnValue('evt-group-1');
  const emitToUser = jest
    .fn<string, [string, string, object, string?]>()
    .mockReturnValue('evt-user-1');
  const joinGroupRoom = jest.fn();
  const leaveGroupRoom = jest.fn();
  const pushSend = jest.fn<Promise<unknown>, [PushMessage]>().mockResolvedValue({
    status: 'sent',
    sent: 1,
    failed: 0,
  });
  const onIntentMatched = jest.fn().mockResolvedValue(undefined);
  const onIntentStopped = jest.fn().mockResolvedValue(undefined);

  const exec = jest.fn().mockResolvedValue(
    authors.map((a) => ({
      _id: a._id,
      name: a.name,
      avatar: { type: 'initial', value: 'teal' },
      stats: { ratingUp: 2, ratingDown: 0, ordersPooled: 1, feesSavedInr: 20 },
    })),
  );
  const lean = jest.fn().mockReturnValue({ exec });
  const find = jest.fn().mockReturnValue({ lean });

  const emitter = {
    emitToGroup,
    emitToUser,
    joinGroupRoom,
    leaveGroupRoom,
  } as unknown as RealtimeEmitter;
  const fanout = { onIntentMatched, onIntentStopped } as unknown as NearbyFanout;
  const push = { send: pushSend } as unknown as PushSender;
  const users = { find } as unknown as Model<User>;

  const adapter = new GroupEventsAdapter(emitter, fanout, push, users);

  return {
    adapter,
    emitToGroup,
    emitToUser,
    joinGroupRoom,
    leaveGroupRoom,
    pushSend,
    onIntentMatched,
    onIntentStopped,
    exec,
  };
}

describe('GroupEventsAdapter', () => {
  it('emits group.updated with mapped wire kind and full GroupDto snapshot', async () => {
    const hostId = new Types.ObjectId();
    const joinerId = new Types.ObjectId();
    const group = groupFixture({
      status: 'open',
      hostId,
      version: 3,
      members: [
        memberFixture({ userId: hostId, role: 'host' }),
        memberFixture({ userId: joinerId, role: 'joiner' }),
      ],
    });
    const { adapter, emitToGroup, pushSend } = createSetup([
      { _id: hostId, name: 'Neha Verma' },
      { _id: joinerId, name: 'Kunal Roy' },
    ]);

    await adapter.groupChanged(group, { kind: 'meeting_point', actorId: hostId });

    expect(emitToGroup).toHaveBeenCalledTimes(1);
    const [groupIdArg, eventArg, payloadArg, eventIdArg] = emitToGroup.mock.calls[0] as [
      string,
      string,
      {
        groupId: string;
        version: number;
        change: { kind: string; actorId: string | null; subjectUserId: string | null };
        group: { id: string; members: Array<{ user: { name: string } }> };
      },
      string,
    ];
    expect(groupIdArg).toBe(group._id.toHexString());
    expect(eventArg).toBe('group.updated');
    expect(eventIdArg).toEqual(expect.any(String));
    expect(payloadArg.version).toBe(3);
    expect(payloadArg.change).toEqual({
      kind: 'meeting_point_set',
      actorId: hostId.toHexString(),
      subjectUserId: null,
    });
    expect(payloadArg.group.id).toBe(group._id.toHexString());
    expect(payloadArg.group.members).toHaveLength(2);
    expect(pushSend).not.toHaveBeenCalled();
  });

  it('on created joins every active member to the room before emit, without pushes', async () => {
    const u1 = new Types.ObjectId();
    const u2 = new Types.ObjectId();
    const group = groupFixture({
      status: 'host_needed',
      members: [memberFixture({ userId: u1 }), memberFixture({ userId: u2 })],
    });
    const { adapter, joinGroupRoom, emitToGroup, pushSend } = createSetup([
      { _id: u1, name: 'Asha' },
      { _id: u2, name: 'Rohan' },
    ]);

    await adapter.groupChanged(group, { kind: 'created', actorId: u2 });

    const gid = group._id.toHexString();
    expect(joinGroupRoom.mock.calls).toEqual([
      [u1.toHexString(), gid],
      [u2.toHexString(), gid],
    ]);
    expect(emitToGroup).toHaveBeenCalledTimes(1);
    expect(emitToGroup.mock.calls[0]?.[2]).toMatchObject({
      change: { kind: 'created', actorId: u2.toHexString(), subjectUserId: null },
    });
    const joinOrder = joinGroupRoom.mock.invocationCallOrder[1] ?? Infinity;
    const emitOrder = emitToGroup.mock.invocationCallOrder[0] ?? -Infinity;
    expect(joinOrder).toBeLessThan(emitOrder);
    expect(pushSend).not.toHaveBeenCalled();
  });

  it('syncs rooms on member_joined before emit and on member_left after emit', async () => {
    const u1 = new Types.ObjectId();
    const u2 = new Types.ObjectId();
    const u3 = new Types.ObjectId();
    const joinedGroup = groupFixture({
      members: [
        memberFixture({ userId: u1, state: 'active' }),
        memberFixture({ userId: u2, state: 'active' }),
        memberFixture({ userId: u3, state: 'left' }),
      ],
    });
    const setup1 = createSetup([
      { _id: u1, name: 'Asha' },
      { _id: u2, name: 'Rohan' },
    ]);

    await setup1.adapter.groupChanged(joinedGroup, {
      kind: 'member_joined',
      actorId: u2,
      targetId: u2,
    });

    expect(setup1.joinGroupRoom).toHaveBeenCalledTimes(2);
    expect(setup1.joinGroupRoom).toHaveBeenCalledWith(
      u1.toHexString(),
      joinedGroup._id.toHexString(),
    );
    expect(setup1.joinGroupRoom).toHaveBeenCalledWith(
      u2.toHexString(),
      joinedGroup._id.toHexString(),
    );

    const leftGroup = groupFixture({
      members: [
        memberFixture({ userId: u1, state: 'active' }),
        memberFixture({ userId: u2, state: 'left' }),
      ],
    });
    const setup2 = createSetup([
      { _id: u1, name: 'Asha' },
      { _id: u2, name: 'Rohan' },
    ]);

    await setup2.adapter.groupChanged(leftGroup, {
      kind: 'member_left',
      actorId: u2,
      targetId: u2,
    });

    expect(setup2.leaveGroupRoom).toHaveBeenCalledWith(
      u2.toHexString(),
      leftGroup._id.toHexString(),
    );
    const emitOrder = setup2.emitToGroup.mock.invocationCallOrder[0];
    const leaveOrder = setup2.leaveGroupRoom.mock.invocationCallOrder[0];
    expect(emitOrder).toBeDefined();
    expect(leaveOrder).toBeDefined();
    if (emitOrder !== undefined && leaveOrder !== undefined) {
      expect(emitOrder).toBeLessThan(leaveOrder);
    }
    expect(setup2.pushSend).toHaveBeenCalledTimes(1);
    expect(setup2.pushSend.mock.calls[0]?.[0]).toMatchObject({
      userId: u1,
      type: 'member_left',
      body: 'Rohan left the order',
    });
  });

  it('pushes payment sent to host, confirmed/cash_agreed to joiner, and rejected to joiner only when host acts', async () => {
    const hostId = new Types.ObjectId();
    const joinerId = new Types.ObjectId();
    const groupId = new Types.ObjectId();

    // 1) payment sent -> host
    const sentGroup = groupFixture({
      _id: groupId,
      status: 'open',
      hostId,
      members: [
        memberFixture({ userId: hostId, role: 'host' }),
        memberFixture({
          userId: joinerId,
          role: 'joiner',
          shareInr: 150,
          payment: paymentFixture({ method: 'upi', status: 'sent' }),
        }),
      ],
    });
    const s1 = createSetup([
      { _id: hostId, name: 'Neha Verma' },
      { _id: joinerId, name: 'Kunal Roy' },
    ]);
    await s1.adapter.groupChanged(sentGroup, {
      kind: 'payment',
      actorId: joinerId,
      targetId: joinerId,
    });
    const sentEventId = s1.emitToGroup.mock.calls[0]?.[3] as string;
    expect(s1.pushSend).toHaveBeenCalledWith(
      expect.objectContaining({
        userId: hostId,
        category: 'order_updates',
        type: 'payment_sent',
        route: `/groups/${groupId.toHexString()}`,
        tag: `group:${groupId.toHexString()}:payment_updated`,
        eventId: sentEventId,
        body: 'Kunal paid ₹150',
      }),
    );

    // 2) cash_agreed -> joiner
    const agreedGroup = groupFixture({
      _id: groupId,
      status: 'open',
      hostId,
      members: [
        memberFixture({ userId: hostId, role: 'host' }),
        memberFixture({
          userId: joinerId,
          role: 'joiner',
          shareInr: 80,
          payment: paymentFixture({ method: 'cash', status: 'cash_agreed' }),
        }),
      ],
    });
    const s2 = createSetup([
      { _id: hostId, name: 'Neha Verma' },
      { _id: joinerId, name: 'Kunal Roy' },
    ]);
    await s2.adapter.groupChanged(agreedGroup, {
      kind: 'payment',
      actorId: hostId,
      targetId: joinerId,
    });
    expect(s2.pushSend).toHaveBeenCalledWith(
      expect.objectContaining({
        userId: joinerId,
        type: 'payment_confirmed',
        body: 'Neha confirmed your payment of ₹80',
      }),
    );

    // 3) pending by host (rejected) -> joiner; pending by joiner (self-reset) -> no push
    const pendingGroup = groupFixture({
      _id: groupId,
      status: 'open',
      hostId,
      members: [
        memberFixture({ userId: hostId, role: 'host' }),
        memberFixture({
          userId: joinerId,
          role: 'joiner',
          shareInr: 80,
          payment: paymentFixture({ method: null, status: 'pending' }),
        }),
      ],
    });
    const s3 = createSetup([
      { _id: hostId, name: 'Neha Verma' },
      { _id: joinerId, name: 'Kunal Roy' },
    ]);
    await s3.adapter.groupChanged(pendingGroup, {
      kind: 'payment',
      actorId: hostId,
      targetId: joinerId,
    });
    expect(s3.pushSend).toHaveBeenCalledWith(
      expect.objectContaining({
        userId: joinerId,
        type: 'payment_rejected',
      }),
    );

    const s4 = createSetup([
      { _id: hostId, name: 'Neha Verma' },
      { _id: joinerId, name: 'Kunal Roy' },
    ]);
    await s4.adapter.groupChanged(pendingGroup, {
      kind: 'payment',
      actorId: joinerId,
      targetId: joinerId,
    });
    expect(s4.pushSend).not.toHaveBeenCalled();
  });

  it('pushes order_placed, item_unavailable, and host_needed to affected members excluding actor', async () => {
    const hostId = new Types.ObjectId();
    const j1 = new Types.ObjectId();
    const j2 = new Types.ObjectId();
    const group = groupFixture({
      status: 'ordered',
      hostId,
      members: [
        memberFixture({ userId: hostId, role: 'host' }),
        memberFixture({
          userId: j1,
          role: 'joiner',
          items: [{ name: 'Amul milk', quantity: 1, amountInr: 30 }],
        }),
        memberFixture({ userId: j2, role: 'joiner', items: [] }),
      ],
    });

    const sOrder = createSetup([
      { _id: hostId, name: 'Neha Verma' },
      { _id: j1, name: 'Kunal' },
      { _id: j2, name: 'Rohan' },
    ]);
    await sOrder.adapter.groupChanged(group, { kind: 'order_placed', actorId: hostId });
    expect(sOrder.pushSend).toHaveBeenCalledTimes(2);
    expect(sOrder.pushSend.mock.calls.map((c) => c[0].userId)).toEqual([j1, j2]);
    expect(sOrder.pushSend.mock.calls[0]?.[0].body).toBe('Neha placed the order');

    const sUnavail = createSetup([{ _id: hostId, name: 'Neha' }]);
    await sUnavail.adapter.groupChanged(group, {
      kind: 'item_unavailable',
      actorId: hostId,
      targetId: j1,
    });
    expect(sUnavail.pushSend).toHaveBeenCalledTimes(1);
    expect(sUnavail.pushSend.mock.calls[0]?.[0]).toMatchObject({
      userId: j1,
      type: 'item_unavailable',
      body: 'Amul milk is out of stock. Choose what to do',
    });

    const sHostNeeded = createSetup([]);
    await sHostNeeded.adapter.groupChanged(group, { kind: 'host_needed', actorId: hostId });
    expect(sHostNeeded.pushSend).toHaveBeenCalledTimes(2);
    expect(sHostNeeded.pushSend.mock.calls[0]?.[0].type).toBe('host_needed');
  });

  it('groupClosed emits to user rooms, pushes rate_order or group_closed, and fans out endedIntents', async () => {
    const u1 = new Types.ObjectId();
    const u2 = new Types.ObjectId();
    const prompt1 = new Types.ObjectId().toHexString();
    const prompt2 = new Types.ObjectId().toHexString();
    const intent = { _id: new Types.ObjectId() } as unknown as Intent;

    const completedGroup = groupFixture({
      status: 'closed',
      closeReason: 'completed',
      members: [
        memberFixture({ userId: u1, role: 'host' }),
        memberFixture({ userId: u2, role: 'joiner' }),
      ],
    });
    const s1 = createSetup([
      { _id: u1, name: 'Neha' },
      { _id: u2, name: 'Kunal' },
    ]);

    await s1.adapter.groupClosed({
      group: completedGroup,
      reason: 'completed',
      ratingPromptIds: new Map([
        [u1.toHexString(), prompt1],
        [u2.toHexString(), prompt2],
      ]),
      endedIntents: [intent],
    });

    expect(s1.emitToUser).toHaveBeenCalledTimes(2);
    expect(s1.emitToUser).toHaveBeenCalledWith(
      u1.toHexString(),
      'group.updated',
      expect.objectContaining({
        groupId: completedGroup._id.toHexString(),
        deleted: true,
        ratingPromptId: prompt1,
        change: { kind: 'closed', actorId: null, subjectUserId: null },
      }),
      expect.any(String),
    );
    expect(s1.pushSend).toHaveBeenCalledTimes(2);
    expect(s1.pushSend.mock.calls[0]?.[0]).toMatchObject({
      userId: u1,
      type: 'rate_order',
      route: `/ratings/${prompt1}`,
    });
    expect(s1.onIntentMatched).toHaveBeenCalledWith(intent);
    expect(s1.onIntentStopped).not.toHaveBeenCalled();

    const s2 = createSetup([]);
    await s2.adapter.groupClosed({
      group: groupFixture({
        status: 'closed',
        closeReason: 'host_left',
        members: [memberFixture({ userId: u1 })],
      }),
      reason: 'host_left',
      ratingPromptIds: new Map(),
      endedIntents: [intent],
    });
    expect(s2.pushSend.mock.calls[0]?.[0]).toMatchObject({
      userId: u1,
      type: 'group_closed',
    });
    expect(s2.onIntentStopped).toHaveBeenCalledWith(intent);
  });

  it('never throws when dependencies reject', async () => {
    const group = groupFixture();
    const setup = createSetup();
    setup.exec.mockRejectedValue(new Error('db down'));

    await expect(
      setup.adapter.groupChanged(group, { kind: 'host_needed', actorId: null }),
    ).resolves.toBeUndefined();
    await expect(
      setup.adapter.groupClosed({
        group,
        reason: 'host_left',
        ratingPromptIds: new Map(),
        endedIntents: [],
      }),
    ).resolves.toBeUndefined();
  });
});
