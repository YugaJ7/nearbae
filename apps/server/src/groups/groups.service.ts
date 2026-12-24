import { HttpStatus, Injectable } from '@nestjs/common';
import { InjectConnection, InjectModel } from '@nestjs/mongoose';
import type { Connection, Model, Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { INTENT_MODEL, type Intent } from '../intents/intent.schema';
import { USER_MODEL, type User } from '../users/user.schema';
import { GROUP_MODEL, type Group } from './group.schema';

/** Result of the dev-only close. */
export interface DevClosed {
  readonly group: Group;
  readonly endedIntents: Intent[];
}

/** Group reads and the dev-only close (ADR 0032 #8, #13). Access: current active members only. */
@Injectable()
export class GroupsService {
  constructor(
    @InjectConnection() private readonly connection: Connection,
    @InjectModel(GROUP_MODEL) private readonly groups: Model<Group>,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>,
  ) {}

  /** Anyone who is not an active member (including members who left) gets 404, never 403. */
  async getForMember(user: User, groupId: Types.ObjectId): Promise<Group> {
    const group = await this.groups
      .findOne({ _id: groupId, members: { $elemMatch: { userId: user._id, state: 'active' } } })
      .lean<Group>()
      .exec();
    if (group === null) {
      throw new AppException('NOT_FOUND', 'Group not found', HttpStatus.NOT_FOUND);
    }
    return group;
  }

  /** Whether the group still exists: a closed group is deleted. */
  async exists(groupId: Types.ObjectId): Promise<boolean> {
    return (await this.groups.exists({ _id: groupId }).exec()) !== null;
  }

  /**
   * Dev only (never mounted on Render): deletes the group, frees its members and ends every member's
   * recruiting intent so everyone can post again. Returns the removed group and the intents it
   * ended (snapshots taken before the location was removed, for the nearby fan-out), or null.
   */
  async closeForDev(groupId: Types.ObjectId, now: Date = new Date()): Promise<DevClosed | null> {
    let removed = null as Group | null;
    let endedIntents: Intent[] = [];
    const session = await this.connection.startSession();
    try {
      await session.withTransaction(async () => {
        removed = await this.groups
          .findOneAndDelete({ _id: groupId }, { session })
          .lean<Group>()
          .exec();
        if (removed === null) return;
        endedIntents = await this.intents
          .find({ groupId, status: 'active' })
          .session(session)
          .lean<Intent[]>()
          .exec();
        await this.users
          .updateMany({ activeGroupId: groupId }, { $set: { activeGroupId: null } }, { session })
          .exec();
        await this.intents
          .updateMany(
            { groupId, status: 'active' },
            { $set: { status: 'cancelled', expiresAt: now }, $unset: { location: 1 } },
            { session },
          )
          .exec();
      });
    } finally {
      await session.endSession();
    }
    return removed === null ? null : { group: removed, endedIntents };
  }
}
