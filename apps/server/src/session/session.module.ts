import { CirclesModule } from '../circles/circles.module';
import { Module } from '@nestjs/common';

import { AppConfigModule } from '../app-config/app-config.module';
import { UsersModule } from '../users/users.module';
import { SessionController } from './session.controller';
import { SessionService } from './session.service';

@Module({
  imports: [UsersModule, AppConfigModule, CirclesModule],
  controllers: [SessionController],
  providers: [SessionService],
})
export class SessionModule {}
