import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { DevicesModule } from '../devices/devices.module';
import { RealtimeModule } from '../realtime/realtime.module';
import { OnboardingGateModule } from '../users/onboarding-gate.module';
import { UsersModule } from '../users/users.module';
import { InboxController } from './inbox.controller';
import { InboxService } from './inbox.service';
import { NOTIFICATION_MODEL, NotificationSchema } from './notification.schema';
import { FcmPushSender, PUSH_SENDER } from './push-sender';

/** Push dispatch (`PUSH_SENDER`) and the inbox that mirrors every push. */
@Module({
  imports: [
    DevicesModule,
    UsersModule,
    OnboardingGateModule,
    RealtimeModule,
    MongooseModule.forFeature([{ name: NOTIFICATION_MODEL, schema: NotificationSchema }]),
  ],
  controllers: [InboxController],
  providers: [InboxService, { provide: PUSH_SENDER, useClass: FcmPushSender }],
  exports: [PUSH_SENDER, InboxService, MongooseModule],
})
export class NotificationsModule {}
