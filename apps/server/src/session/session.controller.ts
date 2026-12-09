import { Controller, HttpStatus, Post, Res } from '@nestjs/common';
import { ApiCreatedResponse, ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import type { Response } from 'express';

import { CheckRevoked, CurrentIdentity } from '../auth/auth.decorators';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { SessionResponseDto } from './session.dto';
import { SessionService } from './session.service';

/** Session bootstrap. Checks revocation so a signed-out or disabled account cannot start one. */
@ApiTags('auth')
@Controller('auth')
export class SessionController {
  constructor(private readonly sessions: SessionService) {}

  @Post('session')
  @CheckRevoked()
  @ApiOperation({ operationId: 'createSession', summary: 'Start a session' })
  @ApiOkResponse({ type: SessionResponseDto, description: 'Existing user.' })
  @ApiCreatedResponse({ type: SessionResponseDto, description: 'New user created.' })
  async createSession(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Res({ passthrough: true }) response: Response,
  ): Promise<SessionResponseDto> {
    const session = await this.sessions.start(identity);
    response.status(session.isNewUser ? HttpStatus.CREATED : HttpStatus.OK);
    return session;
  }
}
