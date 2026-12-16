import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  Patch,
  Post,
  Res,
} from '@nestjs/common';
import {
  ApiCreatedResponse,
  ApiNoContentResponse,
  ApiOkResponse,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';
import type { Response } from 'express';

import { CheckRevoked, CurrentIdentity } from '../auth/auth.decorators';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { OnboardingGate } from '../users/onboarding-gate';
import { IntentCreateRequestDto, IntentDto, IntentUpdateRequestDto } from './intents.dto';
import { IntentsService } from './intents.service';

/** Endpoints for posting, reading, updating, renewing, and stopping live intents. */
@ApiTags('intents')
@Controller('intents')
export class IntentsController {
  constructor(
    private readonly intents: IntentsService,
    private readonly gate: OnboardingGate,
  ) {}

  @Post()
  @CheckRevoked()
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({ operationId: 'createIntent', summary: 'Post my live intent (30 minutes)' })
  @ApiCreatedResponse({ type: IntentDto })
  async createIntent(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Body() body: IntentCreateRequestDto,
  ): Promise<IntentDto> {
    const user = await this.gate.requireOnboardedUser(identity);
    return this.intents.create(user, body);
  }

  @Get('me')
  @ApiOperation({ operationId: 'getMyIntent', summary: 'My current live intent' })
  @ApiOkResponse({ type: IntentDto })
  @ApiNoContentResponse({ description: 'No active intent.' })
  async getMyIntent(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Res({ passthrough: true }) res: Response,
  ): Promise<IntentDto | undefined> {
    const user = await this.gate.requireActiveUser(identity);
    const intent = await this.intents.getMine(user);
    if (intent === null) {
      res.status(HttpStatus.NO_CONTENT);
      return undefined;
    }
    return intent;
  }

  @Patch(':intentId')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ operationId: 'updateIntent', summary: 'Edit my live intent' })
  @ApiOkResponse({ type: IntentDto })
  async updateIntent(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('intentId') intentId: string,
    @Body() body: IntentUpdateRequestDto,
  ): Promise<IntentDto> {
    const user = await this.gate.requireOnboardedUser(identity);
    return this.intents.update(user, intentId, body);
  }

  @Delete(':intentId')
  @CheckRevoked()
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ operationId: 'stopIntent', summary: 'Stop searching' })
  @ApiNoContentResponse({ description: 'Stopped.' })
  async stopIntent(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('intentId') intentId: string,
  ): Promise<void> {
    const user = await this.gate.requireActiveUser(identity);
    await this.intents.stop(user, intentId);
  }

  @Post(':intentId/renew')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ operationId: 'renewIntent', summary: 'Extend my intent by 30 minutes' })
  @ApiOkResponse({ type: IntentDto })
  async renewIntent(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('intentId') intentId: string,
  ): Promise<IntentDto> {
    const user = await this.gate.requireOnboardedUser(identity);
    return this.intents.renew(user, intentId);
  }
}
