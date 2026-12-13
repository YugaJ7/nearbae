// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';

part 'request_circle_cubit.freezed.dart';

/// Validation error for the circle name field (2–60 chars trimmed).
enum CircleNameError { empty, tooShort, tooLong }

/// Validation error for the circle city field (2–40 chars trimmed).
enum CircleCityError { empty, tooShort, tooLong }

/// Validation error for the optional landmark field (≤80 chars trimmed).
enum CircleLandmarkError { tooLong }

/// Submission / location status for [RequestCircleCubit].
@freezed
sealed class RequestCircleStatus with _$RequestCircleStatus {
  /// User is editing the form.
  const factory RequestCircleStatus.editing() = RequestCircleEditing;

  /// Reading the device's current location fix.
  const factory RequestCircleStatus.fixingLocation() =
      RequestCircleFixingLocation;

  /// Submitting the new circle request.
  const factory RequestCircleStatus.submitting() = RequestCircleSubmitting;

  /// Circle request succeeded and returned the created [circle].
  const factory RequestCircleStatus.created(MyCircle circle) =
      RequestCircleCreated;

  /// Request was rate-limited (`THROTTLED`).
  const factory RequestCircleStatus.throttled(AppFailure failure) =
      RequestCircleThrottled;

  /// Request failed with another [AppFailure].
  const factory RequestCircleStatus.failure(AppFailure failure) =
      RequestCircleFailure;
}

/// Form state for requesting a new circle.
@freezed
abstract class RequestCircleState with _$RequestCircleState {
  /// Creates a [RequestCircleState].
  const factory RequestCircleState({
    @Default('') String name,
    @Default(CircleType.hostel) CircleType type,
    @Default('') String city,
    @Default('') String landmark,
    @Default(false) bool womenOnly,
    GeoPoint? point,
    LocationFix? locationIssue,
    @Default(false) bool showErrors,
    @Default(RequestCircleStatus.editing()) RequestCircleStatus status,
  }) = _RequestCircleState;

  const RequestCircleState._();

  /// Validation error for [name], or `null` when valid.
  CircleNameError? get nameError {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return CircleNameError.empty;
    if (trimmed.length < 2) return CircleNameError.tooShort;
    if (trimmed.length > 60) return CircleNameError.tooLong;
    return null;
  }

  /// Validation error for [city], or `null` when valid.
  CircleCityError? get cityError {
    final trimmed = city.trim();
    if (trimmed.isEmpty) return CircleCityError.empty;
    if (trimmed.length < 2) return CircleCityError.tooShort;
    if (trimmed.length > 40) return CircleCityError.tooLong;
    return null;
  }

  /// Validation error for [landmark], or `null` when valid.
  CircleLandmarkError? get landmarkError {
    if (landmark.trim().length > 80) return CircleLandmarkError.tooLong;
    return null;
  }

  /// Whether a current-location fix is still required.
  bool get locationMissing => point == null;

  /// Whether all required form fields and location are valid.
  bool get isValid =>
      nameError == null &&
      cityError == null &&
      landmarkError == null &&
      !locationMissing;
}

/// Manages form state, current-location capture, and circle creation.
@injectable
final class RequestCircleCubit extends Cubit<RequestCircleState> {
  /// Creates a [RequestCircleCubit].
  RequestCircleCubit(this._circlesRepository, this._locationService)
    : super(const RequestCircleState());

  final CirclesRepository _circlesRepository;
  final LocationService _locationService;
  bool _isSubmitting = false;
  bool _isLocating = false;

  /// Updates the circle name input.
  void nameChanged(String value) => emit(state.copyWith(name: value));

  /// Updates the selected [CircleType].
  void typeChanged(CircleType type) => emit(state.copyWith(type: type));

  /// Updates the city input.
  void cityChanged(String value) => emit(state.copyWith(city: value));

  /// Updates the optional landmark input.
  void landmarkChanged(String value) => emit(state.copyWith(landmark: value));

  /// Updates the women-only flag.
  void womenOnlyChanged({required bool value}) =>
      emit(state.copyWith(womenOnly: value));

  /// Captures the device's current location via [LocationService].
  Future<void> useCurrentLocation() async {
    if (_isLocating || _isSubmitting) return;

    _isLocating = true;
    emit(
      state.copyWith(
        locationIssue: null,
        status: const RequestCircleStatus.fixingLocation(),
      ),
    );
    try {
      final fix = await _locationService.currentFix();
      if (isClosed) return;
      switch (fix) {
        case LocationFixed(:final point):
          emit(
            state.copyWith(
              point: point,
              locationIssue: null,
              status: const RequestCircleStatus.editing(),
            ),
          );
        case LocationServiceOff() ||
            LocationDenied() ||
            LocationDeniedForever() ||
            LocationTimeout():
          emit(
            state.copyWith(
              locationIssue: fix,
              status: const RequestCircleStatus.editing(),
            ),
          );
      }
    } finally {
      _isLocating = false;
    }
  }

  /// Validates the form and submits the circle creation request.
  ///
  /// Drops concurrent calls while a submission is already in flight.
  Future<void> submit() async {
    if (_isSubmitting) return;

    emit(state.copyWith(showErrors: true));
    if (!state.isValid) return;

    final trimmedLandmark = state.landmark.trim();
    final draft = NewCircle(
      name: state.name.trim(),
      type: state.type,
      city: state.city.trim(),
      womenOnly: state.womenOnly,
      point: state.point!,
      landmark: trimmedLandmark.isEmpty ? null : trimmedLandmark,
    );

    _isSubmitting = true;
    emit(state.copyWith(status: const RequestCircleStatus.submitting()));
    try {
      final result = await _circlesRepository.create(draft);
      if (isClosed) return;
      switch (result) {
        case Ok<MyCircle, AppFailure>(:final value):
          emit(state.copyWith(status: RequestCircleStatus.created(value)));
        case Err<MyCircle, AppFailure>(:final error):
          if (error is ApiFailure && error.code == 'THROTTLED') {
            emit(state.copyWith(status: RequestCircleStatus.throttled(error)));
          } else {
            emit(state.copyWith(status: RequestCircleStatus.failure(error)));
          }
      }
    } finally {
      _isSubmitting = false;
    }
  }
}
