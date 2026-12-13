import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/observability/firebase_bootstrap.dart';

void main() {
  test('debug builds use the debug provider', () {
    expect(appCheckProviderFor(isDebug: true), isA<AndroidDebugProvider>());
  });

  test('profile and release builds use Play Integrity', () {
    expect(
      appCheckProviderFor(isDebug: false),
      isA<AndroidPlayIntegrityProvider>(),
    );
  });
}
