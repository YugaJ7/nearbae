import { HttpStatus, Logger } from '@nestjs/common';
import { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { GroupsService } from '../groups/groups.service';
import { groupFixture, memberFixture } from '../groups/testing/group.fixtures';
import type { InboxService } from '../notifications/inbox.service';
import type { PushSender } from '../notifications/push-sender';
import type { RealtimeEmitter } from '../realtime/realtime-emitter';
import type { User } from '../users/user.schema';
import type { Message } from './message.schema';
import { MESSAGE_RATE_LIMIT, MessageRateLimiter } from './message-rate-limiter';
import { MessagesService } from './messages.service';

function makeListModel(docs: Message[]) {
  const exec = jest.fn().mockResolvedValue(docs);
  const lean = jest.fn().mockReturnValue({ exec });
  const limit = jest.fn().mockReturnValue({ lean });
  const sort = jest.fn().mockReturnValue({ limit });
  const find = jest.fn().mockReturnValue({ sort });
  return { find, sort, limit, exec };
}

/** `findOne(...).lean().exec()` resolving to each value in turn (the last one repeats). */
function findOneReturning(...results: (Message | null)[]): jest.Mock {
  const findOne = jest.fn();
  results.forEach((result, idx) => {
    const ret = { lean: () => ({ exec: jest.fn().mockResolvedValue(result) }) };
    if (idx === results.length - 1) findOne.mockReturnValue(ret);
    else findOne.mockReturnValueOnce(ret);
  });
  return findOne;
}

describe('MessagesService', () => {
  const senderId = new Types.ObjectId();
  const offlinePeerId = new Types.ObjectId();
  const onlinePeerId = new Types.ObjectId();
  const groupId = new Types.ObjectId();
  const sender = { _id: senderId, name: 'Asha Sharma' } as unknown as User;
  const now = new Date('2026-12-08T21:40:00.000Z');
  const deleteChatRows = jest.fn().mockResolvedValue(undefined);
  const inbox = { deleteChatRows } as unknown as InboxService;

  const group = groupFixture({
    _id: groupId,
    status: 'open',
    hostId: senderId,
    members: [
      memberFixture({ userId: senderId, role: 'host', state: 'active' }),
      memberFixture({ userId: offlinePeerId, role: 'joiner', state: 'active' }),
      memberFixture({ userId: onlinePeerId, role: 'joiner', state: 'active' }),
    ],
  });

  function textMessage(overrides: Partial<Message> = {}): Message {
    return {
      _id: new Types.ObjectId(),
      groupId,
      senderId,
      clientMessageId: 'cid-dup-1234',
      type: 'text',
      body: 'Hello',
      params: null,
      createdAt: now,
      ...overrides,
    };
  }

  function memberGroups(): GroupsService {
    return {
      getForMember: jest.fn().mockResolvedValue(group),
      exists: jest.fn().mockResolvedValue(true),
    } as unknown as GroupsService;
  }

  /** The limiter has no free slot left for `userId` unless one was released. */
  function fillLimiter(userId: Types.ObjectId): void {
    for (let i = 0; i < MESSAGE_RATE_LIMIT; i += 1) rateLimiter.reserve(userId.toHexString());
  }

  let rateLimiter: MessageRateLimiter;

  beforeEach(() => {
    rateLimiter = new MessageRateLimiter();
  });

  afterEach(() => {
    rateLimiter.onModuleDestroy();
    jest.restoreAllMocks();
  });

  it('lists messages newest first with default limit 30 and nextBefore cursor', async () => {
    const docs: Message[] = Array.from({ length: 3 }, (_, idx) =>
      textMessage({ clientMessageId: `cid-${idx}-1234`, body: `msg ${idx}` }),
    );
    const model = makeListModel(docs);
    const emitter = { emitToGroup: jest.fn(), isOnline: jest.fn() } as unknown as RealtimeEmitter;
    const push = { send: jest.fn() } as unknown as PushSender;

    const service = new MessagesService(
      model as never,
      memberGroups(),
      rateLimiter,
      emitter,
      push,
      inbox,
    );
    const page = await service.list(sender, groupId, undefined, 2);

    expect(model.limit).toHaveBeenCalledWith(3);
    expect(page.items).toHaveLength(2);
    expect(page.nextBefore).toBe(docs[1]?._id.toHexString());
  });

  it('sends a new message, emits message.created, and pushes only to offline peers', async () => {
    const msgId = new Types.ObjectId();
    const create = jest
      .fn()
      .mockResolvedValue(
        textMessage({ _id: msgId, clientMessageId: 'cid-unique-1234', body: 'A'.repeat(120) }),
      );
    const getForMember = jest.fn().mockResolvedValue(group);
    const groupsService = {
      getForMember,
      exists: jest.fn().mockResolvedValue(true),
    } as unknown as GroupsService;
    const emitToGroup = jest.fn().mockReturnValue('evt-123');
    const isOnline = jest
      .fn()
      .mockImplementation((uid: string) => uid === onlinePeerId.toHexString());
    const emitter = { emitToGroup, isOnline } as unknown as RealtimeEmitter;
    const sendPush = jest.fn().mockResolvedValue({ status: 'sent', sent: 1, failed: 0 });
    const push = { send: sendPush } as unknown as PushSender;

    const service = new MessagesService(
      { create, findOne: findOneReturning(null) } as never,
      groupsService,
      rateLimiter,
      emitter,
      push,
      inbox,
    );
    const result = await service.send(sender, groupId, 'cid-unique-1234', 'A'.repeat(120));

    expect(result.created).toBe(true);
    expect(result.message.id).toBe(msgId.toHexString());
    // Checked before the insert and again after it (a close may have raced the send).
    expect(getForMember).toHaveBeenCalledTimes(2);
    expect(emitToGroup).toHaveBeenCalledWith(groupId.toHexString(), 'message.created', {
      message: result.message,
    });
    expect(sendPush).toHaveBeenCalledTimes(1);
    const pushCall = (sendPush.mock.calls as unknown[][])[0]?.[0] as {
      userId: Types.ObjectId;
      category: string;
      route: string;
      tag: string;
      body: string;
      eventId: string;
    };
    expect(pushCall.userId).toEqual(offlinePeerId);
    expect(pushCall.category).toBe('messages');
    expect(pushCall.route).toBe(`/groups/${groupId.toHexString()}`);
    expect(pushCall.tag).toBe(`message:${groupId.toHexString()}`);
    expect(pushCall.eventId).toBe('evt-123');
    expect(pushCall.body.length).toBeLessThanOrEqual(100);
    expect(pushCall.body.startsWith('Asha: ')).toBe(true);
  });

  it.each([
    { exists: true, deletions: 0 },
    { exists: false, deletions: 1 },
  ])(
    'removes late chat inbox rows only when the group closed meanwhile (exists: $exists)',
    async ({ exists, deletions }) => {
      deleteChatRows.mockClear();
      const service = new MessagesService(
        {
          create: jest.fn().mockResolvedValue(textMessage()),
          findOne: findOneReturning(null),
        } as never,
        {
          getForMember: jest.fn().mockResolvedValue(group),
          exists: jest.fn().mockResolvedValue(exists),
        } as unknown as GroupsService,
        rateLimiter,
        {
          emitToGroup: jest.fn().mockReturnValue('evt-1'),
          isOnline: (uid: string) => uid === onlinePeerId.toHexString(),
        } as unknown as RealtimeEmitter,
        { send: jest.fn().mockResolvedValue({ status: 'skipped_setting' }) },
        inbox,
      );

      await service.send(sender, groupId, 'cid-late-1234', 'Hello');

      expect(deleteChatRows).toHaveBeenCalledTimes(deletions);
      if (deletions > 0) expect(deleteChatRows).toHaveBeenCalledWith(groupId, [offlinePeerId]);
    },
  );

  it('answers an idempotent retry with the stored message before the rate limit', async () => {
    const existing = textMessage();
    const create = jest.fn();
    const emitToGroup = jest.fn();
    const sendPush = jest.fn();
    fillLimiter(senderId);

    const service = new MessagesService(
      { create, findOne: findOneReturning(existing) } as never,
      memberGroups(),
      rateLimiter,
      { emitToGroup, isOnline: jest.fn() } as unknown as RealtimeEmitter,
      { send: sendPush },
      inbox,
    );
    const result = await service.send(sender, groupId, 'cid-dup-1234', 'Hello');

    expect(result).toEqual({
      message: expect.objectContaining({ id: existing._id.toHexString() }) as unknown,
      created: false,
    });
    expect(create).not.toHaveBeenCalled();
    expect(emitToGroup).not.toHaveBeenCalled();
    expect(sendPush).not.toHaveBeenCalled();
  });

  it('rejects a clientMessageId already used by another member without using a slot', async () => {
    const theirs = textMessage({ senderId: offlinePeerId });
    const create = jest.fn();
    const service = new MessagesService(
      { create, findOne: findOneReturning(theirs) } as never,
      memberGroups(),
      rateLimiter,
      { emitToGroup: jest.fn(), isOnline: jest.fn() } as unknown as RealtimeEmitter,
      { send: jest.fn() },
      inbox,
    );

    const err = await service.send(sender, groupId, 'cid-dup-1234', 'Hi').catch((e: unknown) => e);

    expect((err as AppException).code).toBe('VALIDATION_FAILED');
    expect(create).not.toHaveBeenCalled();
    expect(() => {
      fillLimiter(senderId);
    }).not.toThrow();
  });

  it('returns the winner of a concurrent duplicate insert (11000) without emitting or pushing', async () => {
    const existing = textMessage();
    const create = jest.fn().mockRejectedValue({ code: 11000 });
    const emitToGroup = jest.fn();
    const sendPush = jest.fn();

    const service = new MessagesService(
      { create, findOne: findOneReturning(null, existing) } as never,
      memberGroups(),
      rateLimiter,
      { emitToGroup, isOnline: jest.fn() } as unknown as RealtimeEmitter,
      { send: sendPush },
      inbox,
    );
    const result = await service.send(sender, groupId, 'cid-dup-1234', 'Hello');

    expect(result.created).toBe(false);
    expect(result.message.id).toBe(existing._id.toHexString());
    expect(emitToGroup).not.toHaveBeenCalled();
    expect(sendPush).not.toHaveBeenCalled();
    expect(() => {
      fillLimiter(senderId);
    }).not.toThrow();
  });

  it('removes the message and answers 404 when the group closed while it was being stored', async () => {
    const msgId = new Types.ObjectId();
    const create = jest.fn().mockResolvedValue(textMessage({ _id: msgId }));
    const deleteOne = jest.fn().mockReturnValue({ exec: jest.fn().mockResolvedValue({}) });
    const gone = new AppException('NOT_FOUND', 'Group not found', HttpStatus.NOT_FOUND);
    const groupsService = {
      getForMember: jest.fn().mockResolvedValueOnce(group).mockRejectedValueOnce(gone),
    } as unknown as GroupsService;
    const emitToGroup = jest.fn();
    const sendPush = jest.fn();

    const service = new MessagesService(
      { create, deleteOne, findOne: findOneReturning(null) } as never,
      groupsService,
      rateLimiter,
      { emitToGroup, isOnline: jest.fn() } as unknown as RealtimeEmitter,
      { send: sendPush },
      inbox,
    );

    await expect(service.send(sender, groupId, 'cid-race-1234', 'Hi')).rejects.toBe(gone);
    expect(deleteOne).toHaveBeenCalledWith({ _id: msgId });
    expect(emitToGroup).not.toHaveBeenCalled();
    expect(sendPush).not.toHaveBeenCalled();
    expect(() => {
      fillLimiter(senderId);
    }).not.toThrow();
  });

  it('still answers 404 when removing the raced message fails, logging ids only', async () => {
    const create = jest.fn().mockResolvedValue(textMessage({ body: 'secret plans' }));
    const deleteOne = jest
      .fn()
      .mockReturnValue({ exec: jest.fn().mockRejectedValue(new Error('mongo down')) });
    const gone = new AppException('NOT_FOUND', 'Group not found', HttpStatus.NOT_FOUND);
    const groupsService = {
      getForMember: jest.fn().mockResolvedValueOnce(group).mockRejectedValueOnce(gone),
    } as unknown as GroupsService;
    const warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);

    const service = new MessagesService(
      { create, deleteOne, findOne: findOneReturning(null) } as never,
      groupsService,
      rateLimiter,
      { emitToGroup: jest.fn(), isOnline: jest.fn() } as unknown as RealtimeEmitter,
      { send: jest.fn() },
      inbox,
    );

    await expect(service.send(sender, groupId, 'cid-race-5678', 'secret plans')).rejects.toBe(gone);
    expect(warn).toHaveBeenCalledTimes(1);
    expect(JSON.stringify(warn.mock.calls)).not.toContain('secret plans');
  });

  it('does not fail send when push dispatch rejects', async () => {
    const create = jest
      .fn()
      .mockResolvedValue(textMessage({ clientMessageId: 'cid-pushfail-1', body: 'Hi' }));
    const emitter = {
      emitToGroup: jest.fn().mockReturnValue('evt-1'),
      isOnline: jest.fn().mockReturnValue(false),
    } as unknown as RealtimeEmitter;
    const push = {
      send: jest.fn().mockRejectedValue(new Error('FCM down')),
    } as unknown as PushSender;

    const service = new MessagesService(
      { create, findOne: findOneReturning(null) } as never,
      memberGroups(),
      rateLimiter,
      emitter,
      push,
      inbox,
    );
    await expect(service.send(sender, groupId, 'cid-pushfail-1', 'Hi')).resolves.toMatchObject({
      created: true,
    });
  });

  it('rejects sends to closed groups', async () => {
    const closedGroup = groupFixture({ ...group, status: 'closed' });
    const groupsService = {
      getForMember: jest.fn().mockResolvedValue(closedGroup),
    } as unknown as GroupsService;
    const service = new MessagesService(
      {} as never,
      groupsService,
      rateLimiter,
      {} as RealtimeEmitter,
      {} as PushSender,
      inbox,
    );

    await expect(service.send(sender, groupId, 'cid-closed-1', 'Hi')).rejects.toBeInstanceOf(
      AppException,
    );
  });
});
