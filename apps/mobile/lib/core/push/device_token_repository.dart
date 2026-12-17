import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart';

/// Registers and unregisters FCM device tokens with the backend.
abstract interface class DeviceTokenRepository {
  /// Registers [token] for [platform] with the current user's account.
  Future<Result<void, AppFailure>> registerDevice({
    required String token,
    required DevicePlatform platform,
  });

  /// Removes [token] from the current user's account on sign-out.
  Future<Result<void, AppFailure>> unregisterDevice({required String token});
}
