import { Controller, Get } from '@nestjs/common';
import { ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';

import { LegalCurrentDto } from '../app-config/app-config.dto';
import { AllowOutdatedApp, Public } from '../auth/auth.decorators';
import { LegalService } from './legal.service';

/** Public endpoint exposing the current Terms & Conditions and Privacy Policy versions/URLs. */
@ApiTags('legal')
@Controller('legal')
export class LegalController {
  constructor(private readonly legal: LegalService) {}

  @Get('current')
  @Public()
  @AllowOutdatedApp()
  @ApiOperation({ operationId: 'getCurrentLegal', summary: 'Current terms and privacy versions' })
  @ApiOkResponse({ type: LegalCurrentDto })
  getCurrent(): LegalCurrentDto {
    return this.legal.getCurrent();
  }
}
