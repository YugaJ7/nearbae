import { Controller, Get } from '@nestjs/common';
import { ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';

import { Public } from '../auth/auth.decorators';
import { AppConfigDto } from './app-config.dto';
import { AppConfigService } from './app-config.service';

/** `GET /v1/app/config`: no auth, IP-throttled by the global guard. */
@ApiTags('system')
@Public()
@Controller('app')
export class AppConfigController {
  constructor(private readonly appConfig: AppConfigService) {}

  @Get('config')
  @ApiOperation({ operationId: 'getAppConfig', summary: 'App configuration' })
  @ApiOkResponse({ type: AppConfigDto })
  getConfig(): AppConfigDto {
    return this.appConfig.getConfig();
  }
}
