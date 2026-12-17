import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model, Types } from 'mongoose';

import { GROUP_MODEL, type Group } from '../../groups/group.schema';
import type { GroupPeerLookup } from './visibility.ports';

/** Active members of the user's not-closed groups never see each other on nearby (SPEC §13). */
@Injectable()
export class MongoGroupPeerLookup implements GroupPeerLookup {
  constructor(@InjectModel(GROUP_MODEL) private readonly groups: Model<Group>) {}

  async groupPeersOf(userId: Types.ObjectId): Promise<ReadonlySet<string>> {
    const groups = await this.groups
      .find(
        { members: { $elemMatch: { userId, state: 'active' } }, status: { $ne: 'closed' } },
        { members: 1 },
      )
      .lean<Pick<Group, 'members'>[]>()
      .exec();
    const own = userId.toHexString();
    const peers = new Set<string>();
    for (const group of groups) {
      for (const member of group.members) {
        const id = member.userId.toHexString();
        if (member.state === 'active' && id !== own) peers.add(id);
      }
    }
    return peers;
  }
}
