import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/settings/domain/account_settings.dart';

/// Contract for the user's settings on the server.
abstract interface class SettingsRepository {
  /// Fetches the current settings.
  Future<Result<AccountSettings, AppFailure>> load();

  /// Replaces the settings and returns what the server stored.
  Future<Result<AccountSettings, AppFailure>> save(AccountSettings settings);
}
