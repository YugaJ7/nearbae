import type { PlatformConfigDto, PlatformVersionsDto } from './app-config.dto';

/**
 * Static Phase 1 app configuration. data-model.md §2.16 moves this into the seeded `appConfig`
 * document later; until then these constants are the single source.
 */
// 0.x pre-releases until 1.0.0 (ADR 0027); raise only to force an update.
export const MIN_SUPPORTED_VERSION: PlatformVersionsDto = { android: '0.0.1' };
export const LATEST_VERSION: PlatformVersionsDto = { android: '0.0.1' };

export const FEATURE_FLAGS: Readonly<Record<string, boolean>> = {};

export const TERMS_VERSION = '1.0';
export const PRIVACY_VERSION = '1.0';

/**
 * Text labels only (SPEC §1, no logos). Free-delivery thresholds and fees are NOT configured here:
 * they vary, so the user enters them on the intent (ADR 0026).
 * TODO(human): confirm the Android package names before Phase 4 ("Open app").
 */
export const PLATFORM_LABELS: readonly Pick<
  PlatformConfigDto,
  'id' | 'label' | 'androidPackage'
>[] = [
  { id: 'blinkit', label: 'Blinkit', androidPackage: 'com.grofers.customerapp' },
  { id: 'zepto', label: 'Zepto', androidPackage: 'com.zeptoconsumerapp' },
  { id: 'swiggy_instamart', label: 'Swiggy Instamart', androidPackage: 'in.swiggy.android' },
  { id: 'flipkart_minutes', label: 'Flipkart Minutes', androidPackage: 'com.flipkart.android' },
  { id: 'bigbasket', label: 'BigBasket', androidPackage: 'com.bigbasket.mobileapp' },
  { id: 'amazon_now', label: 'Amazon Now', androidPackage: 'in.amazon.mShop.android.shopping' },
];

export const PLATFORM_CONFIGS: readonly PlatformConfigDto[] = PLATFORM_LABELS.map((platform) => ({
  ...platform,
  enabled: true,
}));
