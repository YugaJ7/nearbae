// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/config/app_env.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/dev/data/dev_seed_repository.dart';
import 'package:nearbae/features/dev/domain/location_override.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';

part 'dev_menu_cubit.freezed.dart';

/// Transient feedback emitted by [DevMenuCubit] for snackbars.
@freezed
sealed class DevMenuFeedback with _$DevMenuFeedback {
  /// Seeded [count] fake neighbours on the local server.
  const factory DevMenuFeedback.seeded(int count) = DevMenuSeeded;

  /// Cleared all seeded neighbours on the local server.
  const factory DevMenuFeedback.cleared() = DevMenuCleared;

  /// Saved a fixed location override.
  const factory DevMenuFeedback.overrideSaved() = DevMenuOverrideSaved;

  /// Cleared the fixed location override.
  const factory DevMenuFeedback.overrideCleared() = DevMenuOverrideCleared;

  /// Entered coordinates were invalid or out of range.
  const factory DevMenuFeedback.invalidCoordinates() =
      DevMenuInvalidCoordinates;

  /// Could not obtain a GPS fix for seeding.
  const factory DevMenuFeedback.locationUnavailable() =
      DevMenuLocationUnavailable;

  /// Seed endpoint returned 403 (requires admin + ENABLE_DEV_ROUTES).
  const factory DevMenuFeedback.forbidden403() = DevMenuForbidden403;

  /// Any other seed API or unexpected failure.
  const factory DevMenuFeedback.failure(AppFailure failure) = DevMenuFailure;
}

/// State for [DevMenuCubit].
///
/// [toString] never includes coordinates.
@freezed
abstract class DevMenuState with _$DevMenuState {
  /// Creates a [DevMenuState].
  const factory DevMenuState({
    required String apiBaseUrl,
    required RealtimeConnectionState socketState,
    GeoPoint? overridePoint,
    @Default(false) bool isBusy,
    DevMenuFeedback? feedback,
  }) = _DevMenuState;

  const DevMenuState._();

  /// Whether a fixed location override is currently active.
  bool get hasOverride => overridePoint != null;

  @override
  String toString() =>
      'DevMenuState(apiBaseUrl: $apiBaseUrl, '
      'socketState: $socketState, '
      'hasOverride: $hasOverride, '
      'isBusy: $isBusy)';
}

/// Manages debug/profile-only developer tools: API/socket status, location
/// override, and local seed/clear actions.
@injectable
final class DevMenuCubit extends Cubit<DevMenuState> {
  /// Creates a [DevMenuCubit].
  DevMenuCubit(
    AppEnv env,
    this._realtimeClient,
    this._locationOverride,
    this._locationService,
    this._devSeedRepository,
  ) : super(
        DevMenuState(
          apiBaseUrl: env.apiBaseUrl,
          socketState: _realtimeClient.currentState,
          overridePoint: _locationOverride.current,
        ),
      ) {
    _connectionSub = _realtimeClient.connectionState.listen((socketState) {
      if (!isClosed) {
        emit(state.copyWith(socketState: socketState));
      }
    });
  }

  final RealtimeClient _realtimeClient;
  final LocationOverride _locationOverride;
  final LocationService _locationService;
  final DevSeedRepository _devSeedRepository;

  StreamSubscription<RealtimeConnectionState>? _connectionSub;

  /// Parses [latText] and [lngText] and updates [LocationOverride].
  void setLocationOverride({required String latText, required String lngText}) {
    final lat = double.tryParse(latText.trim());
    final lng = double.tryParse(lngText.trim());
    if (lat == null ||
        lng == null ||
        !lat.isFinite ||
        !lng.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180) {
      emit(
        state.copyWith(feedback: const DevMenuFeedback.invalidCoordinates()),
      );
      return;
    }
    final point = GeoPoint.rounded(lat, lng);
    _locationOverride.set(point);
    emit(
      state.copyWith(
        overridePoint: _locationOverride.current,
        feedback: const DevMenuFeedback.overrideSaved(),
      ),
    );
  }

  /// Clears any active [LocationOverride].
  void clearLocationOverride() {
    _locationOverride.clear();
    emit(
      state.copyWith(
        overridePoint: null,
        feedback: const DevMenuFeedback.overrideCleared(),
      ),
    );
  }

  /// Seeds 5 fake neighbours around the active override or a fresh GPS fix.
  Future<void> seedFivePeople() async {
    if (state.isBusy) return;
    emit(state.copyWith(isBusy: true, feedback: null));
    try {
      final GeoPoint point;
      final override = _locationOverride.current;
      if (override != null) {
        point = override;
      } else {
        final fix = await _locationService.currentFix();
        if (isClosed) return;
        if (fix is! LocationFixed) {
          emit(
            state.copyWith(
              isBusy: false,
              feedback: const DevMenuFeedback.locationUnavailable(),
            ),
          );
          return;
        }
        point = fix.point;
      }

      final result = await _devSeedRepository.seed(at: point);
      if (isClosed) return;
      switch (result) {
        case Ok<int, AppFailure>(:final value):
          emit(
            state.copyWith(
              isBusy: false,
              feedback: DevMenuFeedback.seeded(value),
            ),
          );
        case Err<int, AppFailure>(:final error):
          emit(state.copyWith(isBusy: false, feedback: _mapFailure(error)));
      }
    } finally {
      if (!isClosed && state.isBusy) {
        emit(state.copyWith(isBusy: false));
      }
    }
  }

  /// Clears all seeded users and intents from the local server.
  Future<void> clearSeed() async {
    if (state.isBusy) return;
    emit(state.copyWith(isBusy: true, feedback: null));
    try {
      final result = await _devSeedRepository.clear();
      if (isClosed) return;
      switch (result) {
        case Ok<void, AppFailure>():
          emit(
            state.copyWith(
              isBusy: false,
              feedback: const DevMenuFeedback.cleared(),
            ),
          );
        case Err<void, AppFailure>(:final error):
          emit(state.copyWith(isBusy: false, feedback: _mapFailure(error)));
      }
    } finally {
      if (!isClosed && state.isBusy) {
        emit(state.copyWith(isBusy: false));
      }
    }
  }

  DevMenuFeedback _mapFailure(AppFailure failure) {
    if (failure is ApiFailure && failure.statusCode == 403) {
      return const DevMenuFeedback.forbidden403();
    }
    return DevMenuFeedback.failure(failure);
  }

  @override
  Future<void> close() async {
    await _connectionSub?.cancel();
    _connectionSub = null;
    await super.close();
  }
}
