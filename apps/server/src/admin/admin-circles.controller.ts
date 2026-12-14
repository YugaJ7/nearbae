import { Body, Controller, Param, Patch, UseGuards } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';

import { CheckRevoked } from '../auth/auth.decorators';
import type { CircleDetailDto } from '../circles/circles.dto';
import { CirclesService } from '../circles/circles.service';
import { AdminCircleUpdateDto } from './admin-circles.dto';
import { AdminGuard } from './admin.guard';

@ApiTags('admin')
@Controller('admin/circles')
@UseGuards(AdminGuard)
@CheckRevoked()
export class AdminCirclesController {
  constructor(private readonly circles: CirclesService) {}

  @Patch(':circleId')
  @ApiOperation({
    operationId: 'adminUpdateCircle',
    summary: "Set a circle's verified email domains",
  })
  update(
    @Param('circleId') circleId: string,
    @Body() dto: AdminCircleUpdateDto,
  ): Promise<CircleDetailDto> {
    return this.circles.setEmailDomains(circleId, dto.emailDomains);
  }
}
