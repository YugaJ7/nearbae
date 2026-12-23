import { Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model, Types } from 'mongoose';

import { type SystemMessageKey, SystemMessages } from '../../messages/system-messages';
import { firstNameOf } from '../../nearby/nearby.mapper';
import { USER_MODEL, type User } from '../../users/user.schema';

type UserName = Pick<User, '_id' | 'name'>;
type Params = Readonly<Record<string, string>>;

/**
 * System messages for group actions (realtime-events §3.6). Callers post only after the state write
 * committed and only when it changed. Best effort: a failure is logged at warn with ids only and
 * never fails the request. Names are first names only; system messages never send a push.
 */
@Injectable()
export class GroupActionMessages {
  private readonly logger = new Logger(GroupActionMessages.name);

  constructor(
    private readonly systemMessages: SystemMessages,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
  ) {}

  /** Posts `key` with ready `params` (e.g. the actor's first name, a meeting point label). */
  async post(groupId: Types.ObjectId, key: SystemMessageKey, params: Params): Promise<void> {
    await this.safely(groupId, key, () => Promise.resolve(params));
  }

  /** Posts `key` with `{ name }` = the first name of another member, looked up by id. */
  async postWithMemberName(
    groupId: Types.ObjectId,
    key: SystemMessageKey,
    memberId: Types.ObjectId,
  ): Promise<void> {
    await this.safely(groupId, key, async () => {
      const user = await this.users.findById(memberId, { name: 1 }).lean<UserName>().exec();
      return { name: firstNameOf(user?.name) };
    });
  }

  private async safely(
    groupId: Types.ObjectId,
    key: SystemMessageKey,
    params: () => Promise<Params>,
  ): Promise<void> {
    try {
      await this.systemMessages.post(groupId, key, await params());
    } catch (error: unknown) {
      this.logger.warn(
        {
          groupId: groupId.toHexString(),
          systemCode: key,
          err: error instanceof Error ? error.name : 'unknown',
        },
        'system message post failed',
      );
    }
  }
}
