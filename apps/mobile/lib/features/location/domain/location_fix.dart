import 'package:meta/meta.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';

/// Outcome of requesting the device's current location.
@immutable
sealed class LocationFix {
  const new();
}

/// A position was obtained and rounded to 4 decimal places (ADR 0030).
final class LocationFixed extends LocationFix {
  const new(this.point);

  final GeoPoint point;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocationFixed && other.point == point);

  @override
  int get hashCode => Object.hash(LocationFixed, point);

  @override
  String toString() => 'LocationFixed(<redacted>)';
}

/// Device location services (GPS / network location) are turned off.
final class LocationServiceOff extends LocationFix {
  const new();

  @override
  bool operator ==(Object other) => other is LocationServiceOff;

  @override
  int get hashCode => (LocationServiceOff).hashCode;
}

/// Location permission was denied (can still ask again).
final class LocationDenied extends LocationFix {
  const new();

  @override
  bool operator ==(Object other) => other is LocationDenied;

  @override
  int get hashCode => (LocationDenied).hashCode;
}

/// Location permission was permanently denied; user must enable it in settings.
final class LocationDeniedForever extends LocationFix {
  const new();

  @override
  bool operator ==(Object other) => other is LocationDeniedForever;

  @override
  int get hashCode => (LocationDeniedForever).hashCode;
}

/// Getting a position fix timed out.
final class LocationTimeout extends LocationFix {
  const new();

  @override
  bool operator ==(Object other) => other is LocationTimeout;

  @override
  int get hashCode => (LocationTimeout).hashCode;
}
