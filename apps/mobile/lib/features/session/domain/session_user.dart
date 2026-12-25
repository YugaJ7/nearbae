import 'package:meta/meta.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';

/// Authenticated user's private profile in the domain layer.
@immutable
final class SessionUser {
  /// Creates an immutable [SessionUser].
  const new({
    required this.id,
    required this.email,
    required this.verified,
    this.displayName,
    this.avatarColor,
    this.gender,
    this.upiId,
    this.feesSavedInr = 0,
    this.ordersPooled = 0,
    this.ratingUp = 0,
    this.ratingDown = 0,
    this.activeGroupId,
  });

  final String id;
  final String email;
  final String? displayName;
  final AvatarColorId? avatarColor;
  final ProfileGender? gender;
  final String? upiId;
  final bool verified;
  final int feesSavedInr;
  final int ordersPooled;
  final int ratingUp;
  final int ratingDown;

  /// Share of positive ratings in whole percent, or `null` without ratings.
  int? get positivePercent {
    final total = ratingUp + ratingDown;
    return total == 0 ? null : (ratingUp * 100 / total).round();
  }

  /// The group this user is currently in, if any.
  final String? activeGroupId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionUser &&
          id == other.id &&
          email == other.email &&
          displayName == other.displayName &&
          avatarColor == other.avatarColor &&
          gender == other.gender &&
          upiId == other.upiId &&
          verified == other.verified &&
          feesSavedInr == other.feesSavedInr &&
          ordersPooled == other.ordersPooled &&
          ratingUp == other.ratingUp &&
          ratingDown == other.ratingDown &&
          activeGroupId == other.activeGroupId);

  @override
  int get hashCode => Object.hash(
    id,
    email,
    displayName,
    avatarColor,
    gender,
    upiId,
    verified,
    feesSavedInr,
    ordersPooled,
    ratingUp,
    ratingDown,
    activeGroupId,
  );
}

/// Onboarding steps that the user still needs to complete.
@immutable
final class OnboardingStatus {
  /// Creates an immutable [OnboardingStatus].
  const new({
    required this.needsLegal,
    required this.needsProfile,
    required this.needsCircle,
  });

  final bool needsLegal;
  final bool needsProfile;
  final bool needsCircle;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OnboardingStatus &&
          needsLegal == other.needsLegal &&
          needsProfile == other.needsProfile &&
          needsCircle == other.needsCircle);

  @override
  int get hashCode => Object.hash(needsLegal, needsProfile, needsCircle);
}

/// Result of starting a backend session after Firebase authentication.
@immutable
final class SessionStart {
  /// Creates an immutable [SessionStart].
  const new({
    required this.user,
    required this.onboarding,
    required this.isNewUser,
  });

  final SessionUser user;
  final OnboardingStatus onboarding;
  final bool isNewUser;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionStart &&
          user == other.user &&
          onboarding == other.onboarding &&
          isNewUser == other.isNewUser);

  @override
  int get hashCode => Object.hash(user, onboarding, isNewUser);
}
