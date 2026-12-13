import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { CirclesModule } from '../circles/circles.module';
import type { EnvService } from '../config/env.config';
import { AdminCirclesController } from './admin-circles.controller';
import { ADMIN_UIDS, AdminGuard } from './admin.guard';

/** `/v1/admin/*` routes (platform admins only, ADR 0025 #3). */
@Module({
  imports: [CirclesModule],
  controllers: [AdminCirclesController],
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
export class AdminModule {}
