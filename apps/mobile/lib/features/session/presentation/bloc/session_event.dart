import 'dart:async';

import 'package:meta/meta.dart';
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';

/// Base class for events handled by `SessionBloc`.
@immutable
sealed class SessionEvent {
  const new();
}

/// Starts listening to identity-provider account changes.
final class SessionStarted extends SessionEvent {
  const new();
}

/// Internal event dispatched whenever the identity-provider account changes.
final class SessionAccountChanged extends SessionEvent {
  const new(this.account);

  /// The newly active account, or `null` when signed out.
  final AuthAccount? account;
}

/// Retries starting the backend session for the currently signed-in account.
final class SessionRetryRequested extends SessionEvent {
  const new();
}

/// Records the user's acceptance of the current legal documents.
final class SessionLegalAccepted extends SessionEvent {
  const new();
}

/// Submits updated profile details during onboarding.
final class SessionProfileSubmitted extends SessionEvent {
  const new(this.draft);

  /// Validated profile draft submitted by the user.
  final ProfileDraft draft;
}

/// Requests signing out of the current account.
final class SessionSignOutRequested extends SessionEvent {
  const new();
}

/// The server closed the live connection because the account was suspended.
final class SessionSuspended extends SessionEvent {
  const new();
}

/// Re-fetches the current user's private profile (`GET /v1/me`) without
/// leaving `SessionReady` (e.g. after joining or creating a circle).
final class SessionRefreshRequested extends SessionEvent {
  const new({this.completer});

  /// Optional completer signaled once the refresh attempt finishes (whether
  /// it succeeded or failed).
  final Completer<void>? completer;
}
