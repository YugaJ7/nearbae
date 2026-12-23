import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { MESSAGE_MODEL, MessageSchema } from '../messages/message.schema';
import { NearbyVisibilityModule } from '../nearby/visibility/nearby-visibility.module';
import { NotificationsModule } from '../notifications/notifications.module';
import { ORDER_HISTORY_MODEL, OrderHistorySchema } from '../orders/order-history.schema';
import { RATING_PROMPT_MODEL, RatingPromptSchema } from '../ratings/rating-prompt.schema';
import { RATING_MODEL, RatingSchema } from '../ratings/rating.schema';
import { RealtimeModule } from '../realtime/realtime.module';
import { OnboardingGateModule } from '../users/onboarding-gate.module';
import { GroupCloser } from './close/group-closer';
import { GroupEventsAdapter } from './events/group-events.adapter';
import { GROUP_EVENTS } from './events/group-events.port';
import { GroupMutator } from './group-mutator';
import { GroupsController } from './groups.controller';
import { GroupsService } from './groups.service';

/**
 * Group core (Claude-owned, ADR 0032, 0034): snapshot read, version-guarded writes, the close
 * procedure and the events port. Feature modules (actions, lifecycle, messages, orders, ratings)
 * import this module.
 */
@Module({
  imports: [
    NearbyVisibilityModule,
    OnboardingGateModule,
    RealtimeModule,
    NotificationsModule,
    MongooseModule.forFeature([
      { name: MESSAGE_MODEL, schema: MessageSchema },
      { name: ORDER_HISTORY_MODEL, schema: OrderHistorySchema },
      { name: RATING_PROMPT_MODEL, schema: RatingPromptSchema },
      { name: RATING_MODEL, schema: RatingSchema },
    ]),
  ],
  controllers: [GroupsController],
  providers: [
    GroupsService,
    GroupMutator,
    GroupCloser,
    GroupEventsAdapter,
    { provide: GROUP_EVENTS, useExisting: GroupEventsAdapter },
  ],
  exports: [
    GroupsService,
    GroupMutator,
    GroupCloser,
    GROUP_EVENTS,
    NearbyVisibilityModule,
    OnboardingGateModule,
    RealtimeModule,
    NotificationsModule,
    MongooseModule,
  ],
})
export class GroupsModule {}
