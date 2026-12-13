import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/features/settings/domain/settings_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart';

/// [SettingsRepository] backed by [MeClient].
@LazySingleton(as: SettingsRepository)
final class ApiSettingsRepository implements SettingsRepository {
  new(this._meClient);

  final MeClient _meClient;

  @override
  Future<Result<bool, AppFailure>> setWomenOnlyRadar(bool enabled) async {
    try {
      final me = await _meClient.getMe();
      final current = me.settings;
      final updated = await _meClient.replaceSettings(
        body: UserSettings(
          notifications: current.notifications,
          womenOnlyRadar: enabled,
          verifiedOnly: current.verifiedOnly,
          theme: current.theme,
        ),
      );
      return Ok(updated.womenOnlyRadar);
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }
}
