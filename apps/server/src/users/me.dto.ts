import { ApiProperty } from '@nestjs/swagger';

import {
  AVATAR_TYPES,
  AVATAR_VALUE_MAX_LENGTH,
  GENDERS,
  NAME_MAX_LENGTH,
  THEME_PREFERENCES,
  UPI_ID_MAX_LENGTH,
  USER_STATUSES,
  type AvatarType,
  type Gender,
  type ThemePreference,
  type UserStatus,
} from './user.constants';

const OBJECT_ID_PATTERN = '^[a-f0-9]{24}$';

/** OpenAPI `Avatar`. */
export class AvatarDto {
  @ApiProperty({ enum: AVATAR_TYPES, enumName: 'AvatarType' })
  readonly type!: AvatarType;

  @ApiProperty({ maxLength: AVATAR_VALUE_MAX_LENGTH, example: 'blue' })
  readonly value!: string;
}

/** OpenAPI `UserStats`. */
export class UserStatsDto {
  @ApiProperty({ minimum: 0 }) readonly ratingUp!: number;
  @ApiProperty({ minimum: 0 }) readonly ratingDown!: number;
  @ApiProperty({ minimum: 0 }) readonly ordersPooled!: number;
  @ApiProperty({ minimum: 0 }) readonly feesSavedInr!: number;
}

/** OpenAPI `NotificationSettings`. */
export class NotificationSettingsDto {
  @ApiProperty() readonly nearby_orders!: boolean;
  @ApiProperty() readonly requests!: boolean;
  @ApiProperty() readonly order_updates!: boolean;
  @ApiProperty() readonly order_runs!: boolean;
  @ApiProperty() readonly messages!: boolean;
}

/** OpenAPI `UserSettings`. */
export class UserSettingsDto {
  @ApiProperty({ type: NotificationSettingsDto })
  readonly notifications!: NotificationSettingsDto;

  @ApiProperty() readonly womenOnlyRadar!: boolean;
  @ApiProperty() readonly verifiedOnly!: boolean;

  @ApiProperty({ enum: THEME_PREFERENCES, enumName: 'ThemePreference' })
  readonly theme!: ThemePreference;
}

/** OpenAPI `LegalState`. */
export class LegalStateDto {
  @ApiProperty() readonly termsVersion!: string;
  @ApiProperty() readonly privacyVersion!: string;
  @ApiProperty({ format: 'date-time' }) readonly acceptedAt!: string;
  @ApiProperty({ format: 'date-time' }) readonly ageConfirmedAt!: string;
}

/** OpenAPI `Me`: the caller's private profile, the only schema holding their own email. */
export class MeDto {
  @ApiProperty({ pattern: OBJECT_ID_PATTERN }) readonly id!: string;
  @ApiProperty({ format: 'email' }) readonly email!: string;
  @ApiProperty() readonly emailDomain!: string;

  @ApiProperty({ type: String, nullable: true, maxLength: NAME_MAX_LENGTH })
  readonly name!: string | null;

  @ApiProperty({ enum: GENDERS, enumName: 'Gender', nullable: true })
  readonly gender!: Gender | null;

  @ApiProperty({ type: AvatarDto }) readonly avatar!: AvatarDto;

  @ApiProperty({ type: String, nullable: true, maxLength: UPI_ID_MAX_LENGTH })
  readonly upiId!: string | null;

  @ApiProperty({ type: UserStatsDto }) readonly stats!: UserStatsDto;
  @ApiProperty({ type: UserSettingsDto }) readonly settings!: UserSettingsDto;

  @ApiProperty({ type: LegalStateDto, nullable: true })
  readonly legal!: LegalStateDto | null;

  @ApiProperty({ enum: USER_STATUSES, enumName: 'UserStatus' })
  readonly status!: UserStatus;

  @ApiProperty({ description: 'Verified member of at least one circle.' })
  readonly verified!: boolean;

  @ApiProperty({ type: String, nullable: true, pattern: OBJECT_ID_PATTERN })
  readonly activeGroupId!: string | null;

  @ApiProperty({ type: String, nullable: true, pattern: OBJECT_ID_PATTERN })
  readonly activeIntentId!: string | null;

  @ApiProperty({ format: 'date-time' }) readonly createdAt!: string;
}

/** OpenAPI `OnboardingFlags`. */
export class OnboardingFlagsDto {
  @ApiProperty({ description: 'True when (re-)acceptance of terms/privacy + 18+ is needed.' })
  readonly legal!: boolean;

  @ApiProperty({ description: 'True when name/gender are missing.' })
  readonly profile!: boolean;

  @ApiProperty({ description: 'True when the user has no verified circle.' })
  readonly circle!: boolean;
}
