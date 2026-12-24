import { Logger } from '@nestjs/common';
import { type Model, Types } from 'mongoose';

import type { RealtimeEmitter } from '../realtime/realtime-emitter';
import { InboxService } from './inbox.service';
import type { InboxNotification } from './notification.schema';
import type { PushMessage } from './push.types';

const userId = new Types.ObjectId();

const message: PushMessage = {
  userId,
  category: 'requests',
  type: 'request_incoming',
  route: '/requests/incoming/r1',
  eventId: 'push-event',
  title: 'Nearbae',
  body: 'Kunal wants to add 1 item to your order',
  channelId: 'requests',
  data: { v: '1', requestId: 'r1' },
};

function setup(create: jest.Mock): { inbox: InboxService; emitToUser: jest.Mock } {
  const emitToUser = jest.fn().mockReturnValue('inbox-event');
  const rows = {
    create,
    countDocuments: jest.fn().mockReturnValue({ exec: jest.fn().mockResolvedValue(3) }),
  };
  const inbox = new InboxService(
    rows as unknown as Model<InboxNotification>,
    { emitToUser } as unknown as RealtimeEmitter,
  );
  return { inbox, emitToUser };
}

describe('InboxService.record', () => {
  it('stores the row with its deep link and tells the app under a separate event id', async () => {
    const rowId = new Types.ObjectId();
    const create = jest.fn((doc: object) =>
      Promise.resolve({ toObject: () => ({ _id: rowId, ...doc }) }),
    );
    const { inbox, emitToUser } = setup(create);

    await expect(inbox.record(message)).resolves.toBe(rowId.toHexString());

    expect(create).toHaveBeenCalledWith(
      expect.objectContaining({
        userId,
        type: 'request_incoming',
        data: { route: '/requests/incoming/r1', requestId: 'r1' },
        readAt: null,
      }),
    );
    // No event id is passed on: the emitter makes a new one, never the push's.
    expect(emitToUser).toHaveBeenCalledWith(userId.toHexString(), 'notification.created', {
      notification: expect.objectContaining({ id: rowId.toHexString(), readAt: null }) as unknown,
      unreadCount: 3,
    });
  });

  it('returns null, emits nothing and logs no notification text when the write fails', async () => {
    const warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation();
    const { inbox, emitToUser } = setup(jest.fn().mockRejectedValue(new Error('db down')));

    await expect(inbox.record(message)).resolves.toBeNull();

    expect(emitToUser).not.toHaveBeenCalled();
    expect(warn).toHaveBeenCalledTimes(1);
    expect(JSON.stringify(warn.mock.calls)).not.toContain('Kunal');
    warn.mockRestore();
  });
});
