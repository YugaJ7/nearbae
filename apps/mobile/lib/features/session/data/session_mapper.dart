import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart';

/// Maps a [SessionResponse] API model to [SessionStart].
extension SessionResponseMapper on SessionResponse {
  SessionStart toDomain() => SessionStart(
    user: user.toDomain(),
    onboarding: needsOnboarding.toDomain(),
    isNewUser: isNewUser,
  );
}

/// Maps an [OnboardingFlags] API model to [OnboardingStatus].
extension OnboardingFlagsMapper on OnboardingFlags {
  OnboardingStatus toDomain() => OnboardingStatus(
    needsLegal: legal,
    needsProfile: profile,
    needsCircle: circle,
  );
}

/// Maps a [Me] API model to [SessionUser].
extension MeMapper on Me {
  SessionUser toDomain() => SessionUser(
    id: id.value,
    email: email,
    displayName: name,
    avatarColor: avatar.toDomainColor(),
    gender: gender?.toDomain(),
    upiId: upiId,
    verified: verified,
    feesSavedInr: stats.feesSavedInr.value,
    ordersPooled: stats.ordersPooled,
    ratingUp: stats.ratingUp,
    ratingDown: stats.ratingDown,
    activeGroupId: activeGroupId?.value,
  );
}

/// Maps an [Avatar] API model to [AvatarColorId], or `null` when unsupported.
extension AvatarMapper on Avatar {
  AvatarColorId? toDomainColor() {
    if (type != AvatarType.initial) return null;
    for (final color in AvatarColorId.values) {
      if (color.apiValue == value) return color;
    }
    return null;
  }
}

/// Maps a [Gender] API model to [ProfileGender], or `null` when unknown.
extension GenderMapper on Gender {
  ProfileGender? toDomain() => switch (this) {
    GenderKnown(:final value) => switch (value) {
      GenderValue.female => ProfileGender.female,
      GenderValue.male => ProfileGender.male,
      GenderValue.other => ProfileGender.other,
      GenderValue.preferNot => ProfileGender.preferNot,
    },
    GenderUnknown() => null,
  };
}

/// Maps a [ProfileGender] domain value to its API [Gender].
extension ProfileGenderApiMapper on ProfileGender {
  Gender toApi() => switch (this) {
    ProfileGender.female => Gender.female,
    ProfileGender.male => Gender.male,
    ProfileGender.other => Gender.other,
    ProfileGender.preferNot => Gender.preferNot,
  };
}

/// Maps an [AvatarColorId] domain value to its initial [Avatar] API model.
extension AvatarColorIdApiMapper on AvatarColorId {
  Avatar toApi() => Avatar(type: AvatarType.initial, value: apiValue);
}
