import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model, Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { RealtimeEmitter } from '../realtime/realtime-emitter';
import { userNotFound } from '../safety/blocks.service';
import { ModerationService } from '../safety/moderation.service';
import { USER_MODEL, type User } from '../users/user.schema';
import { AccountDetacher } from './account-detacher';

/** Admin suspends or reinstates an account (state-machines §6). */
@Injectable()
export class AccountSuspensionService {
  private readonly logger = new Logger(AccountSuspensionService.name);

  constructor(
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    private readonly detacher: AccountDetacher,
    private readonly moderation: ModerationService,
    private readonly emitter: RealtimeEmitter,
  ) {}

  /**
   * The status change blocks every call and socket at once; the rest can be repeated, and the
   * sweeper does so. The Firebase sign-in stays valid on purpose: the person must still be able to
   * see why, and to delete the account (ADR 0036 #16).
   */
  async suspend(userId: Types.ObjectId, reason: string, now: Date = new Date()): Promise<void> {
    const user = await this.users
      .findOneAndUpdate(
        { _id: userId, status: { $in: ['active', 'suspended'] } },
        { $set: { status: 'suspended', suspension: { reason, at: now } } },
        { returnDocument: 'after', runValidators: true },
      )
      .lean<User>()
      .exec();
    if (user === null) throw userNotFound();

    this.emitter.revokeSessions(userId.toHexString(), 'suspended');
    this.logger.log({ userId: userId.toHexString() }, 'Account suspended');
    await this.detacher.detach(userId, now);
  }

  async reinstate(userId: Types.ObjectId, now: Date = new Date()): Promise<void> {
    const user = await this.users
      .findOneAndUpdate(
        { _id: userId, status: 'suspended' },
        { $set: { status: 'active', reinstatedAt: now }, $unset: { suspension: 1 } },
        { returnDocument: 'after' },
      )
      .lean<User>()
      .exec();
    if (user === null) {
      const exists = await this.users.exists({ _id: userId, status: { $ne: 'deleted' } }).exec();
      if (exists === null) throw userNotFound();
      throw new AppException('USER_NOT_SUSPENDED', 'User is not suspended', HttpStatus.CONFLICT);
    }
    await this.moderation.recount(userId);
    this.logger.log({ userId: userId.toHexString() }, 'Account reinstated');
  }
}
