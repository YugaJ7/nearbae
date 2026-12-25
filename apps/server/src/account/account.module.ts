import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { CIRCLE_MODEL, CircleSchema } from '../circles/circle.schema';
import { MEMBERSHIP_MODEL, MembershipSchema } from '../circles/membership.schema';
import { DEVICE_MODEL, DeviceSchema } from '../devices/device.schema';
import { GroupActionsModule } from '../groups/actions/group-actions.module';
import { GroupsModule } from '../groups/groups.module';
import { GroupLifecycleModule } from '../groups/lifecycle/group-lifecycle.module';
import { IntentsModule } from '../intents/intents.module';
import { RequestsModule } from '../requests/requests.module';
import { SafetyModule } from '../safety/safety.module';
import { UsersModule } from '../users/users.module';
import { AccountDeletionService } from './account-deletion.service';
import { AccountDetacher } from './account-detacher';
import { AccountPurger } from './account-purger';
import { AccountSuspensionService } from './account-suspension.service';
import { AccountSweeper } from './account-sweeper';
import { AccountController } from './account.controller';

/** Account deletion, suspension and purge (Phase 9, state-machines §6, ADR 0036). */
@Module({
  imports: [
    UsersModule,
    IntentsModule,
    RequestsModule,
    // Re-exports the user, block, request, group, message, history, rating and inbox models.
    GroupsModule,
    GroupActionsModule,
    GroupLifecycleModule,
    SafetyModule,
    MongooseModule.forFeature([
      { name: DEVICE_MODEL, schema: DeviceSchema },
      { name: MEMBERSHIP_MODEL, schema: MembershipSchema },
      { name: CIRCLE_MODEL, schema: CircleSchema },
    ]),
  ],
  controllers: [AccountController],
  providers: [
    AccountDetacher,
    AccountDeletionService,
    AccountSuspensionService,
    AccountPurger,
    AccountSweeper,
  ],
  exports: [AccountDeletionService, AccountSuspensionService],
})
export class AccountModule {}
