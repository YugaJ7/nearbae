import 'package:injectable/injectable.dart';
import 'package:nearbae/features/settings/domain/settings_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart';

/// [SettingsRepository] backed by [MeClient].
@LazySingleton(as: SettingsRepository)
final class ApiSettingsRepository implements SettingsRepository {
  new();
}
