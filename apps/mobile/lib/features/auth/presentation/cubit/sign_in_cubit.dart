import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';

/// State for the Google sign-in action on the sign-in screen.
@immutable
final class SignInState {
  const new({this.isBusy = false, this.failure});

  /// Whether a sign-in request is currently running.
  final bool isBusy;

  /// Failure from the last attempt, or `null` when idle, succeeded, or
  /// cancelled by the user.
  final AppFailure? failure;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignInState &&
          isBusy == other.isBusy &&
          failure == other.failure);

  @override
  int get hashCode => Object.hash(isBusy, failure);
}

/// Manages the Google sign-in action triggered from `SignInPage`.
final class SignInCubit extends Cubit<SignInState> {
  new(this._authRepository, {this.onSignedIn}) : super(const SignInState());

  final AuthRepository _authRepository;

  /// Called after each successful sign-in, even when the account is the one
  /// that was already signed in (no account change is emitted then).
  final void Function()? onSignedIn;

  /// Starts Google sign-in, ignoring duplicate taps while busy.
  ///
  /// When the user cancels the Google sheet, emits idle with no failure.
  Future<void> google() async {
    if (state.isBusy) return;
    emit(const SignInState(isBusy: true));
    final result = await _authRepository.signInWithGoogle();
    switch (result) {
      case Ok<void, AppFailure>():
        onSignedIn?.call();
        emit(const SignInState());
      case Err<void, AppFailure>(:final error):
        if (error == const AuthFailure(AuthFailureReason.cancelled)) {
          emit(const SignInState());
        } else {
          emit(SignInState(failure: error));
        }
    }
  }
}
