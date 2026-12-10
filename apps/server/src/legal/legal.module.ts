import { Module } from '@nestjs/common';

import { AppConfigModule } from '../app-config/app-config.module';
import { UsersModule } from '../users/users.module';
import { LegalAcceptanceController } from './legal-acceptance.controller';
import { LegalController } from './legal.controller';
import { LegalService } from './legal.service';

@Module({
  imports: [UsersModule, AppConfigModule],
  controllers: [LegalController, LegalAcceptanceController],
  providers: [LegalService],
})
export class LegalModule {}
