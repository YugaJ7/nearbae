import type { PlatformConfigDto, PlatformVersionsDto } from './app-config.dto';

/**
 * Static Phase 1 app configuration. data-model.md §2.16 moves this into the seeded `appConfig`
 * document later; until then these constants are the single source.
 */
export const MIN_SUPPORTED_VERSION: PlatformVersionsDto = { android: '1.0.0' };
export const LATEST_VERSION: PlatformVersionsDto = { android: '1.0.0' };

export const FEATURE_FLAGS: Readonly<Record<string, boolean>> = {};

export const TERMS_VERSION = '1.0';
export const PRIVACY_VERSION = '1.0';

/**
 * Text labels only (SPEC §1, no logos). Blinkit's numbers come from the OpenAPI example.
 * PLACEHOLDER: the other platforms' free-delivery thresholds and small-cart fees reuse those
 * numbers until the human confirms real values (record them in an ADR / the appConfig seed).
 */
const PLACEHOLDER_THRESHOLD_INR = 199;
const PLACEHOLDER_SMALL_CART_FEE_INR = 30;

const PLATFORM_LABELS: readonly Pick<PlatformConfigDto, 'id' | 'label' | 'androidPackage'>[] = [
  { id: 'blinkit', label: 'Blinkit', androidPackage: 'com.grofers.customerapp' },
  { id: 'zepto', label: 'Zepto', androidPackage: 'com.zeptoconsumerapp' },
  { id: 'swiggy_instamart', label: 'Swiggy Instamart', androidPackage: 'in.swiggy.android' },
  { id: 'flipkart_minutes', label: 'Flipkart Minutes', androidPackage: 'com.flipkart.android' },
  { id: 'bigbasket', label: 'BigBasket', androidPackage: 'com.bigbasket.mobileapp' },
  { id: 'amazon_now', label: 'Amazon Now', androidPackage: 'in.amazon.mShop.android.shopping' },
];

export const PLATFORM_CONFIGS: readonly PlatformConfigDto[] = PLATFORM_LABELS.map((platform) => ({
  ...platform,
  freeDeliveryThresholdInr: PLACEHOLDER_THRESHOLD_INR,
  smallCartFeeInr: PLACEHOLDER_SMALL_CART_FEE_INR,
  enabled: true,
}));
