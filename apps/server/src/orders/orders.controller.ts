import { Controller, Get, Query } from '@nestjs/common';
import { ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentIdentity } from '../auth/auth.decorators';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { OnboardingGate } from '../users/onboarding-gate';
import { ListMyOrdersQueryDto, OrderHistoryPageDto } from './orders.mapper';
import { OrdersService } from './orders.service';

/** REST endpoints for the caller's completed order history (`/v1/me/orders`). */
@ApiTags('me')
@Controller('me/orders')
export class OrdersController {
  constructor(
    private readonly ordersService: OrdersService,
    private readonly gate: OnboardingGate,
  ) {}

  @Get()
  @ApiOperation({ operationId: 'listMyOrders', summary: 'Order history' })
  @ApiOkResponse({ type: OrderHistoryPageDto })
  async listMyOrders(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Query() query: ListMyOrdersQueryDto,
  ): Promise<OrderHistoryPageDto> {
    const user = await this.gate.requireActiveUser(identity);
    return this.ordersService.listForUser(user, query.before, query.limit);
  }
}
