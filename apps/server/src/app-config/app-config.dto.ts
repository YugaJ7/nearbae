import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export const PLATFORMS = [
  'blinkit',
  'zepto',
  'swiggy_instamart',
  'flipkart_minutes',
  'bigbasket',
  'amazon_now',
] as const;
export type Platform = (typeof PLATFORMS)[number];

const SEMVER_PATTERN = String.raw`^\d+\.\d+\.\d+$`;

/** OpenAPI `PlatformVersions`: semantic version per OS; `ios` is absent until the iOS phase. */
export class PlatformVersionsDto {
  @ApiProperty({ pattern: SEMVER_PATTERN, example: '1.0.0' })
  readonly android!: string;

  @ApiPropertyOptional({ pattern: SEMVER_PATTERN })
  readonly ios?: string;
}

/** OpenAPI `PlatformConfig`. */
export class PlatformConfigDto {
  @ApiProperty({ enum: PLATFORMS, enumName: 'Platform' })
  readonly id!: Platform;

  @ApiProperty({ description: 'Text label only — no logos.' })
  readonly label!: string;

  @ApiProperty({ type: 'integer', minimum: 0, description: 'Whole rupees.' })
  readonly freeDeliveryThresholdInr!: number;

  @ApiProperty({ type: 'integer', minimum: 0, description: 'Whole rupees.' })
  readonly smallCartFeeInr!: number;

  @ApiProperty({ description: 'Package opened by "Open app" (or its Play Store page).' })
  readonly androidPackage!: string;

  @ApiProperty()
  readonly enabled!: boolean;
}

/** OpenAPI `LegalCurrent`. */
export class LegalCurrentDto {
  @ApiProperty({ example: '1.0' })
  readonly termsVersion!: string;

  @ApiProperty({ example: '1.0' })
  readonly privacyVersion!: string;

  @ApiProperty({ format: 'uri' })
  readonly termsUrl!: string;

  @ApiProperty({ format: 'uri' })
  readonly privacyUrl!: string;

  @ApiProperty({ format: 'uri' })
  readonly deleteAccountUrl!: string;
}

/** OpenAPI `AppConfig`. */
export class AppConfigDto {
  @ApiProperty({ type: PlatformVersionsDto })
  readonly minSupportedVersion!: PlatformVersionsDto;

  @ApiProperty({ type: PlatformVersionsDto })
  readonly latestVersion!: PlatformVersionsDto;

  @ApiProperty({ type: 'object', additionalProperties: { type: 'boolean' } })
  readonly featureFlags!: Readonly<Record<string, boolean>>;

  @ApiProperty({ type: [PlatformConfigDto] })
  readonly platforms!: readonly PlatformConfigDto[];

  @ApiProperty({ type: 'integer', minimum: 0, description: 'Whole rupees.' })
  readonly defaultFeeSavedInr!: number;

  @ApiProperty({ format: 'uri' })
  readonly webBaseUrl!: string;

  @ApiProperty({ type: LegalCurrentDto })
  readonly legal!: LegalCurrentDto;
}
