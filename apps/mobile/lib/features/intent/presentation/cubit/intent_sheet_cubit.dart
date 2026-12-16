// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/dev/domain/location_override.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/domain/saved_location.dart';

part 'intent_sheet_cubit.freezed.dart';

/// Why a fresh location fix could not be obtained before posting.
enum LocationFixFailureReason {
  /// Device location services are turned off.
  serviceOff,

  /// Location permission was denied.
  denied,

  /// Location permission was permanently denied.
  deniedForever,

  /// Obtaining a fresh fix timed out.
  timeout,
}

/// Specific server-side business rule preventing intent submission.
enum IntentSheetBlockedReason {
  /// The user already has an active intent.
  intentAlreadyActive,

  /// The edited intent is no longer active.
  intentNotActive,

  /// The user is already in an active group.
  alreadyInGroup,

  /// The user must accept updated legal terms first.
  legalAcceptanceRequired,

  /// The user must complete onboarding first.
  onboardingIncomplete,
}

/// Submission and validation status for [IntentSheetCubit].
@freezed
sealed class IntentSheetStatus with _$IntentSheetStatus {
  /// Editing the form.
  const factory IntentSheetStatus.editing() = IntentSheetEditing;

  /// Client-side form validation failed.
  const factory IntentSheetStatus.invalid({
    @Default(false) bool itemNameInvalid,
    @Default(false) bool amountInvalid,
    @Default(false) bool cartValueInvalid,
    @Default(false) bool thresholdInvalid,
    @Default(false) bool deliveryFeeInvalid,
  }) = IntentSheetInvalid;

  /// Acquiring a fresh device location fix.
  const factory IntentSheetStatus.fixingLocation() = IntentSheetFixingLocation;

  /// Fresh fix failed; offering the user's [savedLocation] as fallback.
  const factory IntentSheetStatus.savedLocationFallback(
    SavedLocation savedLocation,
  ) = IntentSheetSavedLocationFallback;

  /// Fresh fix failed and no saved location is available.
  const factory IntentSheetStatus.locationFailed(
    LocationFixFailureReason reason,
  ) = IntentSheetLocationFailed;

  /// Submitting the intent to the API.
  const factory IntentSheetStatus.submitting() = IntentSheetSubmitting;

  /// Intent was created or updated.
  const factory IntentSheetStatus.submitted(LiveIntent intent) =
      IntentSheetSubmitted;

  /// Location-write rate limit hit; retry after [retryAfterS] seconds.
  const factory IntentSheetStatus.throttled(int retryAfterS) =
      IntentSheetThrottled;

  /// No network connectivity.
  const factory IntentSheetStatus.offline() = IntentSheetOffline;

  /// Server is waking up or unavailable.
  const factory IntentSheetStatus.serverWaking() = IntentSheetServerWaking;

  /// Blocked by a domain rule or onboarding/legal gate.
  const factory IntentSheetStatus.blocked(IntentSheetBlockedReason reason) =
      IntentSheetBlocked;

  /// Any other API or unexpected failure.
  const factory IntentSheetStatus.failure(AppFailure failure) =
      IntentSheetFailure;
}

/// Form and submission state for posting or editing a live intent.
///
/// [toString] never includes coordinates.
@freezed
abstract class IntentSheetState with _$IntentSheetState {
  /// Creates an [IntentSheetState].
  const factory IntentSheetState({
    @Default(IntentMode.needItem) IntentMode mode,
    @Default(DeliveryPlatform.blinkit) DeliveryPlatform platform,
    @Default('') String itemName,
    int? amountInr,
    int? cartValueInr,
    int? freeDeliveryThresholdInr,
    int? deliveryFeeInr,
    @Default('') String landmark,
    @Default(RadiusM.m50) RadiusM radiusM,
    String? editingIntentId,
    @Default(false) bool moveLocation,
    SavedLocation? savedLocation,
    @Default(IntentSheetStatus.editing()) IntentSheetStatus status,
  }) = _IntentSheetState;

  const IntentSheetState._();

  /// Whether the sheet is editing an existing intent.
  bool get isEditing => editingIntentId != null;

  @override
  String toString() =>
      'IntentSheetState(mode: $mode, platform: $platform, '
      'isEditing: $isEditing, moveLocation: $moveLocation, '
      'hasSavedLocation: ${savedLocation != null}, '
      'status: ${status.runtimeType})';
}

/// Manages form state, validation, location fix fallback, and submission for
/// creating or editing a live intent.
@injectable
final class IntentSheetCubit extends Cubit<IntentSheetState> {
  /// Creates an [IntentSheetCubit].
  IntentSheetCubit(
    this._intentRepository,
    this._locationService, [
    this._locationOverride,
  ]) : _fixTimeout = defaultFixTimeout,
       super(const IntentSheetState());

  /// Creates an [IntentSheetCubit] with an injectable [fixTimeout] for tests.
  @visibleForTesting
  IntentSheetCubit.forTesting(
    this._intentRepository,
    this._locationService, {
    Duration? fixTimeout,
  }) : _locationOverride = null,
       _fixTimeout = fixTimeout ?? defaultFixTimeout,
       super(const IntentSheetState());

  /// Maximum time to wait for a fresh device location fix.
  static const Duration defaultFixTimeout = Duration(seconds: 10);

  /// Minimum allowed item name length after trimming.
  static const int minItemNameLength = 1;

  /// Maximum allowed item name length after trimming.
  static const int maxItemNameLength = 60;

  /// Minimum allowed item amount in INR.
  static const int minAmountInr = 1;

  /// Maximum allowed item amount in INR.
  static const int maxAmountInr = 100000;

  final IntentRepository _intentRepository;
  final LocationService _locationService;
  final LocationOverride? _locationOverride;
  final Duration _fixTimeout;
  bool _inFlight = false;

  /// Initializes the sheet for creating a new intent.
  void initForCreate({
    IntentMode mode = IntentMode.needItem,
    SavedLocation? savedLocation,
  }) {
    emit(
      IntentSheetState(
        mode: mode,
        savedLocation: savedLocation,
        landmark: savedLocation?.landmark ?? '',
      ),
    );
  }

  /// Initializes the sheet for editing an existing [intent].
  void initForEdit(LiveIntent intent, {SavedLocation? savedLocation}) {
    emit(
      IntentSheetState(
        mode: intent.mode,
        platform: intent.platform,
        itemName: intent.itemName,
        amountInr: intent.amountInr,
        cartValueInr: intent.cartValueInr,
        freeDeliveryThresholdInr: intent.freeDeliveryThresholdInr,
        deliveryFeeInr: intent.deliveryFeeInr,
        landmark: intent.landmark ?? '',
        radiusM: intent.radiusM,
        editingIntentId: intent.id,
        savedLocation: savedLocation,
      ),
    );
  }

  /// Updates the intent mode.
  void setMode(IntentMode mode) => emit(
    state.copyWith(mode: mode, status: const IntentSheetStatus.editing()),
  );

  /// Updates the delivery platform.
  void setPlatform(DeliveryPlatform platform) => emit(
    state.copyWith(
      platform: platform,
      status: const IntentSheetStatus.editing(),
    ),
  );

  /// Updates the item name.
  void setItemName(String itemName) => emit(
    state.copyWith(
      itemName: itemName,
      status: const IntentSheetStatus.editing(),
    ),
  );

  /// Updates the item amount in INR.
  void setAmountInr(int? amountInr) => emit(
    state.copyWith(
      amountInr: amountInr,
      status: const IntentSheetStatus.editing(),
    ),
  );

  /// Updates the optional cart value in INR.
  void setCartValueInr(int? cartValueInr) => emit(
    state.copyWith(
      cartValueInr: cartValueInr,
      status: const IntentSheetStatus.editing(),
    ),
  );

  /// Updates the optional free-delivery threshold in INR.
  void setFreeDeliveryThresholdInr(int? thresholdInr) => emit(
    state.copyWith(
      freeDeliveryThresholdInr: thresholdInr,
      status: const IntentSheetStatus.editing(),
    ),
  );

  /// Updates the optional delivery fee in INR.
  void setDeliveryFeeInr(int? feeInr) => emit(
    state.copyWith(
      deliveryFeeInr: feeInr,
      status: const IntentSheetStatus.editing(),
    ),
  );

  /// Updates the optional landmark label.
  void setLandmark(String landmark) => emit(
    state.copyWith(
      landmark: landmark,
      status: const IntentSheetStatus.editing(),
    ),
  );

  /// Updates the scan radius.
  void setRadiusM(RadiusM radiusM) => emit(
    state.copyWith(radiusM: radiusM, status: const IntentSheetStatus.editing()),
  );

  /// Sets whether an edit should also update the intent's location.
  void setMoveLocation(bool moveLocation) => emit(
    state.copyWith(
      moveLocation: moveLocation,
      status: const IntentSheetStatus.editing(),
    ),
  );

  /// Updates the locally saved location available as fallback.
  void setSavedLocation(SavedLocation? savedLocation) =>
      emit(state.copyWith(savedLocation: savedLocation));

  /// Validates and submits the form.
  ///
  /// Drops concurrent calls while a submission or fix is in flight.
  Future<void> submit({SavedLocation? savedLocation}) async {
    if (_inFlight) return;

    final effectiveSaved = savedLocation ?? state.savedLocation;
    if (savedLocation != null && savedLocation != state.savedLocation) {
      emit(state.copyWith(savedLocation: savedLocation));
    }

    if (!_validateAndEmit()) return;

    final editingId = state.editingIntentId;
    if (editingId != null && !state.moveLocation) {
      await _runSubmit(
        () => _intentRepository.update(
          editingId,
          _buildDraft(const GeoPoint(lat: 0, lng: 0)),
        ),
      );
      return;
    }

    _inFlight = true;
    emit(
      const IntentSheetState(status: IntentSheetStatus.fixingLocation())
          .copyWith(
            mode: state.mode,
            platform: state.platform,
            itemName: state.itemName,
            amountInr: state.amountInr,
            cartValueInr: state.cartValueInr,
            freeDeliveryThresholdInr: state.freeDeliveryThresholdInr,
            deliveryFeeInr: state.deliveryFeeInr,
            landmark: state.landmark,
            radiusM: state.radiusM,
            editingIntentId: state.editingIntentId,
            moveLocation: state.moveLocation,
            savedLocation: effectiveSaved,
          ),
    );
    try {
      final fix = await _getFixWithTimeout();
      if (isClosed) return;

      switch (fix) {
        case LocationFixed(:final point):
          await _submitWithPoint(point);
        case LocationServiceOff():
          _handleFixFailure(
            LocationFixFailureReason.serviceOff,
            effectiveSaved,
          );
        case LocationDenied():
          _handleFixFailure(LocationFixFailureReason.denied, effectiveSaved);
        case LocationDeniedForever():
          _handleFixFailure(
            LocationFixFailureReason.deniedForever,
            effectiveSaved,
          );
        case LocationTimeout():
          _handleFixFailure(LocationFixFailureReason.timeout, effectiveSaved);
      }
    } finally {
      _inFlight = false;
    }
  }

  /// Confirms posting or moving with the offered [SavedLocation].
  ///
  /// Drops concurrent calls while a submission is in flight.
  Future<void> confirmSavedLocation() async {
    if (_inFlight) return;
    final saved = switch (state.status) {
      IntentSheetSavedLocationFallback(:final savedLocation) => savedLocation,
      _ => state.savedLocation,
    };
    if (saved == null) return;
    if (!_validateAndEmit()) return;

    _inFlight = true;
    try {
      await _submitWithPoint(saved.point, fallbackLandmark: saved.landmark);
    } finally {
      _inFlight = false;
    }
  }

  Future<LocationFix> _getFixWithTimeout() async {
    if (!kReleaseMode) {
      final override = _locationOverride?.current;
      if (override != null) {
        return LocationFixed(override);
      }
    }
    try {
      return await _locationService.currentFix().timeout(_fixTimeout);
    } on TimeoutException {
      return const LocationTimeout();
    }
  }

  bool _validateAndEmit() {
    final trimmedName = state.itemName.trim();
    final itemNameInvalid =
        trimmedName.length < minItemNameLength ||
        trimmedName.length > maxItemNameLength;
    final amount = state.amountInr;
    final amountInvalid =
        amount == null || amount < minAmountInr || amount > maxAmountInr;
    final cartValueInvalid =
        state.cartValueInr != null && state.cartValueInr! < 0;
    final thresholdInvalid =
        state.freeDeliveryThresholdInr != null &&
        state.freeDeliveryThresholdInr! < 0;
    final deliveryFeeInvalid =
        state.deliveryFeeInr != null && state.deliveryFeeInr! < 0;

    if (itemNameInvalid ||
        amountInvalid ||
        cartValueInvalid ||
        thresholdInvalid ||
        deliveryFeeInvalid) {
      emit(
        state.copyWith(
          status: IntentSheetStatus.invalid(
            itemNameInvalid: itemNameInvalid,
            amountInvalid: amountInvalid,
            cartValueInvalid: cartValueInvalid,
            thresholdInvalid: thresholdInvalid,
            deliveryFeeInvalid: deliveryFeeInvalid,
          ),
        ),
      );
      return false;
    }
    return true;
  }

  void _handleFixFailure(
    LocationFixFailureReason reason,
    SavedLocation? savedLocation,
  ) {
    if (savedLocation != null) {
      emit(
        state.copyWith(
          status: IntentSheetStatus.savedLocationFallback(savedLocation),
        ),
      );
      return;
    }
    emit(state.copyWith(status: IntentSheetStatus.locationFailed(reason)));
  }

  Future<void> _submitWithPoint(
    GeoPoint point, {
    String? fallbackLandmark,
  }) async {
    final draft = _buildDraft(point, fallbackLandmark: fallbackLandmark);
    final editingId = state.editingIntentId;
    emit(state.copyWith(status: const IntentSheetStatus.submitting()));
    final result = editingId == null
        ? await _intentRepository.create(draft)
        : await _intentRepository.update(editingId, draft, moveLocation: true);
    if (isClosed) return;
    _emitResult(result);
  }

  Future<void> _runSubmit(
    Future<Result<LiveIntent, AppFailure>> Function() run,
  ) async {
    _inFlight = true;
    emit(state.copyWith(status: const IntentSheetStatus.submitting()));
    try {
      final result = await run();
      if (isClosed) return;
      _emitResult(result);
    } finally {
      _inFlight = false;
    }
  }

  IntentDraft _buildDraft(GeoPoint point, {String? fallbackLandmark}) {
    final trimmedLandmark = state.landmark.trim();
    final effectiveLandmark = trimmedLandmark.isNotEmpty
        ? trimmedLandmark
        : (fallbackLandmark != null && fallbackLandmark.trim().isNotEmpty
              ? fallbackLandmark.trim()
              : null);
    return IntentDraft(
      mode: state.mode,
      platform: state.platform,
      itemName: state.itemName.trim(),
      amountInr: state.amountInr!,
      cartValueInr: state.cartValueInr,
      freeDeliveryThresholdInr: state.freeDeliveryThresholdInr,
      deliveryFeeInr: state.deliveryFeeInr,
      radiusM: state.radiusM,
      location: point,
      landmark: effectiveLandmark,
    );
  }

  void _emitResult(Result<LiveIntent, AppFailure> result) {
    switch (result) {
      case Ok<LiveIntent, AppFailure>(:final value):
        emit(state.copyWith(status: IntentSheetStatus.submitted(value)));
      case Err<LiveIntent, AppFailure>(:final error):
        emit(state.copyWith(status: _mapFailure(error)));
    }
  }

  IntentSheetStatus _mapFailure(AppFailure failure) => switch (failure) {
    NetworkFailure() => const IntentSheetStatus.offline(),
    ServerUnavailableFailure() => const IntentSheetStatus.serverWaking(),
    ApiFailure(:final code, :final details) => switch (code) {
      'THROTTLED' => IntentSheetStatus.throttled(
        switch (details['retryAfterS']) {
          final num seconds => seconds.toInt(),
          final String seconds => int.tryParse(seconds) ?? 0,
          _ => 0,
        },
      ),
      'INTENT_ALREADY_ACTIVE' => const IntentSheetStatus.blocked(
        IntentSheetBlockedReason.intentAlreadyActive,
      ),
      'INTENT_NOT_ACTIVE' => const IntentSheetStatus.blocked(
        IntentSheetBlockedReason.intentNotActive,
      ),
      'ALREADY_IN_GROUP' => const IntentSheetStatus.blocked(
        IntentSheetBlockedReason.alreadyInGroup,
      ),
      'LEGAL_ACCEPTANCE_REQUIRED' => const IntentSheetStatus.blocked(
        IntentSheetBlockedReason.legalAcceptanceRequired,
      ),
      'ONBOARDING_INCOMPLETE' => const IntentSheetStatus.blocked(
        IntentSheetBlockedReason.onboardingIncomplete,
      ),
      _ => IntentSheetStatus.failure(failure),
    },
    AuthFailure() || UnknownFailure() => IntentSheetStatus.failure(failure),
  };
}
