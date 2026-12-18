import { Module } from '@nestjs/common';

import { NearbyVisibilityModule } from '../nearby/visibility/nearby-visibility.module';
import { OnboardingGateModule } from '../users/onboarding-gate.module';
import { NotificationsModule } from '../notifications/notifications.module';
import { RealtimeModule } from '../realtime/realtime.module';
import { GroupMembershipWriter } from './group-membership.writer';
import { IntentEventsHub } from './intent-events.hub';
import { RequestAcceptService } from './request-accept.service';
import { REQUEST_EVENTS } from './request-events.port';
import { RequestEventsPublisher } from './request-events.publisher';
import { RequestExpiry } from './request-expiry';
import { RequestsController } from './requests.controller';
import { RequestsService } from './requests.service';

/**
 * Requests (ADR 0032). The rules live in `RequestsService` / `RequestAcceptService` (Claude-owned);
 * models come from `NearbyVisibilityModule`, which owns who-can-see-whom.
 */
@Module({
  imports: [NearbyVisibilityModule, OnboardingGateModule, RealtimeModule, NotificationsModule],
  controllers: [RequestsController],
  providers: [
    RequestsService,
    RequestAcceptService,
    RequestExpiry,
    GroupMembershipWriter,
    IntentEventsHub,
    { provide: REQUEST_EVENTS, useClass: RequestEventsPublisher },
  ],
  exports: [RequestsService, RequestAcceptService, IntentEventsHub],
})
export class RequestsModule {}
