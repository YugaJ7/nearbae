import { Module } from '@nestjs/common';

import { DevicesModule } from '../devices/devices.module';
import { UsersModule } from '../users/users.module';
import { FcmPushSender, PUSH_SENDER } from './push-sender';

/** Push notification dispatch (`PUSH_SENDER`). */
@Module({
  imports: [DevicesModule, UsersModule],
  providers: [{ provide: PUSH_SENDER, useClass: FcmPushSender }],
  exports: [PUSH_SENDER],
})
export class NotificationsModule {}
