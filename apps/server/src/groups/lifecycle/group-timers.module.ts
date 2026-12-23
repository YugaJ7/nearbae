import { Module } from '@nestjs/common';

import { GroupsModule } from '../groups.module';
import { GroupTimers } from './group-timers';

/**
 * The single {@link GroupTimers} instance (host-dropout and delivery-reminder timers + sweeper,
 * ADR 0034 #10, #13). Its own module so `RequestsModule` (accept creates `host_needed` groups) can
 * arm timers without importing `GroupLifecycleModule`, which would close the cycle
 * `GroupLifecycleModule → IntentsModule → RequestsModule`.
 */
@Module({
  imports: [GroupsModule],
  providers: [GroupTimers],
  exports: [GroupTimers],
})
export class GroupTimersModule {}
