import 'package:meta/meta.dart';

/// Every way a call can fail, as seen by Blocs (SPEC §8.4).
///
/// Blocs map these to localized messages; they never show server text
/// (such as the envelope's `message`) to users.
@immutable
sealed class AppFailure {
  const new();
}

/// No connectivity, DNS failure or connection refused.
final class NetworkFailure extends AppFailure {
  const new();

  @override
  bool operator ==(Object other) => other is NetworkFailure;

  @override
  int get hashCode => (NetworkFailure).hashCode;
}

/// The server did not answer in time, even after retrying (cold start
/// longer than ~60 s or an outage).
final class ServerUnavailableFailure extends AppFailure {
  const new();

  @override
  bool operator ==(Object other) => other is ServerUnavailableFailure;

  @override
  int get hashCode => (ServerUnavailableFailure).hashCode;
}

/// A response with the `{ "error": { code, message, details } }` envelope.
final class ApiFailure extends AppFailure {
  const new({
    required this.statusCode,
    required this.code,
    this.details = const {},
  });

  final int statusCode;

  /// Stable `ErrorCode` from docs/api/openapi.yaml, e.g. `THROTTLED`.
  final String code;
  final Map<String, Object?> details;

  bool get isUnauthenticated => code == 'UNAUTHENTICATED';
  bool get isUpdateRequired => code == 'UPDATE_REQUIRED';

  @override
  bool operator ==(Object other) =>
      other is ApiFailure &&
      other.statusCode == statusCode &&
      other.code == code;

  @override
  int get hashCode => Object.hash(statusCode, code);
}

/// Why a sign-in step with the identity provider failed.
enum AuthFailureReason {
  /// The user closed the Google sheet; show nothing.
  cancelled,

  /// Email link malformed, already used or expired (ADR 0007).
  invalidLink,

  /// The provider is rate limiting this device.
  throttled,

  /// The Firebase account is disabled.
  accountDisabled,

  /// Any other provider error.
  unknown,
}

/// A Firebase Auth or Google Sign-In failure (before our API is involved).
final class AuthFailure extends AppFailure {
  const new(this.reason);

  final AuthFailureReason reason;

  @override
  bool operator ==(Object other) =>
      other is AuthFailure && other.reason == reason;

  @override
  int get hashCode => Object.hash(AuthFailure, reason);
}

/// Anything unexpected (bad JSON, a bug). Logged to Crashlytics later.
final class UnknownFailure extends AppFailure {
  const new([this.cause]);

  final Object? cause;

  @override
  bool operator ==(Object other) => other is UnknownFailure;

  @override
  int get hashCode => (UnknownFailure).hashCode;
}
