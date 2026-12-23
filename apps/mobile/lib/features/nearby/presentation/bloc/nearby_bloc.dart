// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart' hide NearbyPerson;
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae/features/nearby/data/nearby_mapper.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae/features/nearby/domain/nearby_repository.dart';

part 'nearby_bloc.freezed.dart';
part 'nearby_event.dart';
part 'nearby_state.dart';

/// Factory creating a one-shot [Timer].
typedef OneShotTimerFactory = Timer Function(
  Duration duration,
  void Function() callback,
);

/// Factory creating a periodic [Timer].
typedef NearbyPeriodicTimerFactory = Timer Function(
  Duration period,
  void Function(Timer timer) callback,
);

/// Manages the Nearby radar/list: initial fetch, 20 s auto-widening
/// (50 → 100 → 200 → 500 m), realtime `nearby.changed` updates, `onConnected`
/// resync, and 15 s poll fallback while the socket is not connected.
@injectable
final class NearbyBloc extends Bloc<NearbyEvent, NearbyState> {
  /// Creates a [NearbyBloc].
  NearbyBloc(
    this._nearbyRepository,
    this._intentRepository,
    this._realtimeClient,
  ) : _oneShotTimer = Timer.new,
      _periodicTimer = Timer.periodic,
      super(const NearbyState.initial()) {
    _registerHandlers();
  }

  /// Creates a [NearbyBloc] with injectable timers for tests.
  @visibleForTesting
  NearbyBloc.forTesting(
    this._nearbyRepository,
    this._intentRepository,
    this._realtimeClient, {
    OneShotTimerFactory? oneShotTimer,
    NearbyPeriodicTimerFactory? periodicTimer,
  }) : _oneShotTimer = oneShotTimer ?? Timer.new,
       _periodicTimer = periodicTimer ?? Timer.periodic,
       super(const NearbyState.initial()) {
    _registerHandlers();
  }

  /// Interval between auto-widen steps while the nearby list is empty.
  static const Duration widenInterval = Duration(seconds: 20);

  /// Poll interval while the realtime socket is not connected.
  static const Duration pollInterval = Duration(seconds: 15);

  final NearbyRepository _nearbyRepository;
  final IntentRepository _intentRepository;
  final RealtimeClient _realtimeClient;
  final OneShotTimerFactory _oneShotTimer;
  final NearbyPeriodicTimerFactory _periodicTimer;

  StreamSubscription<NearbyChangedEvent>? _nearbyChangedSub;
  StreamSubscription<void>? _onConnectedSub;
  StreamSubscription<RealtimeConnectionState>? _connectionStateSub;

  Timer? _widenTimer;
  Timer? _pollTimer;

  String? _intentId;
  RadiusM _radiusM = RadiusM.m50;

  final StreamController<LiveIntent> _intentWidenedController =
      StreamController<LiveIntent>.broadcast();

  /// The live intent after each automatic widen, so the live strip and a later
  /// Edit keep the widened range (ADR 0031) instead of the posted one.
  Stream<LiveIntent> get intentWidened => _intentWidenedController.stream;
  GeoPoint _at = const GeoPoint(lat: 0, lng: 0);
  List<NearbyPerson> _people = const [];

  void _registerHandlers() {
    on<NearbyStarted>(_onStarted, transformer: restartable());
    on<NearbyRefreshed>(_onRefreshed, transformer: restartable());
    on<NearbyRealtimeReceived>(_onRealtimeReceived, transformer: sequential());
    on<NearbyWidenTriggered>(_onWidenTriggered, transformer: droppable());
    on<NearbyConnectionChanged>(
      _onConnectionChanged,
      transformer: sequential(),
    );
  }

  Future<void> _onStarted(
    NearbyStarted event,
    Emitter<NearbyState> emit,
  ) async {
    _cancelWidenTimer();
    _intentId = event.intentId.isEmpty ? null : event.intentId;
    _radiusM = event.initialRadius;
    _at = event.at;
    _people = const [];

    _ensureSubscribed();
    _syncPolling(_realtimeClient.currentState);

    emit(NearbyState.loading(radiusM: _radiusM));
    await _fetchAndEmit(emit);
  }

  Future<void> _onRefreshed(
    NearbyRefreshed event,
    Emitter<NearbyState> emit,
  ) async {
    if (_intentId == null) return;
    await _fetchAndEmit(emit);
  }

  Future<void> _onRealtimeReceived(
    NearbyRealtimeReceived wrapper,
    Emitter<NearbyState> emit,
  ) async {
    if (_intentId == null) return;
    final data = wrapper.event.data;
    switch (data.op) {
      case RtNearbyOpKnown(:final value):
        switch (value) {
          case RtNearbyOpValue.added:
          case RtNearbyOpValue.updated:
            final apiPerson = data.person;
            if (apiPerson == null) return;
            final mapped = apiPerson.toDomain();
            final updated = List<NearbyPerson>.of(_people);
            final index = updated.indexWhere(
              (p) => p.intentId == mapped.intentId,
            );
            if (index >= 0) {
              updated[index] = mapped;
            } else {
              updated.add(mapped);
            }
            _people = _sortPeople(updated);
            _cancelWidenTimer();
            emit(NearbyState.loaded(people: _people, radiusM: _radiusM));
          case RtNearbyOpValue.removed:
            final targetId =
                data.intentId?.value ?? data.person?.intentId.value;
            if (targetId == null) return;
            _people = _sortPeople(
              _people.where((p) => p.intentId != targetId).toList(),
            );
            if (_people.isEmpty) {
              _emitEmptyAndScheduleWiden(emit);
            } else {
              emit(NearbyState.loaded(people: _people, radiusM: _radiusM));
            }
          case RtNearbyOpValue.resync:
            await _fetchAndEmit(emit);
        }
      case RtNearbyOpUnknown():
        break;
    }
  }

  Future<void> _onWidenTriggered(
    NearbyWidenTriggered event,
    Emitter<NearbyState> emit,
  ) async {
    final intentId = _intentId;
    if (intentId == null || _people.isNotEmpty) return;

    final next = _nextRadius(_radiusM);
    if (next == null) {
      emit(const NearbyState.nobodyNearby());
      return;
    }

    final widenResult = await _intentRepository.setRadius(intentId, next);
    if (isClosed) return;

    switch (widenResult) {
      case Ok<LiveIntent, AppFailure>(:final value):
        _radiusM = value.radiusM;
        _intentWidenedController.add(value);
        await _fetchAndEmit(emit);
      case Err<LiveIntent, AppFailure>(:final error):
        final mapped = _mapFailure(error);
        emit(mapped);
        // Keep widening after a transient failure: retry on the next tick.
        if (mapped is NearbyOffline || mapped is NearbyServerWaking) {
          _scheduleWidenTimer();
        }
    }
  }

  void _onConnectionChanged(
    NearbyConnectionChanged event,
    Emitter<NearbyState> emit,
  ) {
    _syncPolling(event.state);
  }

  Future<void> _fetchAndEmit(Emitter<NearbyState> emit) async {
    final result = await _nearbyRepository.list(
      radiusM: _radiusM.metres,
      at: _at,
    );
    if (isClosed) return;

    switch (result) {
      case Ok<List<NearbyPerson>, AppFailure>(:final value):
        _people = List<NearbyPerson>.unmodifiable(value);
        if (_people.isEmpty) {
          _emitEmptyAndScheduleWiden(emit);
        } else {
          _cancelWidenTimer();
          emit(NearbyState.loaded(people: _people, radiusM: _radiusM));
        }
      case Err<List<NearbyPerson>, AppFailure>(:final error):
        final mapped = _mapFailure(error);
        if (mapped is NearbyIntentRequired || mapped is NearbyBlocked) {
          _cancelWidenTimer();
          _cancelPollTimer();
        }
        emit(mapped);
    }
  }

  void _emitEmptyAndScheduleWiden(Emitter<NearbyState> emit) {
    if (_radiusM == RadiusM.m500) {
      _cancelWidenTimer();
      emit(const NearbyState.nobodyNearby());
      return;
    }
    emit(NearbyState.scanning(radiusM: _radiusM));
    _scheduleWidenTimer();
  }

  void _scheduleWidenTimer() {
    _cancelWidenTimer();
    _widenTimer = _oneShotTimer(widenInterval, () {
      _widenTimer = null;
      if (!isClosed) {
        add(const NearbyEvent.widenTriggered());
      }
    });
  }

  void _syncPolling(RealtimeConnectionState connectionState) {
    if (_intentId == null ||
        connectionState == RealtimeConnectionState.connected) {
      _cancelPollTimer();
      return;
    }
    _pollTimer ??= _periodicTimer(pollInterval, (_) {
      if (!isClosed) {
        add(const NearbyEvent.refreshed());
      }
    });
  }

  void _ensureSubscribed() {
    _nearbyChangedSub ??= _realtimeClient.nearbyChanged.listen((event) {
      if (!isClosed) {
        add(NearbyEvent.realtimeReceived(event));
      }
    });
    _onConnectedSub ??= _realtimeClient.onConnected.listen((_) {
      if (!isClosed) {
        add(const NearbyEvent.refreshed());
      }
    });
    _connectionStateSub ??= _realtimeClient.connectionState.listen((state) {
      if (!isClosed) {
        add(NearbyEvent.connectionChanged(state));
      }
    });
  }

  RadiusM? _nextRadius(RadiusM current) => switch (current) {
    RadiusM.m50 => RadiusM.m100,
    RadiusM.m100 => RadiusM.m200,
    RadiusM.m200 => RadiusM.m500,
    RadiusM.m500 => null,
  };

  List<NearbyPerson> _sortPeople(List<NearbyPerson> input) {
    final sorted = List<NearbyPerson>.of(input)
      ..sort((a, b) {
        if (a.closesMyGap != b.closesMyGap) {
          return a.closesMyGap ? -1 : 1;
        }
        final dist = a.distanceM.compareTo(b.distanceM);
        if (dist != 0) return dist;
        return b.createdAt.compareTo(a.createdAt);
      });
    return List<NearbyPerson>.unmodifiable(sorted);
  }

  NearbyState _mapFailure(AppFailure failure) => switch (failure) {
    NetworkFailure() => const NearbyState.offline(),
    ServerUnavailableFailure() => const NearbyState.serverWaking(),
    ApiFailure(:final code) => switch (code) {
      'INTENT_REQUIRED' => const NearbyState.intentRequired(),
      'INTENT_NOT_ACTIVE' => const NearbyState.blocked(
        NearbyBlockedReason.intentNotActive,
      ),
      'ALREADY_IN_GROUP' => const NearbyState.blocked(
        NearbyBlockedReason.alreadyInGroup,
      ),
      'LEGAL_ACCEPTANCE_REQUIRED' => const NearbyState.blocked(
        NearbyBlockedReason.legalAcceptanceRequired,
      ),
      'ONBOARDING_INCOMPLETE' => const NearbyState.blocked(
        NearbyBlockedReason.onboardingIncomplete,
      ),
      _ => NearbyState.failure(failure),
    },
    AuthFailure() || UnknownFailure() => NearbyState.failure(failure),
  };

  void _cancelWidenTimer() {
    _widenTimer?.cancel();
    _widenTimer = null;
  }

  void _cancelPollTimer() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  @override
  Future<void> close() async {
    _cancelWidenTimer();
    _cancelPollTimer();
    final cancels = <Future<void>>[
      if (_nearbyChangedSub != null) _nearbyChangedSub!.cancel(),
      if (_onConnectedSub != null) _onConnectedSub!.cancel(),
      if (_connectionStateSub != null) _connectionStateSub!.cancel(),
    ];
    _nearbyChangedSub = null;
    _onConnectedSub = null;
    _connectionStateSub = null;
    await Future.wait(cancels);
    await _intentWidenedController.close();
    await super.close();
  }
}
