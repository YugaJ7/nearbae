import { Module } from '@nestjs/common';

import { AppConfigModule } from '../app-config/app-config.module';
import { OnboardingGate } from './onboarding-gate';
import { UsersModule } from './users.module';

/** Provides {@link OnboardingGate} to feature modules that need onboarded callers. */
@Module({
  imports: [UsersModule, AppConfigModule],
  providers: [OnboardingGate],
  exports: [OnboardingGate],
})
export class OnboardingGateModule {}
