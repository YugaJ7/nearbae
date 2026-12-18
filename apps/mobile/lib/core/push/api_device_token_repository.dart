import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/config/app_info.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/core/push/device_token_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart';

/// [DeviceTokenRepository] backed by [MeClient].
///
/// Never logs device tokens.
@LazySingleton(as: DeviceTokenRepository)
final class ApiDeviceTokenRepository implements DeviceTokenRepository {
  new(this._meClient, this._appInfo);

  final MeClient _meClient;
  final AppInfo _appInfo;

  @override
  Future<Result<void, AppFailure>> registerDevice({
    required String token,
    required DevicePlatform platform,
  }) async {
    try {
      await _meClient.registerDevice(
        body: DeviceRegistration(
          token: token,
          platform: platform,
          appVersion: _appInfo.version,
        ),
      );
      return const Ok(null);
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<void, AppFailure>> unregisterDevice({
    required String token,
  }) async {
    try {
      await _meClient.unregisterDevice(
        body: DeviceUnregistration(token: token),
      );
      return const Ok(null);
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }
}
