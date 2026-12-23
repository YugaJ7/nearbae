import type { Model, QueryFilter } from 'mongoose';

import type { GroupEventsPort } from './events/group-events.port';
import { GroupMutator, withVersionBump, writeFilter } from './group-mutator';
import type { Group } from './group.schema';
import { groupFixture, memberFixture } from './testing/group.fixtures';

const UPDATED_AT = new Date('2026-12-23T10:00:00.000Z');

function query<T>(value: T): { lean: () => { exec: () => Promise<T> } } {
  return { lean: () => ({ exec: () => Promise.resolve(value) }) };
}

describe('writeFilter', () => {
  it('guards on _id, version and updatedAt so unversioned writes force a re-read', () => {
    const group = groupFixture({ version: 4, updatedAt: UPDATED_AT });
    expect(writeFilter(group)).toEqual({ _id: group._id, version: 4, updatedAt: UPDATED_AT });
  });

  it('falls back to _id and version when updatedAt is missing', () => {
    const group = { ...groupFixture({ version: 2 }), updatedAt: undefined } as unknown as Group;
    expect(writeFilter(group)).toEqual({ _id: group._id, version: 2 });
  });
});

describe('withVersionBump', () => {
  it('adds version +1 and keeps other $inc fields', () => {
    expect(withVersionBump({ $inc: { activeCount: 1 } })).toEqual({
      $inc: { activeCount: 1, version: 1 },
    });
  });
});

describe('GroupMutator.mutate', () => {
  it('re-reads and re-decides when a concurrent write changed updatedAt', async () => {
    const me = memberFixture();
    const stale = groupFixture({ version: 3, updatedAt: UPDATED_AT, members: [me] });
    const fresh = { ...stale, updatedAt: new Date(UPDATED_AT.getTime() + 1) };
    const written = { ...fresh, version: 4 };
    const findById = jest.fn().mockReturnValueOnce(query(stale)).mockReturnValueOnce(query(fresh));
    const findOneAndUpdate = jest
      .fn<ReturnType<typeof query<Group | null>>, [QueryFilter<Group>, unknown, unknown]>()
      .mockReturnValueOnce(query(null))
      .mockReturnValueOnce(query(written));
    const groupChanged = jest.fn().mockResolvedValue(undefined);
    const mutator = new GroupMutator({ findById, findOneAndUpdate } as unknown as Model<Group>, {
      groupChanged,
      groupClosed: jest.fn(),
    } satisfies GroupEventsPort);
    const decide = jest.fn().mockReturnValue({
      update: { $set: { hostUpiId: null } },
      change: { kind: 'meeting_point', actorId: me.userId },
    });

    const result = await mutator.mutate(stale._id, me.userId, decide);

    expect(result).toEqual({ group: written, changed: true });
    expect(decide).toHaveBeenCalledTimes(2);
    expect(findOneAndUpdate.mock.calls[0]?.[0]).toEqual(writeFilter(stale));
    expect(findOneAndUpdate.mock.calls[1]?.[0]).toEqual(writeFilter(fresh));
    expect(groupChanged).toHaveBeenCalledTimes(1);
  });
});
