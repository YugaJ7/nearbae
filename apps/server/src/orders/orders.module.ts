import { Module } from '@nestjs/common';

import { GroupsModule } from '../groups/groups.module';
import { OrdersController } from './orders.controller';
import { OrdersService } from './orders.service';

/** Order history (`GET /v1/me/orders`) (Phase 6, ADR 0034 #5). */
@Module({
  imports: [GroupsModule],
  controllers: [OrdersController],
  providers: [OrdersService],
})
export class OrdersModule {}
