import { Body, Controller, Delete, HttpCode, HttpStatus, Post, UseGuards } from '@nestjs/common';
import { ApiCreatedResponse, ApiNoContentResponse, ApiOperation, ApiTags } from '@nestjs/swagger';

import { AdminGuard } from '../admin/admin.guard';
import { CheckRevoked } from '../auth/auth.decorators';
import { DevSeedRequestDto, DevSeedResponseDto } from './dev-seed.dto';
import { DevSeedService } from './dev-seed.service';

/** Development-only seed routes (`/v1/dev/seed`), mounted only when `ENABLE_DEV_ROUTES=true`. */
@ApiTags('dev')
@Controller('dev/seed')
@UseGuards(AdminGuard)
@CheckRevoked()
export class DevSeedController {
  constructor(private readonly devSeed: DevSeedService) {}

  @Post()
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({
    operationId: 'devSeed',
    summary: 'Seed fake users and live intents around a point',
  })
  @ApiCreatedResponse({ type: DevSeedResponseDto })
  seed(@Body() dto: DevSeedRequestDto): Promise<DevSeedResponseDto> {
    return this.devSeed.seed(dto);
  }

  @Delete()
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({
    operationId: 'devSeedClear',
    summary: 'Remove every seed user and their intents',
  })
  @ApiNoContentResponse({ description: 'Seed data removed.' })
  clear(): Promise<void> {
    return this.devSeed.clear();
  }
}
