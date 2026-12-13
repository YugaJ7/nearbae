import 'package:meta/meta.dart';

/// Device coordinate rounded to 4 decimal places (~11 m) before leaving the
/// location service (ADR 0030).
///
/// [toString] redacts the values so coordinates are never accidentally logged.
@immutable
final class GeoPoint {
  /// Creates a [GeoPoint] from already-rounded or raw coordinates.
  const new({required this.lat, required this.lng});

  /// Creates a [GeoPoint] rounded to 4 decimal places.
  factory rounded(double lat, double lng) =>
      GeoPoint(lat: _round4(lat), lng: _round4(lng));

  /// Deserializes a [GeoPoint] from JSON, rounding to 4 decimal places.
  factory fromJson(Map<String, Object?> json) => GeoPoint.rounded(
    (json['lat']! as num).toDouble(),
    (json['lng']! as num).toDouble(),
  );

  final double lat;
  final double lng;

  /// Formats this point as the `lat,lng` query parameter expected by the API.
  String toQuery() => '${lat.toStringAsFixed(4)},${lng.toStringAsFixed(4)}';

  /// Serializes this point to JSON, rounded to 4 decimal places.
  Map<String, Object?> toJson() => <String, Object?>{
    'lat': _round4(lat),
    'lng': _round4(lng),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeoPoint && other.lat == lat && other.lng == lng);

  @override
  int get hashCode => Object.hash(lat, lng);

  @override
  String toString() => 'GeoPoint(<redacted>)';
}

double _round4(double value) => (value * 10000).round() / 10000;
