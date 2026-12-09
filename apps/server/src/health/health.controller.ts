import { Controller, Get, HttpStatus } from '@nestjs/common';
import { InjectConnection } from '@nestjs/mongoose';
import { ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { SkipThrottle } from '@nestjs/throttler';
import { ConnectionStates, type Connection } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { Public } from '../auth/auth.decorators';
import { readAppVersion } from './app-version';
import { HealthDto } from './health.dto';
import { ShutdownState } from './shutdown-state';

/** Liveness probe for Render and the external pinger. No auth, no DB query, not throttled. */
@ApiTags('system')
@Public()
@SkipThrottle()
@Controller('health')
export class HealthController {
  private readonly version = readAppVersion();

  constructor(
    @InjectConnection() private readonly connection: Connection,
    private readonly shutdown: ShutdownState,
  ) {}

  @Get()
  @ApiOperation({ operationId: 'getHealth', summary: 'Liveness probe' })
  @ApiOkResponse({ type: HealthDto })
  getHealth(): HealthDto {
    if (this.shutdown.isShuttingDown) {
      throw new AppException(
        'SERVICE_UNAVAILABLE',
        'Shutting down',
        HttpStatus.SERVICE_UNAVAILABLE,
      );
    }
    return {
      status: 'ok',
      version: this.version,
      uptimeS: Math.floor(process.uptime()),
      db: this.connection.readyState === ConnectionStates.connected ? 'up' : 'down',
    };
  }
}
