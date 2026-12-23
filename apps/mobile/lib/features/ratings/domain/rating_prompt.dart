// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';

part 'rating_prompt.freezed.dart';

/// Feedback tag that can be attached to a positive rating.
enum RatingTag { paidOnTime, easyHandover, friendly }

/// A co-member eligible to be rated in a [RatingPrompt].
@freezed
abstract class RatingTarget with _$RatingTarget {
  /// Creates a [RatingTarget].
  const factory RatingTarget({
    required String userId,
    required String firstName,
    AvatarColorId? avatarColor,
  }) = _RatingTarget;
}

/// Post-order prompt to rate co-members from a completed group order.
@freezed
abstract class RatingPrompt with _$RatingPrompt {
  /// Creates a [RatingPrompt].
  const factory RatingPrompt({
    required String id,
    required String orderRef,
    required DeliveryPlatform platform,
    required DateTime closedAt,
    required DateTime expiresAt,
    required List<RatingTarget> targets,
  }) = _RatingPrompt;
}

/// Rating payload for a single co-member.
@freezed
abstract class MemberRatingInput with _$MemberRatingInput {
  /// Creates a [MemberRatingInput].
  const factory MemberRatingInput({
    required String toUserId,
    required bool positive,
    @Default([]) List<RatingTag> tags,
  }) = _MemberRatingInput;
}
