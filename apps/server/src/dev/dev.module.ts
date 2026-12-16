import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { MongooseModule } from '@nestjs/mongoose';

import { ADMIN_UIDS, AdminGuard } from '../admin/admin.guard';
import type { EnvService } from '../config/env.config';
import { INTENT_MODEL, IntentSchema } from '../intents/intent.schema';
import { IntentsModule } from '../intents/intents.module';
import { USER_MODEL, UserSchema } from '../users/user.schema';
import { DevSeedController } from './dev-seed.controller';
import { DevSeedService } from './dev-seed.service';

/**
 * Development-only seed routes (`POST /v1/dev/seed`, `DELETE /v1/dev/seed`).
 * Mounted only when `ENABLE_DEV_ROUTES=true` (ADR 0025 #1, ADR 0031 #11).
 */
@Module({
  imports: [
    IntentsModule,
    MongooseModule.forFeature([
      { name: USER_MODEL, schema: UserSchema },
      { name: INTENT_MODEL, schema: IntentSchema },
    ]),
  ],
  controllers: [DevSeedController],
  providers: [
    DevSeedService,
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
