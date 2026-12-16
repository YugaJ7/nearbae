// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart' hide IntentStatus;
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';

part 'live_intent_cubit.freezed.dart';

/// Clock returning the current timestamp.
typedef NowClock = DateTime Function();

/// Factory creating a periodic [Timer].
typedef PeriodicTimerFactory = Timer Function(
  Duration period,
  void Function(Timer timer) callback,
);

/// Why a live intent ended.
enum LiveIntentEndReason {
  /// The 30-minute TTL elapsed.
  expired,

  /// Stopped by the user or system-cancelled.
  cancelled,

  /// Matched into an active group.
  matched,
}

/// Specific server-side business rule preventing a live-intent action.
enum LiveIntentBlockedReason {
  /// The intent is no longer active.
  intentNotActive,

  /// The user is already in an active group.
  alreadyInGroup,

  /// The user must accept updated legal terms first.
  legalAcceptanceRequired,

  /// The user must complete onboarding first.
  onboardingIncomplete,
}

/// States emitted by [LiveIntentCubit].
@freezed
sealed class LiveIntentState with _$LiveIntentState {
  /// Before the initial `current()` load has started.
  const factory LiveIntentState.initial() = LiveIntentInitial;

  /// Loading the current live intent.
  const factory LiveIntentState.loading() = LiveIntentLoading;

  /// No live intent is currently active.
  const factory LiveIntentState.none() = LiveIntentNone;

  /// An active live intent with live countdown [timeLeft].
  const factory LiveIntentState.active({
    required LiveIntent intent,
    required Duration timeLeft,
    int? expiringMinutesLeft,
    @Default(false) bool isActing,

    /// Last `stop()`/`renew()` failure that did not end the intent (offline,
    /// server waking, …). The strip and countdown stay; the page shows it.
    AppFailure? actionFailure,
  }) = LiveIntentActive;

  /// The intent ended due to expiry, cancellation, or matching.
  const factory LiveIntentState.ended({
    required LiveIntentEndReason reason,
    LiveIntent? intent,
    String? groupId,
  }) = LiveIntentEnded;

  /// No network connectivity.
  const factory LiveIntentState.offline() = LiveIntentOffline;

  /// Server is waking up or unavailable.
  const factory LiveIntentState.serverWaking() = LiveIntentServerWaking;

  /// Blocked by a domain rule or onboarding/legal gate.
  const factory LiveIntentState.blocked(LiveIntentBlockedReason reason) =
      LiveIntentBlocked;

  /// Any other API or unexpected failure.
  const factory LiveIntentState.failure(AppFailure failure) = LiveIntentFailure;
}

/// Manages the live-intent strip: loading `current()`, 1 s countdown ticks,
/// realtime `intent.updated` events, and `stop()` / `renew()` actions.
@injectable
final class LiveIntentCubit extends Cubit<LiveIntentState> {
  /// Creates a [LiveIntentCubit].
  LiveIntentCubit(this._intentRepository, this._realtimeClient)
    : _now = DateTime.now,
      _periodicTimer = Timer.periodic,
      super(const LiveIntentState.initial());

  /// Creates a [LiveIntentCubit] with injectable clock and timer for tests.
  @visibleForTesting
  LiveIntentCubit.forTesting(
    this._intentRepository,
    this._realtimeClient, {
    NowClock? now,
    PeriodicTimerFactory? periodicTimer,
  }) : _now = now ?? DateTime.now,
       _periodicTimer = periodicTimer ?? Timer.periodic,
       super(const LiveIntentState.initial());

  /// Countdown tick interval.
  static const Duration tickInterval = Duration(seconds: 1);

  final IntentRepository _intentRepository;
  final RealtimeClient _realtimeClient;
  final NowClock _now;
  final PeriodicTimerFactory _periodicTimer;

  StreamSubscription<IntentUpdatedEvent>? _intentUpdatedSub;
  Timer? _tickTimer;
  bool _acting = false;

  /// Loads the current live intent and starts listening to `intent.updated`.
  Future<void> load() async {
    _ensureSubscribed();
    emit(const LiveIntentState.loading());

    final result = await _intentRepository.current();
    if (isClosed) return;

    switch (result) {
      case Ok<LiveIntent?, AppFailure>(:final value):
        if (value == null) {
          _cancelTicker();
          emit(const LiveIntentState.none());
          return;
        }
        _applyLoadedIntent(value);
      case Err<LiveIntent?, AppFailure>(:final error):
        _cancelTicker();
        emit(_mapFailure(error));
    }
  }

  /// Sets an already-known [intent] (for example right after posting) and
  /// starts the countdown ticker and realtime listener.
  void setIntent(LiveIntent intent) {
    _ensureSubscribed();
    _applyLoadedIntent(intent);
  }

  /// Cancels the active live intent.
  ///
  /// Drops concurrent calls while another `stop()` or `renew()` is in flight.
  Future<void> stop() async {
    if (_acting) return;
    final current = state;
    if (current is! LiveIntentActive) return;

    _acting = true;
    emit(current.copyWith(isActing: true, actionFailure: null));
    try {
      final result = await _intentRepository.stop(current.intent.id);
      if (isClosed) return;
      switch (result) {
        case Ok<void, AppFailure>():
          _cancelTicker();
          emit(
            LiveIntentState.ended(
              reason: LiveIntentEndReason.cancelled,
              intent: current.intent,
            ),
          );
        case Err<void, AppFailure>(:final error):
          emit(_mapActionFailure(error, current));
      }
    } finally {
      _acting = false;
    }
  }

  /// Extends the active live intent by 30 minutes.
  ///
  /// Drops concurrent calls while another `stop()` or `renew()` is in flight.
  Future<void> renew() async {
    if (_acting) return;
    final current = state;
    if (current is! LiveIntentActive) return;

    _acting = true;
    emit(current.copyWith(isActing: true, actionFailure: null));
    try {
      final result = await _intentRepository.renew(current.intent.id);
      if (isClosed) return;
      switch (result) {
        case Ok<LiveIntent, AppFailure>(:final value):
          _applyLoadedIntent(value);
        case Err<LiveIntent, AppFailure>(:final error):
          emit(_mapActionFailure(error, current));
      }
    } finally {
      _acting = false;
    }
  }

  void _ensureSubscribed() {
    _intentUpdatedSub ??= _realtimeClient.intentUpdated.listen(
      _onIntentUpdated,
    );
  }

  void _applyLoadedIntent(LiveIntent intent) {
    switch (intent.status) {
      case IntentStatus.active:
        final timeLeft = _remainingFor(intent.expiresAt);
        if (timeLeft <= Duration.zero) {
          _cancelTicker();
          emit(
            LiveIntentState.ended(
              reason: LiveIntentEndReason.expired,
              intent: intent,
            ),
          );
          return;
        }
        emit(LiveIntentState.active(intent: intent, timeLeft: timeLeft));
        _startTicker();
      case IntentStatus.expired:
        _cancelTicker();
        emit(
          LiveIntentState.ended(
            reason: LiveIntentEndReason.expired,
            intent: intent,
          ),
        );
      case IntentStatus.cancelled:
        _cancelTicker();
        emit(
          LiveIntentState.ended(
            reason: LiveIntentEndReason.cancelled,
            intent: intent,
          ),
        );
      case IntentStatus.matched:
        _cancelTicker();
        emit(
          LiveIntentState.ended(
            reason: LiveIntentEndReason.matched,
            intent: intent,
            groupId: intent.groupId,
          ),
        );
    }
  }

  void _onIntentUpdated(IntentUpdatedEvent event) {
    if (isClosed) return;
    final current = state;
    if (current is! LiveIntentActive) return;
    if (event.data.intentId.value != current.intent.id) return;

    final data = event.data;
    switch (data.op) {
      case RtIntentUpdatedOpKnown(:final value):
        switch (value) {
          case RtIntentUpdatedOpValue.renewed:
            final updatedIntent = current.intent.copyWith(
              expiresAt: data.expiresAt,
              status: IntentStatus.active,
            );
            final timeLeft = _remainingFor(data.expiresAt);
            emit(
              current.copyWith(
                intent: updatedIntent,
                timeLeft: timeLeft,
                expiringMinutesLeft: null,
              ),
            );
            _startTicker();
          case RtIntentUpdatedOpValue.expiring:
            final updatedIntent = current.intent.copyWith(
              expiresAt: data.expiresAt,
            );
            emit(
              current.copyWith(
                intent: updatedIntent,
                timeLeft: _remainingFor(data.expiresAt),
                expiringMinutesLeft: data.minutesLeft,
              ),
            );
          case RtIntentUpdatedOpValue.expired:
            _cancelTicker();
            emit(
              LiveIntentState.ended(
                reason: LiveIntentEndReason.expired,
                intent: current.intent,
              ),
            );
          case RtIntentUpdatedOpValue.cancelled:
            _cancelTicker();
            emit(
              LiveIntentState.ended(
                reason: LiveIntentEndReason.cancelled,
                intent: current.intent,
              ),
            );
          case RtIntentUpdatedOpValue.matched:
            _cancelTicker();
            emit(
              LiveIntentState.ended(
                reason: LiveIntentEndReason.matched,
                intent: current.intent,
                groupId: data.groupId?.value,
              ),
            );
        }
      case RtIntentUpdatedOpUnknown():
        break;
    }
  }

  void _startTicker() {
    _cancelTicker();
    _tickTimer = _periodicTimer(tickInterval, (_) {
      if (isClosed) return;
      final current = state;
      if (current is! LiveIntentActive) {
        _cancelTicker();
        return;
      }
      final timeLeft = _remainingFor(current.intent.expiresAt);
      if (timeLeft <= Duration.zero) {
        _cancelTicker();
        emit(
          LiveIntentState.ended(
            reason: LiveIntentEndReason.expired,
            intent: current.intent,
          ),
        );
        return;
      }
      emit(current.copyWith(timeLeft: timeLeft));
    });
  }

  Duration _remainingFor(DateTime expiresAt) {
    final diff = expiresAt.toUtc().difference(_now().toUtc());
    return diff.isNegative ? Duration.zero : diff;
  }

  void _cancelTicker() {
    _tickTimer?.cancel();
    _tickTimer = null;
  }

  LiveIntentState _mapActionFailure(AppFailure error, LiveIntentActive prior) {
    final mapped = _mapFailure(error);
    if (mapped is LiveIntentBlocked &&
        mapped.reason == LiveIntentBlockedReason.intentNotActive) {
      _cancelTicker();
      return mapped;
    }
    // Transient or unrelated failures keep the live intent and its countdown.
    return prior.copyWith(isActing: false, actionFailure: error);
  }

  LiveIntentState _mapFailure(AppFailure failure) => switch (failure) {
    NetworkFailure() => const LiveIntentState.offline(),
    ServerUnavailableFailure() => const LiveIntentState.serverWaking(),
    ApiFailure(:final code) => switch (code) {
      'INTENT_NOT_ACTIVE' => const LiveIntentState.blocked(
        LiveIntentBlockedReason.intentNotActive,
      ),
      'ALREADY_IN_GROUP' => const LiveIntentState.blocked(
        LiveIntentBlockedReason.alreadyInGroup,
      ),
      'LEGAL_ACCEPTANCE_REQUIRED' => const LiveIntentState.blocked(
        LiveIntentBlockedReason.legalAcceptanceRequired,
      ),
      'ONBOARDING_INCOMPLETE' => const LiveIntentState.blocked(
        LiveIntentBlockedReason.onboardingIncomplete,
      ),
      _ => LiveIntentState.failure(failure),
    },
    AuthFailure() || UnknownFailure() => LiveIntentState.failure(failure),
  };

  @override
  Future<void> close() async {
    _cancelTicker();
    await _intentUpdatedSub?.cancel();
    _intentUpdatedSub = null;
    await super.close();
  }
}
