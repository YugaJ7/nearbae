import { Logger } from '@nestjs/common';
import { type Model, Types } from 'mongoose';

import type { SystemMessages } from '../../messages/system-messages';
import type { User } from '../../users/user.schema';
import { GroupActionMessages } from './group-action-messages';

describe('GroupActionMessages', () => {
  const groupId = new Types.ObjectId();
  const memberId = new Types.ObjectId();

  /** `stored`: the user document the lookup returns (`null` = no such user), or a lookup error. */
  function setup(stored: { readonly name?: string } | null | Error = { name: 'Kunal Verma' }) {
    const post = jest.fn().mockResolvedValue({ id: 'm1' });
    const exec =
      stored instanceof Error
        ? jest.fn().mockRejectedValue(stored)
        : jest.fn().mockResolvedValue(stored === null ? null : { _id: memberId, ...stored });
    const findById = jest.fn().mockReturnValue({ lean: () => ({ exec }) });
    const messages = new GroupActionMessages(
      { post } as unknown as SystemMessages,
      { findById } as unknown as Model<User>,
    );
    const warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
    return { messages, post, findById, warn };
  }

  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('posts the given params', async () => {
    const { messages, post } = setup();

    await messages.post(groupId, 'meeting_point_set', { label: 'Main gate' });

    expect(post).toHaveBeenCalledWith(groupId, 'meeting_point_set', { label: 'Main gate' });
  });

  it("posts another member's first name, read by id with a name-only projection", async () => {
    const { messages, post, findById } = setup({ name: 'Kunal Verma' });

    await messages.postWithMemberName(groupId, 'payment_confirmed', memberId);

    expect(findById).toHaveBeenCalledWith(memberId, { name: 1 });
    expect(post).toHaveBeenCalledWith(groupId, 'payment_confirmed', { name: 'Kunal' });
  });

  it.each([
    ['has no stored name', {}],
    ['no longer exists', null],
  ])('falls back to "Someone" when the member %s', async (_case, stored) => {
    const { messages, post } = setup(stored);

    await messages.postWithMemberName(groupId, 'item_unavailable', memberId);

    expect(post).toHaveBeenCalledWith(groupId, 'item_unavailable', { name: 'Someone' });
  });

  it('never throws: a failed post is logged at warn with ids only', async () => {
    const { messages, post, warn } = setup();
    post.mockRejectedValue(new Error('mongo down'));

    await expect(messages.post(groupId, 'host_changed', { name: 'Neha' })).resolves.toBeUndefined();

    expect(warn).toHaveBeenCalledWith(
      { groupId: groupId.toHexString(), systemCode: 'host_changed', err: 'Error' },
      'system message post failed',
    );
    expect(JSON.stringify(warn.mock.calls)).not.toContain('Neha');
  });

  it('never throws when the name lookup fails, and posts nothing', async () => {
    const { messages, post, warn } = setup(new Error('lookup failed'));

    await expect(
      messages.postWithMemberName(groupId, 'payment_confirmed', memberId),
    ).resolves.toBeUndefined();

    expect(post).not.toHaveBeenCalled();
    expect(warn).toHaveBeenCalledTimes(1);
  });
});
