import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/features/settings/domain/account_settings.dart';
import 'package:nearbae/features/settings/domain/settings_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// [SettingsRepository] backed by the generated [api.MeClient].
@LazySingleton(as: SettingsRepository)
final class ApiSettingsRepository implements SettingsRepository {
  /// Creates an [ApiSettingsRepository].
  new(api.NearbaeApiClient apiClient) : _client = apiClient.me;

  /// Creates an [ApiSettingsRepository] for unit tests.
  @visibleForTesting
  new forTesting(this._client);

  final api.MeClient _client;

  @override
  Future<Result<AccountSettings, AppFailure>> load() =>
      _guard(() async => (await _client.getMe()).settings);

  @override
  Future<Result<AccountSettings, AppFailure>> save(AccountSettings settings) =>
      _guard(() => _client.replaceSettings(body: _toApi(settings)));

  Future<Result<AccountSettings, AppFailure>> _guard(
    Future<api.UserSettings> Function() run,
  ) async {
    try {
      return Ok(_toDomain(await run()));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    } on FormatException catch (e) {
      return Err(UnknownFailure(e));
    }
  }
}

AccountSettings _toDomain(api.UserSettings settings) => AccountSettings(
  nearbyOrders: settings.notifications.nearbyOrders,
  requests: settings.notifications.requests,
  orderUpdates: settings.notifications.orderUpdates,
  messages: settings.notifications.messages,
  orderRuns: settings.notifications.orderRuns,
  theme: settings.theme.toJson(),
);

api.UserSettings _toApi(AccountSettings settings) => api.UserSettings(
  notifications: api.NotificationSettings(
    nearbyOrders: settings.nearbyOrders,
    requests: settings.requests,
    orderUpdates: settings.orderUpdates,
    orderRuns: settings.orderRuns,
    messages: settings.messages,
  ),
  theme: api.ThemePreference.fromJson(settings.theme),
);
