import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { GroupsModule } from '../groups/groups.module';
import { RequestsModule } from '../requests/requests.module';
import { UsersModule } from '../users/users.module';
import { BlocksService } from './blocks.service';
import { ModerationService } from './moderation.service';
import { REPORT_MODEL, ReportSchema } from './report.schema';
import { ReportsService } from './reports.service';
import { ReturnBarService } from './return-bar.service';
import { SafetyController } from './safety.controller';

/** Blocks, reports and automatic hiding from nearby (Phase 9, ADR 0036). */
@Module({
  imports: [
    // GroupsModule re-exports the user, intent, request, block, message and history models.
    GroupsModule,
    RequestsModule,
    UsersModule,
    MongooseModule.forFeature([{ name: REPORT_MODEL, schema: ReportSchema }]),
  ],
  controllers: [SafetyController],
  providers: [BlocksService, ReportsService, ModerationService, ReturnBarService],
  exports: [BlocksService, ReportsService, ModerationService, ReturnBarService, MongooseModule],
})
export class SafetyModule {}
