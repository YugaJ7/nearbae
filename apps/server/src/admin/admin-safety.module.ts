import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { AccountModule } from '../account/account.module';
import type { EnvService } from '../config/env.config';
import { SafetyModule } from '../safety/safety.module';
import { UsersModule } from '../users/users.module';
import { AdminSafetyController } from './admin-safety.controller';
import { ADMIN_UIDS, AdminGuard } from './admin.guard';

/** Always mounted, unlike `AdminModule`, which belongs to circles (ADR 0031 #1). */
@Module({
  imports: [SafetyModule, AccountModule, UsersModule],
  controllers: [AdminSafetyController],
  providers: [
    AdminGuard,
    {
      provide: ADMIN_UIDS,
      inject: [ConfigService],
      useFactory: (config: EnvService): readonly string[] =>
        config.get('ADMIN_UIDS', { infer: true }),
    },
  ],
})
export class AdminSafetyModule {}
