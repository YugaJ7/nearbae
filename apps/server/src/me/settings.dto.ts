import { ApiProperty } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsBoolean, IsIn, IsObject, ValidateNested } from 'class-validator';

import { THEME_PREFERENCES, type ThemePreference } from '../users/user.constants';

/** OpenAPI `NotificationSettings` request body for `PUT /v1/me/settings`. */
export class NotificationSettingsRequestDto {
  @ApiProperty()
  @IsBoolean()
  readonly nearby_orders!: boolean;

  @ApiProperty()
  @IsBoolean()
  readonly requests!: boolean;

  @ApiProperty()
  @IsBoolean()
  readonly order_updates!: boolean;

  @ApiProperty()
  @IsBoolean()
  readonly order_runs!: boolean;

  @ApiProperty()
  @IsBoolean()
  readonly messages!: boolean;
}

/** OpenAPI `UserSettings` request body for `PUT /v1/me/settings`. */
export class ReplaceSettingsRequestDto {
  @ApiProperty({ type: NotificationSettingsRequestDto })
  @IsObject()
  @ValidateNested()
  @Type(() => NotificationSettingsRequestDto)
  readonly notifications!: NotificationSettingsRequestDto;

  @ApiProperty()
  @IsBoolean()
  readonly womenOnlyRadar!: boolean;

  @ApiProperty()
  @IsBoolean()
  readonly verifiedOnly!: boolean;

  @ApiProperty({ enum: THEME_PREFERENCES, enumName: 'ThemePreference' })
  @IsIn(THEME_PREFERENCES)
  readonly theme!: ThemePreference;
}
