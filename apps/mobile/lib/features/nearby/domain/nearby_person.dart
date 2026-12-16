// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';

part 'nearby_person.freezed.dart';

/// A visible nearby person with an active intent.
///
/// Never carries coordinates; [distanceM] is the server-rounded integer
/// distance in metres.
@freezed
abstract class NearbyPerson with _$NearbyPerson {
  const factory NearbyPerson({
    required String intentId,
    required String userId,
    required String firstName,
    required IntentMode mode,
    required DeliveryPlatform platform,
    required bool samePlatform,
    required String itemName,
    required int amountInr,
    required int distanceM,
    required int ratingUp,
    required int ratingDown,
    required DateTime createdAt,
    required DateTime expiresAt,
    String? photoUrl,
    AvatarColorId? avatarColor,
    int? cartValueInr,
    int? freeDeliveryGapInr,
    String? landmark,
    String? circleName,
  }) = _NearbyPerson;
}
