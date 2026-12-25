import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/config/app_env.dart';
import 'package:nearbae/core/config/app_info.dart';
import 'package:nearbae/core/network/auth_interceptor.dart';
import 'package:nearbae/core/network/dio_factory.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';
import 'package:nearbae/core/status/update_required_notifier.dart';

@module
abstract class NetworkModule {
  @lazySingleton
  Dio dio(
    AppEnv env,
    AppInfo info,
    ServerStatusCubit status,
    UpdateRequiredNotifier updateRequired,
    RequestCredentials credentials,
  ) => createDio(
    baseUrl: env.apiBaseUrl,
    appVersion: info.version,
    statusListener: status,
    credentials: credentials,
    onUpdateRequired: updateRequired.markRequired,
  );
}
