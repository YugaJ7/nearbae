import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { ACCOUNT_TOMBSTONE_MODEL, AccountTombstoneSchema } from './account-tombstone.schema';
import { AccountTombstones } from './account-tombstones';
import { USER_MODEL, UserSchema } from './user.schema';
import { UsersRepository } from './users.repository';
import { UsersService } from './users.service';

/** The `users` collection and account rules. Controllers (session, /me) live in their own modules. */
@Module({
  imports: [
    MongooseModule.forFeature([
      { name: USER_MODEL, schema: UserSchema },
      { name: ACCOUNT_TOMBSTONE_MODEL, schema: AccountTombstoneSchema },
    ]),
  ],
  providers: [UsersRepository, AccountTombstones, UsersService],
  exports: [UsersService, UsersRepository, AccountTombstones],
})
export class UsersModule {}
