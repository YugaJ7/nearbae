import { ApiProperty } from '@nestjs/swagger';
import { IsIn, IsString, Matches, MaxLength, MinLength } from 'class-validator';

import {
  APP_VERSION_PATTERN,
  DEVICE_PLATFORMS,
  DEVICE_TOKEN_MAX_LENGTH,
  type DevicePlatform,
} from './device.schema';

/** OpenAPI `DeviceRegistration` request body for `POST /v1/me/devices`. */
export class RegisterDeviceRequestDto {
  @ApiProperty({ minLength: 1, maxLength: DEVICE_TOKEN_MAX_LENGTH })
  @IsString()
  @MinLength(1)
  @MaxLength(DEVICE_TOKEN_MAX_LENGTH)
  readonly token!: string;

  @ApiProperty({ enum: DEVICE_PLATFORMS, enumName: 'DevicePlatform' })
  @IsIn(DEVICE_PLATFORMS)
  readonly platform!: DevicePlatform;

  @ApiProperty({ example: '1.0.0', pattern: APP_VERSION_PATTERN.source })
  @IsString()
  @Matches(APP_VERSION_PATTERN)
  readonly appVersion!: string;
}

/** OpenAPI `DeviceUnregistration` request body for `POST /v1/me/devices/unregister`. */
export class UnregisterDeviceRequestDto {
  @ApiProperty({ minLength: 1, maxLength: DEVICE_TOKEN_MAX_LENGTH })
  @IsString()
  @MinLength(1)
  @MaxLength(DEVICE_TOKEN_MAX_LENGTH)
  readonly token!: string;
}
