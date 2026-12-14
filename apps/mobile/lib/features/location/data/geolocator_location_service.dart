import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/location/data/geolocator_adapter.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';

/// [LocationService] backed by `geolocator` via [GeolocatorAdapter].
@LazySingleton(as: LocationService)
final class GeolocatorLocationService implements LocationService {
  new(this._geolocator);

  final GeolocatorAdapter _geolocator;

  static const _settings = LocationSettings(
    accuracy: LocationAccuracy.high,
    timeLimit: Duration(seconds: 15),
  );

  @override
  Future<LocationFix> currentFix() async {
    final enabled = await _geolocator.isLocationServiceEnabled();
    if (!enabled) return const LocationServiceOff();

    var permission = await _geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _geolocator.requestPermission();
    }

    switch (permission) {
      case LocationPermission.denied:
      case LocationPermission.unableToDetermine:
        return const LocationDenied();
      case LocationPermission.deniedForever:
        return const LocationDeniedForever();
      case LocationPermission.whileInUse:
      case LocationPermission.always:
        break;
    }

    try {
      final position = await _geolocator.getCurrentPosition(
        locationSettings: _settings,
      );
      return LocationFixed(
        GeoPoint.rounded(position.latitude, position.longitude),
      );
    } on TimeoutException {
      return const LocationTimeout();
    } on LocationServiceDisabledException {
      return const LocationServiceOff();
    } on PermissionDeniedException {
      return const LocationDenied();
    }
  }

  @override
  Future<bool> openAppSettings() => _geolocator.openAppSettings();

  @override
  Future<bool> openLocationSettings() => _geolocator.openLocationSettings();
}
