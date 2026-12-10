import 'package:bloc/bloc.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/profile/presentation/cubit/profile_setup_state.dart';

/// Manages form state and validation for the profile setup page.
class ProfileSetupCubit extends Cubit<ProfileSetupState> {
  /// Creates a [ProfileSetupCubit], optionally prefilled from [initial].
  new({ProfileDraft? initial})
    : super(
        initial == null
            ? const ProfileSetupState()
            : ProfileSetupState(
                name: initial.name,
                gender: initial.gender,
                avatarColor: initial.avatarColor,
                upiId: initial.upiId ?? '',
              ),
      );

  /// Updates the display name input.
  void nameChanged(String value) => emit(state.copyWith(name: value));

  /// Selects a gender option.
  void genderSelected(ProfileGender gender) =>
      emit(state.copyWith(gender: gender));

  /// Selects an avatar colour option.
  void avatarSelected(AvatarColorId color) =>
      emit(state.copyWith(avatarColor: color));

  /// Updates the optional UPI ID input.
  void upiChanged(String value) => emit(state.copyWith(upiId: value));

  /// Reveals validation errors and returns a trimmed [ProfileDraft] if valid.
  ///
  /// Returns `null` when any required field is missing or invalid.
  ProfileDraft? submit() {
    emit(state.copyWith(showErrors: true));
    if (!state.isValid) return null;

    final trimmedUpi = state.upiId.trim();
    return ProfileDraft(
      name: state.name.trim(),
      gender: state.gender!,
      avatarColor: state.avatarColor,
      upiId: trimmedUpi.isEmpty ? null : trimmedUpi,
    );
  }
}
