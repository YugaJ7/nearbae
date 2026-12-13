import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/config/app_env.dart';
import 'package:nearbae/core/config/app_info.dart';
import 'package:nearbae/core/di/injection.config.dart';
import 'package:nearbae/core/network/auth_interceptor.dart';
import 'package:nearbae/core/network/firebase_request_credentials.dart';
import 'package:nearbae/core/observability/analytics.dart';
import 'package:nearbae/core/observability/crash_reporter.dart';

/// The app's service locator. Widgets get dependencies through Bloc
/// providers; only the composition root reads [getIt] directly.
final GetIt getIt = GetIt.instance;

/// Registers runtime values, then the generated graph.
@InjectableInit()
void configureDependencies({
  required AppEnv env,
  required AppInfo info,
  bool firebaseReady = false,
}) {
  getIt
    ..registerSingleton<AppEnv>(env)
    ..registerSingleton<AppInfo>(info)
    ..registerSingleton<CrashReporter>(
      firebaseReady ? const FirebaseCrashReporter() : const NoopCrashReporter(),
    )
    ..registerSingleton<RequestCredentials>(
      firebaseReady
          ? FirebaseRequestCredentials()
          : const NoRequestCredentials(),
    )
    ..registerSingleton<AnalyticsService>(
      firebaseReady
          ? const FirebaseAnalyticsService()
          : const NoopAnalyticsService(),
    )
    ..init();
}
