import 'package:nearbae/features/location/domain/location_fix.dart';

/// Domain contract for reading device location without leaking platform APIs.
abstract interface class LocationService {
  /// Returns the current device position rounded to 4 decimals, or why a fix
  /// could not be obtained.
  Future<LocationFix> currentFix();

  /// Opens the app's system settings screen.
  Future<bool> openAppSettings();

  /// Opens the device's location settings screen.
  Future<bool> openLocationSettings();
}
