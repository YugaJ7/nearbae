import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/location/data/geolocator_adapter.dart';
import 'package:nearbae/features/location/data/geolocator_location_service.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';

class _MockGeolocatorAdapter extends Mock implements GeolocatorAdapter;

Position _position(double lat, double lng) => Position(
  longitude: lng,
  latitude: lat,
  timestamp: DateTime.utc(2026, 12, 14),
  accuracy: 10,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

void main() {
  late _MockGeolocatorAdapter adapter;
  late GeolocatorLocationService service;

  setUp(() {
    adapter = _MockGeolocatorAdapter();
    service = GeolocatorLocationService(adapter);
  });

  group('currentFix', () {
    test('returns LocationServiceOff when service is disabled', () async {
      when(() => adapter.isLocationServiceEnabled())
          .thenAnswer((_) async => false);

      final fix = await service.currentFix();
      expect(fix, const LocationServiceOff());
      verifyNever(() => adapter.checkPermission());
    });

    test('requests permission when denied and returns rounded fix', () async {
      when(() => adapter.isLocationServiceEnabled())
          .thenAnswer((_) async => true);
      when(() => adapter.checkPermission())
          .thenAnswer((_) async => LocationPermission.denied);
      when(() => adapter.requestPermission())
          .thenAnswer((_) async => LocationPermission.whileInUse);
      when(
        () => adapter.getCurrentPosition(
          locationSettings: any(named: 'locationSettings'),
        ),
      ).thenAnswer((_) async => _position(28.633149, 77.446561));

      final fix = await service.currentFix();
      expect(fix, const LocationFixed(GeoPoint(lat: 28.6331, lng: 77.4466)));
      verify(() => adapter.requestPermission()).called(1);
    });

    test('returns LocationDenied when permission stays denied', () async {
      when(() => adapter.isLocationServiceEnabled())
          .thenAnswer((_) async => true);
      when(() => adapter.checkPermission())
          .thenAnswer((_) async => LocationPermission.denied);
      when(() => adapter.requestPermission())
          .thenAnswer((_) async => LocationPermission.denied);

      expect(await service.currentFix(), const LocationDenied());
    });

    test('returns LocationDenied when permission unableToDetermine', () async {
      when(() => adapter.isLocationServiceEnabled())
          .thenAnswer((_) async => true);
      when(() => adapter.checkPermission())
          .thenAnswer((_) async => LocationPermission.unableToDetermine);

      expect(await service.currentFix(), const LocationDenied());
    });

    test('returns LocationDeniedForever without prompting', () async {
      when(() => adapter.isLocationServiceEnabled())
          .thenAnswer((_) async => true);
      when(() => adapter.checkPermission())
          .thenAnswer((_) async => LocationPermission.deniedForever);

      expect(await service.currentFix(), const LocationDeniedForever());
      verifyNever(() => adapter.requestPermission());
    });

    test('returns LocationDeniedForever after requestPermission', () async {
      when(() => adapter.isLocationServiceEnabled())
          .thenAnswer((_) async => true);
      when(() => adapter.checkPermission())
          .thenAnswer((_) async => LocationPermission.denied);
      when(() => adapter.requestPermission())
          .thenAnswer((_) async => LocationPermission.deniedForever);

      expect(await service.currentFix(), const LocationDeniedForever());
    });

    test('does not prompt when permission is already always', () async {
      when(() => adapter.isLocationServiceEnabled())
          .thenAnswer((_) async => true);
      when(() => adapter.checkPermission())
          .thenAnswer((_) async => LocationPermission.always);
      when(
        () => adapter.getCurrentPosition(
          locationSettings: any(named: 'locationSettings'),
        ),
      ).thenAnswer((_) async => _position(12.971612, 77.594566));

      expect(
        await service.currentFix(),
        const LocationFixed(GeoPoint(lat: 12.9716, lng: 77.5946)),
      );
      verifyNever(() => adapter.requestPermission());
    });

    test('returns LocationTimeout on TimeoutException', () async {
      when(() => adapter.isLocationServiceEnabled())
          .thenAnswer((_) async => true);
      when(() => adapter.checkPermission())
          .thenAnswer((_) async => LocationPermission.whileInUse);
      when(
        () => adapter.getCurrentPosition(
          locationSettings: any(named: 'locationSettings'),
        ),
      ).thenThrow(TimeoutException('timed out'));

      expect(await service.currentFix(), const LocationTimeout());
    });

    test(
      'returns LocationServiceOff on LocationServiceDisabledException',
      () async {
        when(() => adapter.isLocationServiceEnabled())
            .thenAnswer((_) async => true);
        when(() => adapter.checkPermission())
            .thenAnswer((_) async => LocationPermission.whileInUse);
        when(
          () => adapter.getCurrentPosition(
            locationSettings: any(named: 'locationSettings'),
          ),
        ).thenThrow(const LocationServiceDisabledException());

        expect(await service.currentFix(), const LocationServiceOff());
      },
    );

    test('returns LocationDenied on PermissionDeniedException', () async {
      when(() => adapter.isLocationServiceEnabled())
          .thenAnswer((_) async => true);
      when(() => adapter.checkPermission())
          .thenAnswer((_) async => LocationPermission.whileInUse);
      when(
        () => adapter.getCurrentPosition(
          locationSettings: any(named: 'locationSettings'),
        ),
      ).thenThrow(const PermissionDeniedException('denied'));

      expect(await service.currentFix(), const LocationDenied());
    });
  });

  group('settings launchers', () {
    test('openAppSettings delegates to adapter', () async {
      when(() => adapter.openAppSettings()).thenAnswer((_) async => true);
      expect(await service.openAppSettings(), isTrue);
      verify(() => adapter.openAppSettings()).called(1);
    });

    test('openLocationSettings delegates to adapter', () async {
      when(() => adapter.openLocationSettings()).thenAnswer((_) async => false);
      expect(await service.openLocationSettings(), isFalse);
      verify(() => adapter.openLocationSettings()).called(1);
    });
  });
}
