// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

part of 'nearby_bloc.dart';

/// Specific server-side business rule preventing Nearby access.
enum NearbyBlockedReason {
  /// The intent is no longer active.
  intentNotActive,

  /// The user is already in an active group.
  alreadyInGroup,

  /// The user must accept updated legal terms first.
  legalAcceptanceRequired,

  /// The user must complete onboarding first.
  onboardingIncomplete,
}

/// States emitted by [NearbyBloc].
@freezed
sealed class NearbyState with _$NearbyState {
  /// Before [NearbyStarted] has been processed.
  const factory NearbyState.initial() = NearbyInitial;

  /// Initial load is in flight.
  const factory NearbyState.loading({required RadiusM radiusM}) = NearbyLoading;

  /// No people found yet while auto-widening at [radiusM] (< 500 m).
  const factory NearbyState.scanning({required RadiusM radiusM}) =
      NearbyScanning;

  /// Reached 500 m with nobody nearby yet; keeps listening for live updates.
  const factory NearbyState.nobodyNearby() = NearbyNobodyNearby;

  /// One or more nearby people are visible at [radiusM], sorted by priority.
  const factory NearbyState.loaded({
    required List<NearbyPerson> people,
    required RadiusM radiusM,
  }) = NearbyLoaded;

  /// User has no live intent (`INTENT_REQUIRED`).
  const factory NearbyState.intentRequired() = NearbyIntentRequired;

  /// No network connectivity.
  const factory NearbyState.offline() = NearbyOffline;

  /// Server is waking up or unavailable.
  const factory NearbyState.serverWaking() = NearbyServerWaking;

  /// Blocked by a domain rule or onboarding/legal gate.
  const factory NearbyState.blocked(NearbyBlockedReason reason) = NearbyBlocked;

  /// Any other API or unexpected failure.
  const factory NearbyState.failure(AppFailure failure) = NearbyFailure;
}
