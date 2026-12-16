import { Module } from '@nestjs/common';

import { IntentsModule } from '../intents/intents.module';
import { OnboardingGateModule } from '../users/onboarding-gate.module';
import { UsersModule } from '../users/users.module';
import { NearbyController } from './nearby.controller';
import { NearbyService } from './nearby.service';
import { NearbyVisibilityModule } from './visibility/nearby-visibility.module';

/** Nearby radar endpoint (`/v1/nearby`). */
@Module({
  imports: [UsersModule, OnboardingGateModule, IntentsModule, NearbyVisibilityModule],
  controllers: [NearbyController],
  providers: [NearbyService],
  exports: [NearbyService],
})
export class NearbyModule {}
