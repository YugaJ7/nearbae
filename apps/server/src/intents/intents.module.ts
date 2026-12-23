import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { MongooseModule } from '@nestjs/mongoose';

import type { EnvService } from '../config/env.config';
import { RealtimeModule } from '../realtime/realtime.module';
import { OnboardingGateModule } from '../users/onboarding-gate.module';
import { UsersModule } from '../users/users.module';
import { INTENT_EVENTS } from './intent-events.port';
import { INTENT_MODEL, IntentSchema } from './intent.schema';
import { IntentsController } from './intents.controller';
import { IntentsRepository } from './intents.repository';
import { IntentsService } from './intents.service';
import { INTENT_LOCATION_FUZZ_M, LocationFuzzer } from './location-fuzz';
import { LocationWriteLimiter } from './location-write-limiter';
import { IntentEventsHub } from '../requests/intent-events.hub';
import { RequestsModule } from '../requests/requests.module';

/** Live intent lifecycle endpoints (`/v1/intents*`). */
@Module({
  imports: [
    UsersModule,
    OnboardingGateModule,
    RealtimeModule,
    RequestsModule,
    MongooseModule.forFeature([{ name: INTENT_MODEL, schema: IntentSchema }]),
  ],
  controllers: [IntentsController],
  providers: [
    IntentsRepository,
    IntentsService,
    LocationWriteLimiter,
    LocationFuzzer,
    {
      provide: INTENT_LOCATION_FUZZ_M,
      inject: [ConfigService],
      useFactory: (config: EnvService): number =>
        config.get('INTENT_LOCATION_FUZZ_M', { infer: true }),
    },
    { provide: INTENT_EVENTS, useExisting: IntentEventsHub },
  ],
  exports: [IntentsService, IntentsRepository, INTENT_EVENTS, LocationWriteLimiter],
})
export class IntentsModule {}
