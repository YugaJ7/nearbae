import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

/// Immutable state for [LegalAcceptanceCubit].
@immutable
final class LegalAcceptanceState {
  /// Creates a [LegalAcceptanceState].
  const new({
    this.ageConfirmed = false,
    this.termsAccepted = false,
  });

  /// Whether the user has confirmed they are 18 years or older.
  final bool ageConfirmed;

  /// Whether the user has accepted the Terms & Conditions and Privacy Policy.
  final bool termsAccepted;

  /// Whether both required confirmations are checked so the user can proceed.
  bool get canContinue => ageConfirmed && termsAccepted;

  /// Returns a copy with the specified fields updated.
  LegalAcceptanceState copyWith({
    bool? ageConfirmed,
    bool? termsAccepted,
  }) {
    return LegalAcceptanceState(
      ageConfirmed: ageConfirmed ?? this.ageConfirmed,
      termsAccepted: termsAccepted ?? this.termsAccepted,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalAcceptanceState &&
          runtimeType == other.runtimeType &&
          ageConfirmed == other.ageConfirmed &&
          termsAccepted == other.termsAccepted;

  @override
  int get hashCode => Object.hash(ageConfirmed, termsAccepted);
}

/// Manages checkbox state on the legal acceptance screen.
class LegalAcceptanceCubit extends Cubit<LegalAcceptanceState> {
  /// Creates a [LegalAcceptanceCubit] with both checkboxes initially unchecked.
  new() : super(const LegalAcceptanceState());

  /// Updates the 18+ age confirmation checkbox.
  void setAgeConfirmed(bool value) {
    emit(state.copyWith(ageConfirmed: value));
  }

  /// Updates the Terms & Privacy Policy acceptance checkbox.
  void setTermsAccepted(bool value) {
    emit(state.copyWith(termsAccepted: value));
  }
}
