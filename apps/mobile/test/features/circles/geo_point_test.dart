import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';

void main() {
  group('GeoPoint', () {
    test('rounded rounds coordinates to 4 decimal places', () {
      final point = GeoPoint.rounded(28.633149, 77.446561);
      expect(point.lat, 28.6331);
      expect(point.lng, 77.4466);
    });

    test('rounded handles negative coordinates', () {
      final point = GeoPoint.rounded(-12.34567, -77.12344);
      expect(point.lat, -12.3457);
      expect(point.lng, -77.1234);
    });

    test('toQuery formats as lat,lng with 4 decimals', () {
      final point = GeoPoint.rounded(28.63, 77.4);
      expect(point.toQuery(), '28.6300,77.4000');
    });

    test('toJson and fromJson round-trip with 4 dp rounding', () {
      const raw = GeoPoint(lat: 28.633149, lng: 77.446561);
      final json = raw.toJson();
      expect(json, <String, Object?>{'lat': 28.6331, 'lng': 77.4466});

      final decoded = GeoPoint.fromJson(json);
      expect(decoded, const GeoPoint(lat: 28.6331, lng: 77.4466));
    });

    test('equality and hashCode compare lat and lng', () {
      const a = GeoPoint(lat: 28.6331, lng: 77.4465);
      const b = GeoPoint(lat: 28.6331, lng: 77.4465);
      const c = GeoPoint(lat: 28.6332, lng: 77.4465);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
    });

    test('toString redacts coordinates', () {
      const point = GeoPoint(lat: 28.6331, lng: 77.4465);
      expect(point.toString(), 'GeoPoint(<redacted>)');
      expect(point.toString(), isNot(contains('28.6331')));
      expect(point.toString(), isNot(contains('77.4465')));
    });
  });
}
