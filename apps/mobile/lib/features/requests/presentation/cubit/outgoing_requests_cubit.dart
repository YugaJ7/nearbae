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
import 'package:nearbae/features/requests/data/requests_mapper.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';
import 'package:nearbae/features/requests/domain/requests_repository.dart';

part 'outgoing_requests_cubit.freezed.dart';

/// Clock returning the current UTC timestamp.
typedef RequestNowClock = DateTime Function();

/// Factory creating a periodic [Timer].
typedef RequestPeriodicTimerFactory = Timer Function(
  Duration period,
  void Function(Timer timer) callback,
);

/// An active outgoing request paired with its non-negative countdown.
@freezed
abstract class OutgoingRequestEntry with _$OutgoingRequestEntry {
  /// Creates an [OutgoingRequestEntry].
  const factory OutgoingRequestEntry({
    required JoinRequest request,
    required Duration remaining,
  }) = _OutgoingRequestEntry;
}

/// One-shot user-facing notice emitted by [OutgoingRequestsCubit].
@freezed
sealed class OutgoingRequestNotice with _$OutgoingRequestNotice {
  /// User already has 3 pending outgoing requests.
  const factory OutgoingRequestNotice.slotsFull() = OutgoingSlotsFullNotice;

  /// Request joined a hostless group immediately without waiting.
  const factory OutgoingRequestNotice.joinedGroup() = OutgoingJoinedGroupNotice;

  /// Receiver declined the request.
  const factory OutgoingRequestNotice.declined({required String name}) =
      OutgoingDeclinedNotice;

  /// Request expired before being answered.
  const factory OutgoingRequestNotice.expired({required String name}) =
      OutgoingExpiredNotice;

  /// API or network error during ask/cancel.
  const factory OutgoingRequestNotice.failure(AppFailure failure) =
      OutgoingFailureNotice;
}

/// State of outgoing join requests (up to 3 pending at once).
@freezed
abstract class OutgoingRequestsState with _$OutgoingRequestsState {
  /// Creates an [OutgoingRequestsState].
  const factory OutgoingRequestsState({
    @Default(<OutgoingRequestEntry>[]) List<OutgoingRequestEntry> pending,
    @Default(false) bool isSending,
    @Default(<String>{}) Set<String> cancellingIds,
    String? activeSheetRequestId,
    String? matchedGroupId,
    OutgoingRequestNotice? notice,
    @Default(false) bool showRequestEnded,
  }) = _OutgoingRequestsState;
}

/// Convenience getters on [OutgoingRequestsState].
extension OutgoingRequestsStateX on OutgoingRequestsState {
  /// The currently open request-sent sheet entry, if any.
  OutgoingRequestEntry? get activeSheetEntry {
    final id = activeSheetRequestId;
    if (id == null) return null;
    for (final entry in pending) {
      if (entry.request.id == id) return entry;
    }
    return null;
  }
}

/// Manages up to 3 concurrent outgoing join requests, 1-second countdowns,
/// cancellation, and realtime `request.updated` transitions.
@injectable
final class OutgoingRequestsCubit extends Cubit<OutgoingRequestsState> {
  /// Creates an [OutgoingRequestsCubit].
  OutgoingRequestsCubit(this._repository, this._realtimeClient)
    : _now = (() => DateTime.now().toUtc()),
      _periodicTimer = Timer.periodic,
      super(const OutgoingRequestsState()) {
    _subscribe();
  }

  /// Creates an [OutgoingRequestsCubit] with injectable clock/timer for tests.
  @visibleForTesting
  OutgoingRequestsCubit.forTesting(
    this._repository,
    this._realtimeClient, {
    RequestNowClock? now,
    RequestPeriodicTimerFactory? periodicTimer,
  }) : _now = now ?? (() => DateTime.now().toUtc()),
       _periodicTimer = periodicTimer ?? Timer.periodic,
       super(const OutgoingRequestsState()) {
    _subscribe();
  }

  /// Maximum number of concurrent pending outgoing requests.
  static const int maxPendingSlots = 3;

  final RequestsRepository _repository;
  final RealtimeClient _realtimeClient;
  final RequestNowClock _now;
  final RequestPeriodicTimerFactory _periodicTimer;

  StreamSubscription<RequestUpdatedEvent>? _updatedSub;
  StreamSubscription<void>? _connectedSub;
  Timer? _tickTimer;
  int _noticeSeq = 0;

  void _subscribe() {
    _updatedSub = _realtimeClient.requestUpdated.listen(_onRequestUpdated);
    _connectedSub = _realtimeClient.onConnected.listen((_) {
      unawaited(loadPending());
    });
  }

  /// Loads currently pending outgoing requests from REST.
  Future<void> loadPending() async {
    final result = await _repository.listPending(RequestDirection.outgoing);
    if (isClosed) return;
    if (result case Ok(:final value)) {
      final now = _now();
      final entries = <OutgoingRequestEntry>[];
      for (final req in value) {
        final remaining = _remainingFor(req, now);
        if (remaining > Duration.zero) {
          entries.add(OutgoingRequestEntry(request: req, remaining: remaining));
        }
      }
      emit(state.copyWith(pending: entries));
      _syncTimer();
    }
  }

  /// Sends a join request to [toIntentId].
  ///
  /// Blocks locally without calling the API if 3 requests are already pending
  /// or if a send is already in flight.
  Future<void> ask(String toIntentId) async {
    if (state.isSending) return;
    if (state.pending.length >= maxPendingSlots) {
      _noticeSeq++;
      emit(state.copyWith(notice: const OutgoingRequestNotice.slotsFull()));
      return;
    }

    emit(state.copyWith(isSending: true, notice: null));
    final result = await _repository.sendRequest(toIntentId);
    if (isClosed) return;

    switch (result) {
      case Ok(:final value):
        if (value.status == RequestStatus.accepted) {
          _noticeSeq++;
          emit(
            state.copyWith(
              isSending: false,
              pending: const [],
              activeSheetRequestId: null,
              matchedGroupId: value.groupId,
              notice: const OutgoingRequestNotice.joinedGroup(),
              showRequestEnded: false,
            ),
          );
          _syncTimer();
          return;
        }
        final remaining = _remainingFor(value, _now());
        final updated = [
          for (final entry in state.pending)
            if (entry.request.id != value.id) entry,
          OutgoingRequestEntry(request: value, remaining: remaining),
        ];
        emit(
          state.copyWith(
            isSending: false,
            pending: updated,
            activeSheetRequestId: value.id,
            showRequestEnded: false,
          ),
        );
        _syncTimer();
      case Err(:final error):
        _noticeSeq++;
        emit(
          state.copyWith(
            isSending: false,
            notice: OutgoingRequestNotice.failure(error),
          ),
        );
    }
  }

  /// Cancels the pending outgoing request [requestId].
  Future<void> cancel(String requestId) async {
    if (state.cancellingIds.contains(requestId)) return;
    emit(state.copyWith(cancellingIds: {...state.cancellingIds, requestId}));

    final result = await _repository.cancelRequest(requestId);
    if (isClosed) return;

    final nextCancelling = {...state.cancellingIds}..remove(requestId);
    switch (result) {
      case Ok():
        _removeRequest(requestId, cancellingIds: nextCancelling);
      case Err(:final error):
        if (error case ApiFailure(
          code: 'REQUEST_EXPIRED' || 'REQUEST_NOT_PENDING',
        )) {
          _removeRequest(requestId, cancellingIds: nextCancelling);
        } else {
          _noticeSeq++;
          emit(
            state.copyWith(
              cancellingIds: nextCancelling,
              notice: OutgoingRequestNotice.failure(error),
            ),
          );
        }
    }
  }

  /// Opens the request-sent bottom sheet for an existing pending [requestId].
  void openSheet(String requestId) {
    emit(state.copyWith(activeSheetRequestId: requestId));
  }

  /// Dismisses the request-sent bottom sheet without cancelling the request.
  void dismissSheet() {
    emit(state.copyWith(activeSheetRequestId: null));
  }

  /// Clears the last emitted [OutgoingRequestNotice].
  void clearNotice() {
    emit(state.copyWith(notice: null));
  }

  /// Dismisses the request-ended view and returns to the Nearby list.
  void acknowledgeRequestEnded() {
    emit(state.copyWith(showRequestEnded: false));
  }

  void _onRequestUpdated(RequestUpdatedEvent event) {
    final update = event.data.toDomain();
    final id = update.requestId;
    final matching = state.pending.where((e) => e.request.id == id).toList();
    if (matching.isEmpty) return;

    switch (update.status) {
      case RequestStatus.pending:
        break;
      case RequestStatus.accepted:
        emit(
          state.copyWith(
            pending: const [],
            activeSheetRequestId: null,
            matchedGroupId: update.groupId,
          ),
        );
        _syncTimer();
      case RequestStatus.declined:
        _noticeSeq++;
        _removeRequest(
          id,
          notice: OutgoingRequestNotice.declined(name: update.counterpartName),
          markEndedIfEmpty: true,
        );
      case RequestStatus.expired:
        _noticeSeq++;
        _removeRequest(
          id,
          notice: OutgoingRequestNotice.expired(name: update.counterpartName),
          markEndedIfEmpty: true,
        );
      case RequestStatus.cancelled:
        if (update.cancelReason == RequestCancelReason.groupJoined) {
          emit(state.copyWith(pending: const [], activeSheetRequestId: null));
          _syncTimer();
        } else {
          _removeRequest(id);
        }
    }
  }

  void _removeRequest(
    String requestId, {
    Set<String>? cancellingIds,
    OutgoingRequestNotice? notice,
    bool markEndedIfEmpty = false,
  }) {
    final nextPending = [
      for (final entry in state.pending)
        if (entry.request.id != requestId) entry,
    ];
    final nextSheetId = state.activeSheetRequestId == requestId
        ? null
        : state.activeSheetRequestId;
    emit(
      state.copyWith(
        pending: nextPending,
        cancellingIds: cancellingIds ?? state.cancellingIds,
        activeSheetRequestId: nextSheetId,
        notice: notice ?? state.notice,
        showRequestEnded:
            (markEndedIfEmpty && nextPending.isEmpty) || state.showRequestEnded,
      ),
    );
    _syncTimer();
  }

  void _syncTimer() {
    if (state.pending.isEmpty) {
      _tickTimer?.cancel();
      _tickTimer = null;
      return;
    }
    _tickTimer ??= _periodicTimer(const Duration(seconds: 1), (_) => _onTick());
  }

  void _onTick() {
    if (isClosed) return;
    final now = _now();
    final remainingList = <OutgoingRequestEntry>[];
    String? expiredName;
    var sheetClosed = false;

    for (final entry in state.pending) {
      final rem = _remainingFor(entry.request, now);
      if (rem <= Duration.zero) {
        expiredName ??= entry.request.to.name;
        if (state.activeSheetRequestId == entry.request.id) {
          sheetClosed = true;
        }
      } else {
        remainingList.add(entry.copyWith(remaining: rem));
      }
    }

    final seqBefore = _noticeSeq;
    if (expiredName != null) {
      _noticeSeq++;
    }

    emit(
      state.copyWith(
        pending: remainingList,
        activeSheetRequestId: sheetClosed ? null : state.activeSheetRequestId,
        notice: expiredName != null && _noticeSeq != seqBefore
            ? OutgoingRequestNotice.expired(name: expiredName)
            : state.notice,
        showRequestEnded:
            (expiredName != null && remainingList.isEmpty) ||
            state.showRequestEnded,
      ),
    );
    _syncTimer();
  }

  static Duration _remainingFor(JoinRequest request, DateTime nowUtc) {
    final adjustedNow = nowUtc.add(request.clockSkew);
    final diff = request.expiresAt.difference(adjustedNow);
    return diff.isNegative ? Duration.zero : diff;
  }

  @override
  Future<void> close() {
    _tickTimer?.cancel();
    _tickTimer = null;
    // Not awaited: subscription cancels complete in the root zone, and awaiting
    // them before `super.close()` stalls the close under fake-async tests.
    unawaited(_updatedSub?.cancel());
    unawaited(_connectedSub?.cancel());
    return super.close();
  }
}
