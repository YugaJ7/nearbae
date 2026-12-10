import 'package:meta/meta.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/profile/domain/profile_validation.dart';

/// Immutable form state for the profile setup cubit.
@immutable
final class ProfileSetupState {
  /// Creates a [ProfileSetupState] with optional prefilled values.
  const new({
    this.name = '',
    this.gender,
    this.avatarColor = AvatarColorId.blue,
    this.upiId = '',
    this.showErrors = false,
  });

  /// Current raw display name input.
  final String name;

  /// Selected gender, or `null` until chosen.
  final ProfileGender? gender;

  /// Selected initial-avatar colour.
  final AvatarColorId avatarColor;

  /// Current raw UPI ID input.
  final String upiId;

  /// Whether validation errors should be displayed in the UI.
  final bool showErrors;

  /// Validation error for [name], or `null` if valid.
  NameError? get nameError => validateName(name);

  /// Validation error for [upiId], or `null` if valid or empty.
  UpiError? get upiError => validateUpiId(upiId);

  /// Whether [gender] has not been selected yet.
  bool get genderMissing => gender == null;

  /// Whether all required fields are valid.
  bool get isValid => nameError == null && !genderMissing && upiError == null;

  /// Returns a copy of this state with the given fields replaced.
  ProfileSetupState copyWith({
    String? name,
    ProfileGender? gender,
    AvatarColorId? avatarColor,
    String? upiId,
    bool? showErrors,
  }) {
    return ProfileSetupState(
      name: name ?? this.name,
      gender: gender ?? this.gender,
      avatarColor: avatarColor ?? this.avatarColor,
      upiId: upiId ?? this.upiId,
      showErrors: showErrors ?? this.showErrors,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileSetupState &&
          name == other.name &&
          gender == other.gender &&
          avatarColor == other.avatarColor &&
          upiId == other.upiId &&
          showErrors == other.showErrors);

  @override
  int get hashCode =>
      Object.hash(name, gender, avatarColor, upiId, showErrors);
}
