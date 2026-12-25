import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/features/session/domain/session_user.dart';

/// Base class for the global authentication and onboarding session state.
@immutable
sealed class SessionState {
  const new();
}

/// Initial state before the first account snapshot has arrived.
final class SessionUnknown extends SessionState {
  const new();

  @override
  bool operator ==(Object other) => other is SessionUnknown;

  @override
  int get hashCode => (SessionUnknown).hashCode;
}

/// No account is currently signed in.
final class SessionSignedOut extends SessionState {
  const new();

  @override
  bool operator ==(Object other) => other is SessionSignedOut;

  @override
  int get hashCode => (SessionSignedOut).hashCode;
}

/// A signed-in account is present and the backend session is being started.
final class SessionStarting extends SessionState {
  const new();

  @override
  bool operator ==(Object other) => other is SessionStarting;

  @override
  int get hashCode => (SessionStarting).hashCode;
}

/// The backend session is active for [user] with [onboarding] requirements.
final class SessionReady extends SessionState {
  const new({
    required this.user,
    required this.onboarding,
    this.isSubmitting = false,
    this.actionFailure,
  });

  /// Current authenticated user profile.
  final SessionUser user;

  /// Remaining onboarding gates.
  final OnboardingStatus onboarding;

  /// Whether a legal-acceptance or profile-update submission is in flight.
  final bool isSubmitting;

  /// One-shot failure from the most recent legal or profile action, if any.
  final AppFailure? actionFailure;

  /// Returns a copy with updated fields.
  ///
  /// Pass `clearActionFailure: true` to explicitly clear [actionFailure].
  SessionReady copyWith({
    SessionUser? user,
    OnboardingStatus? onboarding,
    bool? isSubmitting,
    AppFailure? actionFailure,
    bool clearActionFailure = false,
  }) {
    return SessionReady(
      user: user ?? this.user,
      onboarding: onboarding ?? this.onboarding,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionReady &&
          user == other.user &&
          onboarding == other.onboarding &&
          isSubmitting == other.isSubmitting &&
          actionFailure == other.actionFailure);

  @override
  int get hashCode =>
      Object.hash(user, onboarding, isSubmitting, actionFailure);
}

/// Starting the backend session failed with [failure].
final class SessionFailed extends SessionState {
  const new(this.failure);

  /// Failure returned while starting the session.
  final AppFailure failure;

  /// Whether the account is suspended. The Firebase sign-in is kept then, so
  /// the user can still contact support or delete the account.
  bool get isSuspended => failure == suspendedFailure;

  /// The failure that marks a suspended account.
  static const ApiFailure suspendedFailure = ApiFailure(
    statusCode: 403,
    code: 'ACCOUNT_SUSPENDED',
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionFailed && failure == other.failure);

  @override
  int get hashCode => Object.hash(SessionFailed, failure);
}
