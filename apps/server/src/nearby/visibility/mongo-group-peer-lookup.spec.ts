import { type Model, Types } from 'mongoose';

import type { Group } from '../../groups/group.schema';
import { MongoGroupPeerLookup } from './mongo-group-peer-lookup';

describe('MongoGroupPeerLookup', () => {
  function setup(groupsResult: unknown) {
    const exec = jest.fn().mockResolvedValue(groupsResult);
    const lean = jest.fn().mockReturnValue({ exec });
    const find = jest.fn().mockReturnValue({ lean });
    const lookup = new MongoGroupPeerLookup({ find } as unknown as Model<Group>);
    return { lookup, find, lean, exec };
  }

  it('queries non-closed groups where the user is an active member and returns empty set when none', async () => {
    const userId = new Types.ObjectId();
    const { lookup, find } = setup([]);

    const peers = await lookup.groupPeersOf(userId);

    expect(find).toHaveBeenCalledWith(
      { members: { $elemMatch: { userId, state: 'active' } }, status: { $ne: 'closed' } },
      { members: 1 },
    );
    expect(peers.size).toBe(0);
  });

  it('returns active peers across groups while excluding the user and inactive members', async () => {
    const userId = new Types.ObjectId();
    const peerA = new Types.ObjectId();
    const peerB = new Types.ObjectId();
    const leftPeer = new Types.ObjectId();
    const { lookup } = setup([
      {
        members: [
          { userId, state: 'active' },
          { userId: peerA, state: 'active' },
          { userId: leftPeer, state: 'left' },
        ],
      },
      {
        members: [
          { userId, state: 'active' },
          { userId: peerA, state: 'active' },
          { userId: peerB, state: 'active' },
        ],
      },
    ]);

    const peers = await lookup.groupPeersOf(userId);

    expect(peers).toEqual(new Set([peerA.toHexString(), peerB.toHexString()]));
  });
});
