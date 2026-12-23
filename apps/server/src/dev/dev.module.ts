import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { MongooseModule } from '@nestjs/mongoose';

import { ADMIN_UIDS, AdminGuard } from '../admin/admin.guard';
import type { EnvService } from '../config/env.config';
import { GROUP_MODEL, GroupSchema } from '../groups/group.schema';
import { GroupsModule } from '../groups/groups.module';
import { INTENT_MODEL, IntentSchema } from '../intents/intent.schema';
import { IntentsModule } from '../intents/intents.module';
import { REQUEST_MODEL, RequestSchema } from '../requests/request.schema';
import { RequestsModule } from '../requests/requests.module';
import { USER_MODEL, UserSchema } from '../users/user.schema';
import { DevGroupsController } from './dev-groups.controller';
import { DevSeedController } from './dev-seed.controller';
import { DevSeedService } from './dev-seed.service';
import { SEED_RNG, SeedAutoResponder } from './seed-auto-responder';

/**
 * Development-only seed and group routes (`POST /v1/dev/seed`, `DELETE /v1/dev/seed`,
 * `POST /v1/dev/groups/:groupId/close`).
 * Mounted only when `ENABLE_DEV_ROUTES=true` (ADR 0025 #1, ADR 0031 #11).
 */
@Module({
  imports: [
    IntentsModule,
    GroupsModule,
    RequestsModule,
    MongooseModule.forFeature([
      { name: USER_MODEL, schema: UserSchema },
      { name: INTENT_MODEL, schema: IntentSchema },
      { name: REQUEST_MODEL, schema: RequestSchema },
      { name: GROUP_MODEL, schema: GroupSchema },
    ]),
  ],
  controllers: [DevSeedController, DevGroupsController],
  providers: [
    DevSeedService,
    SeedAutoResponder,
    { provide: SEED_RNG, useValue: Math.random },
    AdminGuard,
    {
      provide: ADMIN_UIDS,
      inject: [ConfigService],
      useFactory: (config: EnvService): readonly string[] =>
        config.get('ADMIN_UIDS', { infer: true }),
    },
  ],
})
export class DevModule {}
