// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';

part 'match_group.freezed.dart';

/// A member of a matched order group.
@freezed
abstract class MatchMember with _$MatchMember {
  /// Creates a [MatchMember].
  const factory MatchMember({
    required String userId,
    required String firstName,
    required int ratingUp,
    required int ratingDown,
    required int shareInr,
    required bool isActive,
    AvatarColorId? avatarColor,
    String? verifiedCircleName,
  }) = _MatchMember;
}

/// Summary of a matched order group shown on the Match Found screen.
@freezed
abstract class MatchGroup with _$MatchGroup {
  /// Creates a [MatchGroup].
  const factory MatchGroup({
    required String id,
    required DeliveryPlatform platform,
    required List<MatchMember> members,
  }) = _MatchGroup;
}
