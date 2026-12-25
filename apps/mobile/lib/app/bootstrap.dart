import 'package:flutter/foundation.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/analytics/analytics_observer.dart';
import 'package:nearbae/app/app.dart';
import 'package:nearbae/core/config/app_env.dart';
import 'package:nearbae/core/config/app_info.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/observability/analytics.dart';
import 'package:nearbae/core/observability/firebase_bootstrap.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

/// Initializes bindings, environment, hydrated storage, and DI, then runs
/// [NearbaeApp].
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseReady = await initFirebase();
  final env = AppEnv.fromEnvironment();
  final packageInfo = await PackageInfo.fromPlatform();
  final info = AppInfo(version: packageInfo.version);
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: kIsWeb
        ? HydratedStorageDirectory.web
        : HydratedStorageDirectory(
            (await getApplicationSupportDirectory()).path,
          ),
  );
  configureDependencies(env: env, info: info, firebaseReady: firebaseReady);
  Bloc.observer = AnalyticsObserver(getIt<AnalyticsService>());
  runApp(const NearbaeApp());
}
