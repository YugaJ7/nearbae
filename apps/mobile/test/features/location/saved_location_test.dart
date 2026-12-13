import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/saved_location.dart';

void main() {
  group('SavedLocation', () {
    test('round-trips JSON with landmark and UTC timestamp', () {
      final savedAt = DateTime.utc(2026, 12, 14, 1, 30);
      final location = SavedLocation(
        point: GeoPoint.rounded(28.633149, 77.446561),
        landmark: 'North Campus Gate',
        savedAt: savedAt,
      );

      final json = location.toJson();
      expect(json, <String, Object?>{
        'point': <String, Object?>{'lat': 28.6331, 'lng': 77.4466},
        'landmark': 'North Campus Gate',
        'savedAt': savedAt.toIso8601String(),
      });

      final decoded = SavedLocation.fromJson(json);
      expect(decoded, location);
    });

    test('round-trips JSON with null landmark', () {
      final savedAt = DateTime.utc(2026, 12, 14, 2);
      final location = SavedLocation(
        point: const GeoPoint(lat: 12.9716, lng: 77.5946),
        savedAt: savedAt,
      );

      expect(SavedLocation.fromJson(location.toJson()), location);
    });
  });

  group('LocationFix', () {
    test('equality and hashCode', () {
      const point = GeoPoint(lat: 28.6331, lng: 77.4465);
      expect(const LocationFixed(point), const LocationFixed(point));
      expect(
        const LocationFixed(point).hashCode,
        const LocationFixed(point).hashCode,
      );
      expect(const LocationServiceOff(), const LocationServiceOff());
      expect(
        const LocationServiceOff().hashCode,
        const LocationServiceOff().hashCode,
      );
      expect(const LocationDenied(), const LocationDenied());
      expect(const LocationDenied().hashCode, const LocationDenied().hashCode);
      expect(const LocationDeniedForever(), const LocationDeniedForever());
      expect(
        const LocationDeniedForever().hashCode,
        const LocationDeniedForever().hashCode,
      );
      expect(const LocationTimeout(), const LocationTimeout());
      expect(
        const LocationTimeout().hashCode,
        const LocationTimeout().hashCode,
      );
    });

    test('LocationFixed.toString redacts coordinates', () {
      const fix = LocationFixed(GeoPoint(lat: 28.6331, lng: 77.4465));
      expect(fix.toString(), 'LocationFixed(<redacted>)');
      expect(fix.toString(), isNot(contains('28.6331')));
    });
  });
}
