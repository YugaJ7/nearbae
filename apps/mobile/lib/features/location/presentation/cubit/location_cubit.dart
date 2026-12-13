// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/domain/saved_location.dart';

part 'location_cubit.freezed.dart';

/// Status of requesting or saving the device's location.
@freezed
sealed class LocationStatus with _$LocationStatus {
  /// Idle state with no active fix request.
  const factory LocationStatus.idle() = LocationIdle;

  /// Requesting the device's current location fix.
  const factory LocationStatus.fixing() = LocationFixing;

  /// Obtained a location fix rounded to 4 decimal places.
  const factory LocationStatus.fixed(GeoPoint point) = LocationStatusFixed;

  /// Saved a [SavedLocation] snapshot on device.
  const factory LocationStatus.saved(SavedLocation location) =
      LocationStatusSaved;

  /// Device location services are turned off.
  const factory LocationStatus.serviceOff() = LocationStatusServiceOff;

  /// Location permission was denied (can ask again).
  const factory LocationStatus.denied() = LocationStatusDenied;

  /// Location permission was permanently denied.
  const factory LocationStatus.deniedForever() = LocationStatusDeniedForever;

  /// Obtaining a location fix timed out.
  const factory LocationStatus.timeout() = LocationStatusTimeout;
}

/// Persisted location state (ADR 0030: device-only, 4 dp).
///
/// [toString] never includes coordinates.
@freezed
abstract class LocationState with _$LocationState {
  /// Creates a [LocationState].
  const factory LocationState({
    SavedLocation? savedLocation,
    GeoPoint? pendingPoint,
    @Default('') String landmark,
    @Default(false) bool skipped,
    @Default(LocationStatus.idle()) LocationStatus status,
  }) = _LocationState;

  const LocationState._();

  /// Whether a location snapshot has been saved on device.
  bool get hasLocation => savedLocation != null;

  /// Whether the user may leave location onboarding (saved or skipped).
  bool get canContinue => hasLocation || skipped;

  @override
  String toString() =>
      'LocationState(hasLocation: $hasLocation, '
      'skipped: $skipped, '
      'hasPendingPoint: ${pendingPoint != null}, '
      'status: ${status.runtimeType})';
}

/// Manages requesting, labeling, and locally persisting the user's location
/// (ADR 0030: device-only, rounded to 4 decimal places).
@injectable
final class LocationCubit extends HydratedCubit<LocationState> {
  /// Creates a [LocationCubit].
  LocationCubit(this._locationService) : super(const LocationState());

  static const String _savedLocationKey = 'savedLocation';
  static const String _skippedKey = 'skipped';

  final LocationService _locationService;
  bool _isFixing = false;

  /// Whether a [SavedLocation] is currently stored on device.
  bool get hasLocation => state.hasLocation;

  /// Whether the user has skipped location onboarding.
  bool get skipped => state.skipped;

  /// Whether the user may leave location onboarding (saved or skipped).
  bool get canContinue => state.canContinue;

  /// Marks location onboarding as skipped and persists the choice on device.
  void skip() => emit(state.copyWith(skipped: true));

  /// Clears saved location, skipped flag, and persisted hydrated storage.
  @override
  Future<void> clear() async {
    emit(const LocationState());
    await super.clear();
  }

  /// Requests the device's current location fix.
  ///
  /// Drops concurrent calls while a fix request is already in flight.
  Future<void> requestFix() async {
    if (_isFixing) return;

    _isFixing = true;
    emit(state.copyWith(status: const LocationStatus.fixing()));
    try {
      final fix = await _locationService.currentFix();
      if (isClosed) return;
      switch (fix) {
        case LocationFixed(:final point):
          final rounded = GeoPoint.rounded(point.lat, point.lng);
          emit(
            state.copyWith(
              pendingPoint: rounded,
              status: LocationStatus.fixed(rounded),
            ),
          );
        case LocationServiceOff():
          emit(state.copyWith(status: const LocationStatus.serviceOff()));
        case LocationDenied():
          emit(state.copyWith(status: const LocationStatus.denied()));
        case LocationDeniedForever():
          emit(state.copyWith(status: const LocationStatus.deniedForever()));
        case LocationTimeout():
          emit(state.copyWith(status: const LocationStatus.timeout()));
      }
    } finally {
      _isFixing = false;
    }
  }

  /// Updates the optional landmark label input.
  void landmarkChanged(String value) => emit(state.copyWith(landmark: value));

  /// Saves the latest fix (or updates the landmark of an existing saved
  /// location) to hydrated device storage.
  void save() {
    final point = state.pendingPoint ?? state.savedLocation?.point;
    if (point == null) return;

    final trimmed = state.landmark.trim();
    final location = SavedLocation(
      point: GeoPoint.rounded(point.lat, point.lng),
      landmark: trimmed.isEmpty ? null : trimmed,
      savedAt: DateTime.now().toUtc(),
    );
    emit(
      state.copyWith(
        savedLocation: location,
        pendingPoint: null,
        landmark: trimmed,
        skipped: false,
        status: LocationStatus.saved(location),
      ),
    );
  }

  /// Opens location settings when services are off, otherwise app settings.
  Future<bool> openSettings() {
    if (state.status is LocationStatusServiceOff) {
      return _locationService.openLocationSettings();
    }
    return _locationService.openAppSettings();
  }

  @override
  LocationState? fromJson(Map<String, dynamic> json) {
    final rawSkipped = json[_skippedKey];
    final skipped = rawSkipped is bool && rawSkipped;
    final raw = json[_savedLocationKey];
    if (raw is! Map) return LocationState(skipped: skipped);

    try {
      final restored = SavedLocation.fromJson(Map<String, Object?>.from(raw));
      return LocationState(
        savedLocation: restored,
        landmark: restored.landmark ?? '',
        skipped: skipped,
        status: LocationStatus.saved(restored),
      );
    } on Object {
      return LocationState(skipped: skipped);
    }
  }

  @override
  Map<String, dynamic>? toJson(LocationState state) => <String, dynamic>{
    _savedLocationKey: state.savedLocation?.toJson(),
    _skippedKey: state.skipped,
  };
}
