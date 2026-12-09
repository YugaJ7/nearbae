import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/config/app_env.dart';
import 'package:nearbae/core/config/app_info.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/observability/analytics.dart';
import 'package:nearbae/core/observability/analytics_events.dart';
import 'package:nearbae/core/observability/crash_reporter.dart';
import 'package:nearbae/core/observability/firebase_bootstrap.dart';

AppEnv _testEnv() => AppEnv.validated(
  apiBaseUrl: 'http://localhost:3000',
  socketUrl: 'http://localhost:3000',
  webBaseUrl: 'https://nearbae-in.web.app',
  firebaseAuthDomain: 'nearbae-in.firebaseapp.com',
  googleServerClientId: '',
  enableDevTools: false,
);

void main() {
  tearDown(() async {
    await getIt.reset();
    debugDefaultTargetPlatformOverride = null;
  });

  group('NoopCrashReporter', () {
    test('completes all operations without throwing', () async {
      const reporter = NoopCrashReporter();
      await expectLater(
        reporter.recordError(StateError('boom'), StackTrace.current),
        completes,
      );
      await expectLater(
        reporter.recordError(StateError('fatal'), null, fatal: true),
        completes,
      );
      await expectLater(reporter.log('diagnostic'), completes);
      await expectLater(reporter.setUserId('opaque-id'), completes);
      await expectLater(reporter.setUserId(null), completes);
    });
  });

  group('NoopAnalyticsService', () {
    test('completes all operations without throwing', () async {
      const analytics = NoopAnalyticsService();
      await expectLater(
        analytics.logEvent(AnalyticsEvents.themeChanged),
        completes,
      );
      await expectLater(
        analytics.logEvent(AnalyticsEvents.signIn, {'method': 'google'}),
        completes,
      );
      await expectLater(analytics.setCollectionEnabled(false), completes);
    });
  });

  group('AnalyticsEvents', () {
    test('every event name is unique, snake_case, and <= 40 chars', () {
      final snakeCase = RegExp(r'^[a-z][a-z0-9_]*$');
      expect(AnalyticsEvents.all, hasLength(20));
      expect(
        AnalyticsEvents.all.toSet(),
        hasLength(AnalyticsEvents.all.length),
      );

      for (final name in AnalyticsEvents.all) {
        expect(name, matches(snakeCase), reason: '$name must be snake_case');
        expect(
          name.length,
          lessThanOrEqualTo(40),
          reason: '$name exceeds 40 chars',
        );
      }
    });
  });

  group('configureDependencies', () {
    test('registers Noop implementations when firebaseReady is false', () {
      configureDependencies(
        env: _testEnv(),
        info: const AppInfo(version: '0.0.1'),
      );

      expect(getIt<CrashReporter>(), isA<NoopCrashReporter>());
      expect(getIt<AnalyticsService>(), isA<NoopAnalyticsService>());
    });
  });

  group('initFirebase', () {
    test('returns false without throwing off Android', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      final ready = await initFirebase();
      expect(ready, isFalse);
    });
  });
}
