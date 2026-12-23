import { Body, Controller, HttpCode, HttpStatus, Post } from '@nestjs/common';
import { ApiNoContentResponse, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CheckRevoked, CurrentIdentity } from '../auth/auth.decorators';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { RegisterDeviceRequestDto, UnregisterDeviceRequestDto } from './devices.dto';
import { DevicesService } from './devices.service';

/** Registers and unregisters the signed-in caller's FCM device tokens (`/v1/me/devices`). */
@ApiTags('me')
@Controller('me/devices')
export class DevicesController {
  constructor(private readonly devices: DevicesService) {}

  @Post()
  @CheckRevoked()
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({
    operationId: 'registerDevice',
    summary: 'Register or refresh an FCM token',
  })
  @ApiNoContentResponse({ description: 'Registered.' })
  async registerDevice(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Body() body: RegisterDeviceRequestDto,
  ): Promise<void> {
    await this.devices.register(identity, body);
  }

  @Post('unregister')
  @CheckRevoked()
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({
    operationId: 'unregisterDevice',
    summary: 'Unregister an FCM token (sign-out)',
  })
  @ApiNoContentResponse({ description: 'Removed (also when it did not exist).' })
  async unregisterDevice(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Body() body: UnregisterDeviceRequestDto,
  ): Promise<void> {
    await this.devices.unregister(identity, body);
  }
}
