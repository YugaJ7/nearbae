// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';

part 'circle.freezed.dart';

/// Kind of physical place represented by a circle.
enum CircleType { hostel, pg, society, flat, office }

/// Role of the signed-in user within a circle.
enum CircleRole { member, admin }

/// How the signed-in user's circle membership was verified.
enum CircleVerifiedBy { code, email, admin }

/// Public information about a circle (search results and invite preview).
@freezed
abstract class Circle with _$Circle {
  const factory Circle({
    required String id,
    required String name,
    required CircleType type,
    required String city,
    required bool womenOnly,
    required int memberCount,
    required bool isMember,
    String? landmark,
    int? approxDistanceM,
    @Default(false) bool joinByEmail,
  }) = _Circle;
}

/// Circle membership details for the signed-in user.
@freezed
abstract class MyCircle with _$MyCircle {
  const factory MyCircle({
    required Circle circle,
    required CircleRole role,
    required CircleVerifiedBy verifiedBy,
    String? inviteCode,
  }) = _MyCircle;
}

/// Draft payload for creating a new circle.
@freezed
abstract class NewCircle with _$NewCircle {
  const factory NewCircle({
    required String name,
    required CircleType type,
    required String city,
    required bool womenOnly,
    required GeoPoint point,
    String? landmark,
  }) = _NewCircle;
}

/// Shareable invite code and link for a circle.
@freezed
abstract class InviteLink with _$InviteLink {
  const factory InviteLink({required String code, required String url}) =
      _InviteLink;
}
