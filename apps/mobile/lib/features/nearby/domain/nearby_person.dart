// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';

part 'nearby_person.freezed.dart';

/// Whether a visible nearby entry is an individual person or an open group.
enum NearbyEntryKind {
  /// A single neighbour's live intent.
  person,

  /// An open group with fewer than 4 members (ADR 0033 #4).
  group,
}

/// A visible nearby person or open group with an active intent.
///
/// Never carries coordinates; [distanceM] is the server-rounded integer
/// distance in metres.
@freezed
abstract class NearbyPerson with _$NearbyPerson {
  const factory NearbyPerson({
    required NearbyEntryKind kind,
    required String intentId,
    required DeliveryPlatform platform,
    required int cartValueInr,
    required int freeDeliveryGapInr,
    required bool closesMyGap,
    required int distanceM,
    required DateTime createdAt,
    required DateTime expiresAt,
    String? userId,
    @Default('') String firstName,
    @Default(0) int ratingUp,
    @Default(0) int ratingDown,
    String? photoUrl,
    AvatarColorId? avatarColor,
    String? landmark,
    String? circleName,
    String? groupId,
    int? memberCount,
    @Default(<String>[]) List<String> memberFirstNames,
    @Default(false) bool hasHost,
  }) = _NearbyPerson;
}
