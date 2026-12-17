import { Module } from '@nestjs/common';

import { NearbyVisibilityModule } from '../nearby/visibility/nearby-visibility.module';
import { OnboardingGateModule } from '../users/onboarding-gate.module';
import { GroupsController } from './groups.controller';
import { GroupsService } from './groups.service';

/** Minimal Phase 5 groups (ADR 0032); chat, payments and leave arrive in Phase 6. */
@Module({
  imports: [NearbyVisibilityModule, OnboardingGateModule],
  controllers: [GroupsController],
  providers: [GroupsService],
  exports: [GroupsService],
})
export class GroupsModule {}
