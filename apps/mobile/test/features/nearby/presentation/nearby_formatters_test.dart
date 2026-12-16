import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae/l10n/gen/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();

  group('nearby formatters', () {
    test('distance texts use the server distance only', () {
      expect(formatApproxDistance(l10n, 150), l10n.nearby_distance_approx(150));
      expect(formatRadarDistance(l10n, 35), l10n.nearby_distance_away(35));
    });

    test('range texts use the radius in metres', () {
      expect(
        formatRangeWithin(l10n, RadiusM.m200),
        l10n.nearby_range_within(200),
      );
      expect(formatRangeStep(l10n, RadiusM.m500), l10n.nearby_range_step(500));
    });

    test('time left shows minutes, or less-than-a-minute under 60 s', () {
      expect(
        formatTimeLeft(l10n, const Duration(seconds: 59)),
        l10n.nearby_time_left_less_than_minute,
      );
      expect(
        formatTimeLeft(l10n, const Duration(minutes: 12, seconds: 30)),
        l10n.nearby_time_left_minutes(12),
      );
    });

    test('amount and free-delivery gap', () {
      expect(formatAmountInr(l10n, 34), l10n.nearby_amount_inr(34));
      expect(formatFreeDeliveryGap(l10n, null), isNull);
      expect(formatFreeDeliveryGap(l10n, 0), isNull);
      expect(
        formatFreeDeliveryGap(l10n, 45),
        l10n.nearby_free_delivery_gap(45),
      );
    });

    test('retry-after shows seconds below a minute and rounds minutes up', () {
      expect(
        formatRetryAfter(l10n, 40),
        l10n.intent_sheet_throttled_seconds(40),
      );
      expect(
        formatRetryAfter(l10n, 60),
        l10n.intent_sheet_throttled_minutes(1),
      );
      expect(
        formatRetryAfter(l10n, 61),
        l10n.intent_sheet_throttled_minutes(2),
      );
    });

    test('avatar initial is the uppercased first letter or ?', () {
      expect(formatAvatarInitial('  neha '), 'N');
      expect(formatAvatarInitial('   '), '?');
    });

    test('every platform has a name', () {
      for (final platform in DeliveryPlatform.values) {
        expect(formatPlatformName(l10n, platform), isNotEmpty);
      }
    });
  });
}
