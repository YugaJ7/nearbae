import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/features/auth/domain/email_address.dart';

/// Immutable form state for email entry and confirmation screens.
@immutable
final class EmailFormState {
  /// Creates an [EmailFormState] with optional initial [email] and
  /// [showError] flag.
  const new({
    this.email = '',
    this.showError = false,
  });

  /// Current raw email input.
  final String email;

  /// Whether validation errors should be displayed in the UI.
  final bool showError;

  /// Whether [email] is currently valid.
  bool get isValid => isValidEmail(email);

  /// Whether an invalid-email error should be shown.
  bool get hasError => showError && !isValid;

  /// Returns a copy of this state with the given fields replaced.
  EmailFormState copyWith({
    String? email,
    bool? showError,
  }) {
    return EmailFormState(
      email: email ?? this.email,
      showError: showError ?? this.showError,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmailFormState &&
          email == other.email &&
          showError == other.showError);

  @override
  int get hashCode => Object.hash(email, showError);
}

/// Manages email input state and validation for email sign-in forms.
class EmailFormCubit extends Cubit<EmailFormState> {
  /// Creates an [EmailFormCubit], optionally prefilled with [initialEmail].
  new({String? initialEmail})
    : super(EmailFormState(email: initialEmail ?? ''));

  /// Updates the current email text.
  void emailChanged(String value) => emit(state.copyWith(email: value));

  /// Reveals validation errors and returns the trimmed, lowercased email if
  /// valid, or `null` otherwise.
  String? submit() {
    emit(state.copyWith(showError: true));
    if (!isValidEmail(state.email)) return null;
    return state.email.trim().toLowerCase();
  }
}
