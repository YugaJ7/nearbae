import { Module } from '@nestjs/common';

import { GroupsModule } from '../groups/groups.module';
import { GroupTimersModule } from '../groups/lifecycle/group-timers.module';
import { MessagesModule } from '../messages/messages.module';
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
 * models come from `NearbyVisibilityModule`, which owns who-can-see-whom. An accept also publishes
 * through the group events port and system messages, and arms the hostless timer of a new group
 * (none of these modules imports `RequestsModule`, so there is no cycle).
 */
@Module({
  imports: [
    NearbyVisibilityModule,
    OnboardingGateModule,
    RealtimeModule,
    NotificationsModule,
    GroupsModule,
    MessagesModule,
    GroupTimersModule,
  ],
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
