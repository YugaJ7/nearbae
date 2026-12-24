import { Module } from '@nestjs/common';

import { GroupsModule } from '../groups/groups.module';
import { NotificationsModule } from '../notifications/notifications.module';
import { MessageRateLimiter } from './message-rate-limiter';
import { MessagesController } from './messages.controller';
import { MessagesService } from './messages.service';
import { SystemMessages } from './system-messages';

/** Group chat messages (Phase 6, ADR 0034). */
@Module({
  imports: [GroupsModule, NotificationsModule],
  controllers: [MessagesController],
  providers: [MessagesService, SystemMessages, MessageRateLimiter],
  exports: [SystemMessages, MessagesService],
})
export class MessagesModule {}
