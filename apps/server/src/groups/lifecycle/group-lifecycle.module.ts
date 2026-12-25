import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import type { EnvService } from '../../config/env.config';
import { IntentsModule } from '../../intents/intents.module';
import { INTENT_LOCATION_FUZZ_M, LocationFuzzer } from '../../intents/location-fuzz';
import { MessagesModule } from '../../messages/messages.module';
import { GroupsModule } from '../groups.module';
import { FindMoreService } from './find-more.service';
import { GroupLifecycleController } from './group-lifecycle.controller';
import { GroupLifecycleService } from './group-lifecycle.service';
import { GroupTimersModule } from './group-timers.module';
import { RefundReminders } from './refund-reminders';

/**
 * Group lifecycle: leave, close, find more (Phase 6, ADR 0034). The hostless and delivery-reminder
 * timers live in `GroupTimersModule` (one `GroupTimers` instance shared with requests and actions).
 */
@Module({
  imports: [GroupsModule, IntentsModule, MessagesModule, GroupTimersModule],
  controllers: [GroupLifecycleController],
  providers: [
    GroupLifecycleService,
    FindMoreService,
    RefundReminders,
    LocationFuzzer,
    {
      provide: INTENT_LOCATION_FUZZ_M,
      inject: [ConfigService],
      useFactory: (config: EnvService): number =>
        config.get('INTENT_LOCATION_FUZZ_M', { infer: true }),
    },
  ],
  exports: [GroupLifecycleService],
})
export class GroupLifecycleModule {}
