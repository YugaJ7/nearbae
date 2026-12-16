import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:injectable/injectable.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';

/// In-memory debug/profile location override used by the intent sheet and dev
/// seed tool instead of device GPS.
///
/// Always returns `null` in release builds and never includes coordinates in
/// [toString].
@lazySingleton
final class LocationOverride {
  /// Creates a [LocationOverride].
  // injectable_generator requires the explicit class constructor name.
  // ignore: unnecessary_type_name_in_constructor
  LocationOverride();

  GeoPoint? _current;

  /// Current overridden location, or `null` when GPS should be used or in
  /// release builds.
  GeoPoint? get current => kReleaseMode ? null : _current;

  /// Whether a location override is currently active.
  bool get isActive => current != null;

  /// Sets the overridden location (rounded to 4 decimal places) in debug and
  /// profile builds.
  void set(GeoPoint point) {
    if (kReleaseMode) return;
    _current = GeoPoint.rounded(point.lat, point.lng);
  }

  /// Clears any active location override.
  void clear() {
    _current = null;
  }

  @override
  String toString() => 'LocationOverride(isActive: $isActive)';
}
