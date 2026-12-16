// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

part of 'nearby_bloc.dart';

/// Events handled by [NearbyBloc].
@Freezed(copyWith: false)
sealed class NearbyEvent with _$NearbyEvent {
  /// Starts radar/list loading, auto-widening, and realtime/poll listening
  /// for [intentId].
  const factory NearbyEvent.started({
    required String intentId,
    @Default(RadiusM.m50) RadiusM initialRadius,
    @Default(GeoPoint(lat: 0, lng: 0)) GeoPoint at,
  }) = NearbyStarted;

  /// Refetches the nearby list (restartable).
  const factory NearbyEvent.refreshed() = NearbyRefreshed;

  /// Processes a `nearby.changed` realtime event (sequential).
  const factory NearbyEvent.realtimeReceived(NearbyChangedEvent event) =
      NearbyRealtimeReceived;

  /// Triggers the next auto-widen radius step (droppable).
  const factory NearbyEvent.widenTriggered() = NearbyWidenTriggered;

  /// Updates poll fallback state when realtime connection changes.
  const factory NearbyEvent.connectionChanged(RealtimeConnectionState state) =
      NearbyConnectionChanged;
}
