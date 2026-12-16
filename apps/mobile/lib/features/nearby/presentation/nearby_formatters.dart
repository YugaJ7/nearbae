import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/intent/domain/intent.dart';

/// Formats an approximate distance in metres as `~N m` from server [distanceM].
String formatApproxDistance(AppLocalizations l10n, int distanceM) =>
    l10n.nearby_distance_approx(distanceM);

/// Formats a radar blip distance label in metres as `~N m away`.
String formatRadarDistance(AppLocalizations l10n, int distanceM) =>
    l10n.nearby_distance_away(distanceM);

/// Formats the current search range badge as `Within N m`.
String formatRangeWithin(AppLocalizations l10n, RadiusM radiusM) =>
    l10n.nearby_range_within(radiusM.metres);

/// Formats a single distance chip label as `N m`.
String formatRangeStep(AppLocalizations l10n, RadiusM radiusM) =>
    l10n.nearby_range_step(radiusM.metres);

/// Formats remaining live-intent duration for the strip.
String formatTimeLeft(AppLocalizations l10n, Duration timeLeft) {
  final minutes = timeLeft.inMinutes;
  if (minutes < 1) {
    return l10n.nearby_time_left_less_than_minute;
  }
  return l10n.nearby_time_left_minutes(minutes);
}

/// Formats an integer rupee amount as `₹N`.
String formatAmountInr(AppLocalizations l10n, int amountInr) =>
    l10n.nearby_amount_inr(amountInr);

/// Formats an optional free-delivery gap as `₹N to go` when positive.
String? formatFreeDeliveryGap(AppLocalizations l10n, int? gapInr) {
  if (gapInr == null || gapInr <= 0) return null;
  return l10n.nearby_free_delivery_gap(gapInr);
}

/// Formats a rate-limit retry delay as seconds or rounded-up minutes.
String formatRetryAfter(AppLocalizations l10n, int retryAfterS) {
  if (retryAfterS >= 60) {
    return l10n.intent_sheet_throttled_minutes((retryAfterS / 60).ceil());
  }
  return l10n.intent_sheet_throttled_seconds(retryAfterS);
}

/// Extracts the uppercase avatar initial for a display name, or `?` if blank.
String formatAvatarInitial(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';
  return String.fromCharCode(trimmed.runes.first).toUpperCase();
}

/// Returns the localized display name for [platform].
String formatPlatformName(AppLocalizations l10n, DeliveryPlatform platform) {
  return switch (platform) {
    DeliveryPlatform.blinkit => l10n.intent_sheet_platform_blinkit,
    DeliveryPlatform.zepto => l10n.intent_sheet_platform_zepto,
    DeliveryPlatform.swiggyInstamart => l10n.intent_sheet_platform_instamart,
    DeliveryPlatform.flipkartMinutes =>
      l10n.intent_sheet_platform_flipkart_minutes,
    DeliveryPlatform.bigbasket => l10n.intent_sheet_platform_bigbasket,
    DeliveryPlatform.amazonNow => l10n.intent_sheet_platform_amazon_now,
  };
}
