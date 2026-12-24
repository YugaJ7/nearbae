// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';
import 'package:nearbae/features/requests/domain/requests_repository.dart';
import 'package:nearbae/features/requests/presentation/cubit/outgoing_requests_cubit.dart';

part 'incoming_request_cubit.freezed.dart';

/// States emitted by [IncomingRequestCubit].
@freezed
sealed class IncomingRequestState with _$IncomingRequestState {
  /// Before [IncomingRequestCubit.load] starts.
  const factory IncomingRequestState.initial() = IncomingRequestInitial;

  /// Fetching the request snapshot.
  const factory IncomingRequestState.loading() = IncomingRequestLoading;

  /// Request is pending and counting down.
  const factory IncomingRequestState.loaded({
    required JoinRequest request,
    required Duration remaining,
    @Default(false) bool isActing,
    AppFailure? actionFailure,
  }) = IncomingRequestLoaded;

  /// Request was accepted. [isNew] is `false` when it already was on opening
  /// (an old inbox row): open the group without replaying the match screen.
  const factory IncomingRequestState.accepted({
    required String groupId,
    @Default(true) bool isNew,
  }) = IncomingRequestAccepted;

  /// Request was declined by the user; return to `/nearby`.
  const factory IncomingRequestState.declined() = IncomingRequestDeclined;

  /// Request expired or was cancelled before response.
  const factory IncomingRequestState.expired() = IncomingRequestExpired;

  /// Failed to load the request snapshot.
  const factory IncomingRequestState.failure(AppFailure failure) =
      IncomingRequestFailure;
}

/// Manages the incoming request screen: snapshot load, 1-second countdown,
/// realtime `request.updated` handling, and droppable Accept / Decline actions.
@injectable
final class IncomingRequestCubit extends Cubit<IncomingRequestState> {
  /// Creates an [IncomingRequestCubit].
  IncomingRequestCubit(this._repository, this._realtimeClient)
    : _now = (() => DateTime.now().toUtc()),
      _periodicTimer = Timer.periodic,
      super(const IncomingRequestState.initial());

  /// Creates an [IncomingRequestCubit] with injectable clock/timer for tests.
  @visibleForTesting
  IncomingRequestCubit.forTesting(
    this._repository,
    this._realtimeClient, {
    RequestNowClock? now,
    RequestPeriodicTimerFactory? periodicTimer,
  }) : _now = now ?? (() => DateTime.now().toUtc()),
       _periodicTimer = periodicTimer ?? Timer.periodic,
       super(const IncomingRequestState.initial());

  final RequestsRepository _repository;
  final RealtimeClient _realtimeClient;
  final RequestNowClock _now;
  final RequestPeriodicTimerFactory _periodicTimer;

  StreamSubscription<RequestUpdatedEvent>? _updatedSub;
  Timer? _tickTimer;
  String? _requestId;

  /// Loads [requestId] from REST and starts the live countdown.
  Future<void> load(String requestId) async {
    _requestId = requestId;
    _subscribe();
    emit(const IncomingRequestState.loading());

    final result = await _repository.getRequest(requestId);
    // A live update may have settled the request while it was loading.
    if (isClosed || state is! IncomingRequestLoading) return;

    switch (result) {
      case Ok(:final value):
        _applyLoadedSnapshot(value);
      case Err(:final error):
        // Old requests are deleted, also when their group closes.
        if (error case ApiFailure(
          code: 'REQUEST_EXPIRED' || 'REQUEST_NOT_PENDING' || 'NOT_FOUND',
        )) {
          emit(const IncomingRequestState.expired());
        } else {
          emit(IncomingRequestState.failure(error));
        }
    }
  }

  /// Accepts the currently loaded incoming request (droppable while acting).
  Future<void> accept() async {
    final current = state;
    if (current is! IncomingRequestLoaded || current.isActing) return;
    emit(current.copyWith(isActing: true, actionFailure: null));

    final result = await _repository.acceptRequest(current.request.id);
    if (isClosed) return;

    switch (result) {
      case Ok(:final value):
        _stopTimer();
        emit(IncomingRequestState.accepted(groupId: value.groupId));
      case Err(:final error):
        if (error case ApiFailure(
          code: 'REQUEST_EXPIRED' || 'REQUEST_NOT_PENDING',
        )) {
          _stopTimer();
          emit(const IncomingRequestState.expired());
        } else if (state case final IncomingRequestLoaded latest) {
          emit(latest.copyWith(isActing: false, actionFailure: error));
        }
    }
  }

  /// Declines the currently loaded incoming request (droppable while acting).
  Future<void> decline() async {
    final current = state;
    if (current is! IncomingRequestLoaded || current.isActing) return;
    emit(current.copyWith(isActing: true, actionFailure: null));

    final result = await _repository.declineRequest(current.request.id);
    if (isClosed) return;

    switch (result) {
      case Ok():
        _stopTimer();
        emit(const IncomingRequestState.declined());
      case Err(:final error):
        if (error case ApiFailure(
          code: 'REQUEST_EXPIRED' || 'REQUEST_NOT_PENDING',
        )) {
          _stopTimer();
          emit(const IncomingRequestState.expired());
        } else if (state case final IncomingRequestLoaded latest) {
          emit(latest.copyWith(isActing: false, actionFailure: error));
        }
    }
  }

  void _applyLoadedSnapshot(JoinRequest request) {
    if (request.status == RequestStatus.accepted && request.groupId != null) {
      _stopTimer();
      emit(
        IncomingRequestState.accepted(groupId: request.groupId!, isNew: false),
      );
      return;
    }
    if (request.status != RequestStatus.pending) {
      _stopTimer();
      emit(const IncomingRequestState.expired());
      return;
    }
    final remaining = _remainingFor(request, _now());
    if (remaining <= Duration.zero) {
      _stopTimer();
      emit(const IncomingRequestState.expired());
      return;
    }
    emit(IncomingRequestState.loaded(request: request, remaining: remaining));
    _startTimer();
  }

  void _subscribe() {
    _updatedSub ??= _realtimeClient.requestUpdated.listen((event) {
      final data = event.data;
      if (data.requestId.value != _requestId) return;
      switch (data.status) {
        case RtRequestUpdatedStatusKnown(:final value):
          switch (value) {
            case RtRequestUpdatedStatusValue.accepted:
              final groupId = data.groupId?.value;
              if (groupId != null) {
                _stopTimer();
                emit(IncomingRequestState.accepted(groupId: groupId));
              }
            case RtRequestUpdatedStatusValue.declined:
              _stopTimer();
              emit(const IncomingRequestState.declined());
            case RtRequestUpdatedStatusValue.expired:
            case RtRequestUpdatedStatusValue.cancelled:
              _stopTimer();
              emit(const IncomingRequestState.expired());
          }
        case RtRequestUpdatedStatusUnknown():
          break;
      }
    });
  }

  void _startTimer() {
    _tickTimer ??= _periodicTimer(const Duration(seconds: 1), (_) {
      if (isClosed) return;
      final current = state;
      if (current is! IncomingRequestLoaded) {
        _stopTimer();
        return;
      }
      final rem = _remainingFor(current.request, _now());
      if (rem <= Duration.zero) {
        _stopTimer();
        emit(const IncomingRequestState.expired());
      } else {
        emit(current.copyWith(remaining: rem));
      }
    });
  }

  void _stopTimer() {
    _tickTimer?.cancel();
    _tickTimer = null;
  }

  static Duration _remainingFor(JoinRequest request, DateTime nowUtc) {
    final adjustedNow = nowUtc.add(request.clockSkew);
    final diff = request.expiresAt.difference(adjustedNow);
    return diff.isNegative ? Duration.zero : diff;
  }

  @override
  Future<void> close() async {
    _stopTimer();
    await _updatedSub?.cancel();
    await super.close();
  }
}
