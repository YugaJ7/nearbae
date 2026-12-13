import { Body, Controller, Get, HttpCode, HttpStatus, Patch, Put } from '@nestjs/common';
import { ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CheckRevoked, CurrentIdentity } from '../auth/auth.decorators';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { MeDto, UserSettingsDto } from '../users/me.dto';
import { MeService } from './me.service';
import { ReplaceSettingsRequestDto } from './settings.dto';
import { UpdateMeRequestDto } from './update-me.dto';

/** Exposes the signed-in caller's private profile (`GET` / `PATCH /v1/me`). */
@ApiTags('me')
@Controller('me')
export class MeController {
  constructor(private readonly me: MeService) {}

  @Get()
  @ApiOperation({
    operationId: 'getMe',
    summary: 'My profile, stats and settings',
  })
  @ApiOkResponse({ type: MeDto })
  async getMe(@CurrentIdentity() identity: VerifiedIdentity): Promise<MeDto> {
    return this.me.get(identity);
  }

  @Patch()
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    operationId: 'updateMe',
    summary: 'Update name, avatar, gender or UPI ID',
  })
  @ApiOkResponse({ type: MeDto })
  async updateMe(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Body() body: UpdateMeRequestDto,
  ): Promise<MeDto> {
    return this.me.update(identity, body);
  }

  @Put('settings')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    operationId: 'replaceSettings',
    summary: 'Replace notification, privacy and theme settings',
  })
  @ApiOkResponse({ type: UserSettingsDto })
  async replaceSettings(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Body() body: ReplaceSettingsRequestDto,
  ): Promise<UserSettingsDto> {
    return this.me.replaceSettings(identity, body);
  }
}
