import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';

/// State for handling an incoming passwordless email sign-in link.
@immutable
sealed class EmailLinkState {
  const new();
}

/// No email sign-in link is currently being processed.
final class EmailLinkIdle extends EmailLinkState {
  const new();

  @override
  bool operator ==(Object other) => other is EmailLinkIdle;

  @override
  int get hashCode => (EmailLinkIdle).hashCode;
}

/// Completing sign-in with the email link is currently in flight.
final class EmailLinkSubmitting extends EmailLinkState {
  const new();

  @override
  bool operator ==(Object other) => other is EmailLinkSubmitting;

  @override
  int get hashCode => (EmailLinkSubmitting).hashCode;
}

/// No pending email was stored locally (link opened on another device).
final class EmailLinkNeedsEmail extends EmailLinkState {
  const new(this.link);

  /// Full sign-in link URI received from `app_links`.
  final Uri link;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmailLinkNeedsEmail && link == other.link);

  @override
  int get hashCode => Object.hash(EmailLinkNeedsEmail, link);
}

/// Passwordless email-link sign-in succeeded.
final class EmailLinkSucceeded extends EmailLinkState {
  const new();

  @override
  bool operator ==(Object other) => other is EmailLinkSucceeded;

  @override
  int get hashCode => (EmailLinkSucceeded).hashCode;
}

/// The email sign-in link was malformed, already used, or expired.
final class EmailLinkInvalid extends EmailLinkState {
  const new();

  @override
  bool operator ==(Object other) => other is EmailLinkInvalid;

  @override
  int get hashCode => (EmailLinkInvalid).hashCode;
}

/// Completing sign-in failed with a non-invalid-link [failure].
final class EmailLinkError extends EmailLinkState {
  const new(this.failure);

  /// Failure returned by the authentication repository.
  final AppFailure failure;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmailLinkError && failure == other.failure);

  @override
  int get hashCode => Object.hash(EmailLinkError, failure);
}
