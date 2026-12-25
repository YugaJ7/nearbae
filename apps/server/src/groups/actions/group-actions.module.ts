import { Module } from '@nestjs/common';

import { MessagesModule } from '../../messages/messages.module';
import { GroupsModule } from '../groups.module';
import { GroupTimersModule } from '../lifecycle/group-timers.module';
import { GroupActionMessages } from './group-action-messages';
import { GroupActionsController } from './group-actions.controller';
import { GroupActionsService } from './group-actions.service';

/**
 * Group actions: host, meeting point, items, payments, unavailable, order placed, received (Phase 6,
 * ADR 0034). `MessagesModule` posts the system messages; `GroupTimersModule` holds the single
 * `GroupTimers` (disarmed on become host, armed on order placed).
 */
@Module({
  imports: [GroupsModule, MessagesModule, GroupTimersModule],
  controllers: [GroupActionsController],
  providers: [GroupActionsService, GroupActionMessages],
  exports: [GroupActionsService],
})
export class GroupActionsModule {}
