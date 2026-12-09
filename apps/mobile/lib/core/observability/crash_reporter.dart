import 'package:firebase_crashlytics/firebase_crashlytics.dart';

/// Privacy-safe crash reporting abstraction.
///
/// Never pass PII (names, emails, phone numbers) or exact coordinates to any
/// method on this interface.
abstract interface class CrashReporter {
  /// Records an error and optional [stack] trace.
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  });

  /// Appends a non-PII diagnostic [message] to the next crash report.
  Future<void> log(String message);

  /// Associates an opaque, non-PII user identifier, or clears it when null.
  Future<void> setUserId(String? id);
}

/// Crashlytics-backed [CrashReporter] used when Firebase is initialized.
final class FirebaseCrashReporter implements CrashReporter {
  /// Creates a [FirebaseCrashReporter].
  const new();

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  }) => FirebaseCrashlytics.instance.recordError(error, stack, fatal: fatal);

  @override
  Future<void> log(String message) => FirebaseCrashlytics.instance.log(message);

  @override
  Future<void> setUserId(String? id) =>
      FirebaseCrashlytics.instance.setUserIdentifier(id ?? '');
}

/// No-op [CrashReporter] used in tests and on platforms without Firebase.
final class NoopCrashReporter implements CrashReporter {
  /// Creates a [NoopCrashReporter].
  const new();

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  }) => Future<void>.value();

  @override
  Future<void> log(String message) => Future<void>.value();

  @override
  Future<void> setUserId(String? id) => Future<void>.value();
}
