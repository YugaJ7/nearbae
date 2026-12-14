import { CirclesModule } from '../circles/circles.module';
import { Module } from '@nestjs/common';

import { AppConfigModule } from '../app-config/app-config.module';
import { UsersModule } from '../users/users.module';
import { MeController } from './me.controller';
import { MeService } from './me.service';

/** `GET` / `PATCH /v1/me`: the caller's private profile. */
@Module({
  imports: [UsersModule, AppConfigModule, CirclesModule],
  controllers: [MeController],
  providers: [MeService],
})
export class MeModule {}
