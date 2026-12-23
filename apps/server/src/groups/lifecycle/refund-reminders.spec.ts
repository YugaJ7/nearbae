import { Logger } from '@nestjs/common';
import { Types } from 'mongoose';

import { RefundReminders } from './refund-reminders';

describe('RefundReminders', () => {
  const groupId = new Types.ObjectId();
  const hostId = new Types.ObjectId();
  const payerId = new Types.ObjectId();
  const refunds = { hostId, payers: [{ userId: payerId, amountInr: 90 }] };

  function setup(send = jest.fn().mockResolvedValue(undefined)) {
    const users = {
      find: () => ({
        lean: () => ({ exec: () => Promise.resolve([{ _id: payerId, name: 'Riya Shah' }]) }),
      }),
    };
    return { send, reminders: new RefundReminders(users as never, { send }) };
  }

  afterEach(() => jest.restoreAllMocks());

  it('pushes the name and amount to the host, opening the group while they are in it', async () => {
    const { send, reminders } = setup();

    await reminders.remindHost(groupId, refunds, true);

    expect(send).toHaveBeenCalledWith(
      expect.objectContaining({
        userId: hostId,
        type: 'refund_due',
        route: `/groups/${groupId.toHexString()}`,
        body: 'Outside the app, please refund Riya ₹90',
      }),
    );
    // A shared tag would let the next refund replace this one on the phone.
    expect(send).not.toHaveBeenCalledWith(
      expect.objectContaining({ tag: expect.any(String) as string }),
    );
  });

  it('opens Home when the host has left or the group is gone', async () => {
    const { send, reminders } = setup();

    await reminders.remindHost(groupId, refunds, false);

    expect(send).toHaveBeenCalledWith(expect.objectContaining({ route: '/' }));
  });

  it('never throws, and logs without names or amounts', async () => {
    const warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
    const { reminders } = setup(jest.fn().mockRejectedValue(new Error('fcm down')));

    await expect(reminders.remindHost(groupId, refunds, true)).resolves.toBeUndefined();

    expect(warn).toHaveBeenCalledWith(
      { groupId: groupId.toHexString(), err: 'Error' },
      'refund reminder push failed',
    );
  });
});
