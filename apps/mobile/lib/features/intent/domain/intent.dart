// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';

part 'intent.freezed.dart';

/// Whether the poster needs an item or is already ordering.
enum IntentMode { needItem, ordering }

/// Supported quick-commerce delivery platforms.
enum DeliveryPlatform {
  blinkit,
  zepto,
  swiggyInstamart,
  flipkartMinutes,
  bigbasket,
  amazonNow,
}

/// Lifecycle state of an intent.
enum IntentStatus { active, matched, cancelled, expired }

/// Scan range in metres (50 → 100 → 200 → 500, ADR 0031).
enum RadiusM {
  m50(50),
  m100(100),
  m200(200),
  m500(500);

  RadiusM(this.metres);

  /// Distance in metres.
  final int metres;
}

/// The signed-in user's live intent (coordinates are never returned).
@freezed
abstract class LiveIntent with _$LiveIntent {
  const factory LiveIntent({
    required String id,
    required IntentMode mode,
    required DeliveryPlatform platform,
    required String itemName,
    required int amountInr,
    required RadiusM radiusM,
    required IntentStatus status,
    required int renewCount,
    required DateTime expiresAt,
    required DateTime createdAt,
    String? groupId,
    int? cartValueInr,
    int? freeDeliveryThresholdInr,
    int? deliveryFeeInr,
    String? landmark,
  }) = _LiveIntent;
}

/// Input payload for creating or updating a live intent.
@freezed
abstract class IntentDraft with _$IntentDraft {
  const factory IntentDraft({
    required IntentMode mode,
    required DeliveryPlatform platform,
    required String itemName,
    required int amountInr,
    required RadiusM radiusM,
    required GeoPoint location,
    int? cartValueInr,
    int? freeDeliveryThresholdInr,
    int? deliveryFeeInr,
    String? landmark,
  }) = _IntentDraft;
}
