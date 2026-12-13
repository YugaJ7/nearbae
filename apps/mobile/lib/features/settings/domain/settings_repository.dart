import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';

/// Domain contract for updating user privacy/radar settings.
abstract interface class SettingsRepository {
  /// Updates `womenOnlyRadar`, preserving all other server-side settings.
  ///
  /// Returns the updated `womenOnlyRadar` value on success.
  Future<Result<bool, AppFailure>> setWomenOnlyRadar(bool enabled);
}
