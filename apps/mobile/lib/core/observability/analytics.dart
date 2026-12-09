import 'package:firebase_analytics/firebase_analytics.dart';

/// Privacy-safe analytics abstraction.
///
/// Never pass PII (names, emails, phone numbers) or exact coordinates in event
/// parameters.
abstract interface class AnalyticsService {
  /// Logs an analytics event with optional non-PII [params].
  Future<void> logEvent(String name, [Map<String, Object>? params]);

  /// Enables or disables analytics collection at runtime.
  Future<void> setCollectionEnabled(bool enabled);
}

/// Firebase Analytics implementation used when Firebase is initialized.
final class FirebaseAnalyticsService implements AnalyticsService {
  /// Creates a [FirebaseAnalyticsService].
  const new();

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) =>
      FirebaseAnalytics.instance.logEvent(name: name, parameters: params);

  @override
  Future<void> setCollectionEnabled(bool enabled) =>
      FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(enabled);
}

/// No-op [AnalyticsService] used in tests and on platforms without Firebase.
final class NoopAnalyticsService implements AnalyticsService {
  /// Creates a [NoopAnalyticsService].
  const new();

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) =>
      Future<void>.value();

  @override
  Future<void> setCollectionEnabled(bool enabled) => Future<void>.value();
}
