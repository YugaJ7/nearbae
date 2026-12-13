import { Body, Controller, HttpCode, HttpStatus, Post } from '@nestjs/common';
import { ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CheckRevoked, CurrentIdentity } from '../auth/auth.decorators';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { MeDto } from '../users/me.dto';
import { LegalAcceptanceRequestDto } from './legal.dto';
import { LegalService } from './legal.service';

/** Records the signed-in user's legal acceptance and 18+ confirmation. */
@ApiTags('me', 'legal')
@Controller('me')
export class LegalAcceptanceController {
  constructor(private readonly legal: LegalService) {}

  @Post('legal-acceptance')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    operationId: 'acceptLegal',
    summary: 'Record terms/privacy acceptance and 18+ confirmation',
  })
  @ApiOkResponse({ type: MeDto })
  async acceptLegal(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Body() body: LegalAcceptanceRequestDto,
  ): Promise<MeDto> {
    return this.legal.accept(identity, body);
  }
}
