// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/platform/upi_launcher.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/domain/group_change.dart';
import 'package:nearbae/features/group/domain/group_repository.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/ratings/domain/rating_prompt.dart';
import 'package:nearbae/features/ratings/domain/ratings_repository.dart';

part 'group_bloc.freezed.dart';
part 'group_event.dart';
part 'group_state.dart';

/// Manages a pooled order group's snapshot, realtime version sync, and all
/// host/joiner actions (ADR 0034, state-machines §3–§4).
///
/// [GroupEnded] is terminal: a refetch that resolves after the group ended
/// emits nothing, so a late response never brings a closed group back.
@injectable
final class GroupBloc extends Bloc<GroupEvent, GroupState> {
  /// Creates a [GroupBloc].
  GroupBloc(
    this._groupRepository,
    this._realtimeClient,
    this._upiLauncher,
    this._locationService,
    this._ratingsRepository,
  ) : super(const GroupState.loading()) {
    _registerHandlers();
  }

  final GroupRepository _groupRepository;
  final RealtimeClient _realtimeClient;
  final UpiLauncher _upiLauncher;
  final LocationService _locationService;
  final RatingsRepository _ratingsRepository;

  StreamSubscription<GroupChange>? _changesSub;
  StreamSubscription<void>? _onConnectedSub;

  String? _groupId;
  String? _currentUserId;
  Group? _group;

  void _registerHandlers() {
    on<GroupStarted>(_onStarted, transformer: restartable());
    on<GroupRefreshed>(_onRefreshed, transformer: restartable());
    on<GroupAppResumed>(_onAppResumed, transformer: restartable());
    on<GroupRealtimeReceived>(_onRealtimeReceived, transformer: restartable());

    on<GroupBecomeHostRequested>(_onBecomeHost, transformer: droppable());
    on<GroupMeetingPointSet>(_onSetMeetingPoint, transformer: droppable());
    on<GroupItemsSaved>(_onSaveItems, transformer: droppable());
    on<GroupPayUpiRequested>(_onPayUpi, transformer: droppable());
    on<GroupConfirmPaidRequested>(_onConfirmPaid, transformer: droppable());
    on<GroupPayCashRequested>(_onPayCash, transformer: droppable());
    on<GroupPaymentConfirmed>(_onConfirmPayment, transformer: droppable());
    on<GroupPaymentRejected>(_onRejectPayment, transformer: droppable());
    on<GroupPaymentReminded>(_onRemindPayment, transformer: droppable());
    on<GroupItemUnavailableMarked>(
      _onMarkItemUnavailable,
      transformer: droppable(),
    );
    on<GroupPlaceOrderRequested>(_onPlaceOrder, transformer: droppable());
    on<GroupReceivedMarked>(_onReceived, transformer: droppable());
    on<GroupLeaveRequested>(_onLeave, transformer: droppable());
    on<GroupCloseRequested>(_onClose, transformer: droppable());
    on<GroupFindMoreRequested>(_onFindMore, transformer: droppable());
    on<GroupTransientCleared>(_onClearTransient);
  }

  Future<void> _onStarted(GroupStarted event, Emitter<GroupState> emit) async {
    _groupId = event.groupId;
    _currentUserId = event.currentUserId;
    _group = null;
    _subscribe(event.groupId);
    emit(const GroupState.loading());
    await _fetchAndEmit(emit);
  }

  Future<void> _onRefreshed(
    GroupRefreshed event,
    Emitter<GroupState> emit,
  ) async {
    if (_groupId == null || _hasEnded) return;
    await _fetchAndEmit(emit);
  }

  Future<void> _onAppResumed(
    GroupAppResumed event,
    Emitter<GroupState> emit,
  ) async {
    if (_groupId == null || _hasEnded) return;
    await _fetchAndEmit(emit);
  }

  Future<void> _onRealtimeReceived(
    GroupRealtimeReceived event,
    Emitter<GroupState> emit,
  ) async {
    final change = event.change;
    if (_hasEnded || change.groupId != _groupId) return;

    if (change.deleted) {
      emit(
        GroupState.ended(
          closeReason: change.closeReason,
          ratingPromptId: change.ratingPromptId,
        ),
      );
      return;
    }

    final localVersion = _group?.version ?? 0;
    if (change.version <= localVersion) return;

    // Refetch the authoritative REST snapshot for any newer version.
    await _fetchAndEmit(emit);
  }

  Future<void> _onBecomeHost(
    GroupBecomeHostRequested event,
    Emitter<GroupState> emit,
  ) => _runGroupAction(
    GroupBusyAction.becomeHost,
    emit,
    _groupRepository.becomeHost,
  );

  Future<void> _onSetMeetingPoint(
    GroupMeetingPointSet event,
    Emitter<GroupState> emit,
  ) => _runGroupAction(
    GroupBusyAction.setMeetingPoint,
    emit,
    (groupId) => _groupRepository.setMeetingPoint(
      groupId,
      label: event.label,
      note: event.note,
    ),
  );

  Future<void> _onSaveItems(GroupItemsSaved event, Emitter<GroupState> emit) =>
      _runGroupAction(
        GroupBusyAction.saveItems,
        emit,
        (groupId) => _groupRepository.setMyItems(
          groupId,
          items: event.items,
          shareInr: event.shareInr,
        ),
      );

  Future<void> _onPayUpi(
    GroupPayUpiRequested event,
    Emitter<GroupState> emit,
  ) async {
    final ready = _readyState;
    final userId = _currentUserId;
    if (ready == null || userId == null) return;

    final group = ready.group;
    final hostId = group.hostId;
    final hostName = hostId == null ? null : group.me(hostId)?.firstName;
    final hostUpiId = group.hostUpiId;
    if (hostUpiId == null || hostUpiId.isEmpty) {
      emit(
        ready.copyWith(
          busyAction: null,
          transientMessage: GroupTransientMessage.hostHasNoUpi(
            hostName: hostName,
          ),
        ),
      );
      return;
    }

    final me = group.me(userId);
    final amountInr = me?.shareInr ?? 0;
    if (amountInr < 1) {
      emit(
        ready.copyWith(
          busyAction: null,
          transientMessage: const GroupTransientMessage.shareRequired(),
        ),
      );
      return;
    }

    emit(
      ready.copyWith(
        busyAction: GroupBusyAction.payUpi,
        transientMessage: null,
        paymentPrompt: null,
      ),
    );

    final launchResult = await _upiLauncher.launch(
      upiId: hostUpiId,
      name: hostName ?? event.payeeFallbackName,
      amountInr: amountInr,
      note: event.note,
    );
    if (isClosed) return;

    final latestReady = _readyState;
    if (latestReady == null) return;

    switch (launchResult) {
      case UpiLaunchResult.launched:
        emit(
          latestReady.copyWith(
            busyAction: null,
            paymentPrompt:
                const GroupPaymentPrompt.awaitingPaymentConfirmation(),
          ),
        );
      case UpiLaunchResult.noApp:
        emit(
          latestReady.copyWith(
            busyAction: null,
            paymentPrompt: GroupPaymentPrompt.upiFallback(
              upiId: hostUpiId,
              amountInr: amountInr,
            ),
          ),
        );
    }
  }

  Future<void> _onConfirmPaid(
    GroupConfirmPaidRequested event,
    Emitter<GroupState> emit,
  ) async {
    final ready = _readyState;
    if (ready == null) return;
    final hostChanged =
        event.hostId != null && event.hostId != ready.group.hostId;
    final shareChanged =
        event.amountInr != null && event.amountInr != ready.me?.shareInr;
    if (hostChanged || shareChanged) {
      emit(
        ready.copyWith(
          paymentPrompt: null,
          transientMessage: const GroupTransientMessage.paymentChanged(),
        ),
      );
      return;
    }
    await _runGroupAction(
      GroupBusyAction.confirmPaid,
      emit,
      (groupId) =>
          _groupRepository.markPayment(groupId, method: GroupPaymentMethod.upi),
      clearPaymentPrompt: true,
    );
  }

  Future<void> _onPayCash(
    GroupPayCashRequested event,
    Emitter<GroupState> emit,
  ) => _runGroupAction(
    GroupBusyAction.payCash,
    emit,
    (groupId) =>
        _groupRepository.markPayment(groupId, method: GroupPaymentMethod.cash),
    clearPaymentPrompt: true,
  );

  Future<void> _onConfirmPayment(
    GroupPaymentConfirmed event,
    Emitter<GroupState> emit,
  ) => _runGroupAction(
    GroupBusyAction.confirmPayment,
    emit,
    (groupId) => _groupRepository.confirmPayment(groupId, userId: event.userId),
  );

  Future<void> _onRejectPayment(
    GroupPaymentRejected event,
    Emitter<GroupState> emit,
  ) => _runGroupAction(
    GroupBusyAction.rejectPayment,
    emit,
    (groupId) => _groupRepository.rejectPayment(groupId, userId: event.userId),
  );

  Future<void> _onRemindPayment(
    GroupPaymentReminded event,
    Emitter<GroupState> emit,
  ) async {
    final ready = _readyState;
    final groupId = _groupId;
    if (ready == null || groupId == null) return;

    emit(
      ready.copyWith(
        busyAction: GroupBusyAction.remindPayment,
        transientMessage: null,
      ),
    );

    final result = await _groupRepository.remindPayment(
      groupId,
      userId: event.userId,
    );
    if (isClosed) return;

    final latestReady = _readyState;
    if (latestReady == null) return;

    switch (result) {
      case Ok<void, AppFailure>():
        emit(
          latestReady.copyWith(
            busyAction: null,
            transientMessage: const GroupTransientMessage.reminderSent(),
          ),
        );
      case Err<void, AppFailure>(:final error):
        await _emitActionFailure(latestReady, error, emit);
    }
  }

  Future<void> _onMarkItemUnavailable(
    GroupItemUnavailableMarked event,
    Emitter<GroupState> emit,
  ) => _runGroupAction(
    GroupBusyAction.markItemUnavailable,
    emit,
    (groupId) =>
        _groupRepository.markItemUnavailable(groupId, userId: event.userId),
  );

  Future<void> _onPlaceOrder(
    GroupPlaceOrderRequested event,
    Emitter<GroupState> emit,
  ) => _runGroupAction(
    GroupBusyAction.placeOrder,
    emit,
    _groupRepository.markOrderPlaced,
  );

  Future<void> _onReceived(
    GroupReceivedMarked event,
    Emitter<GroupState> emit,
  ) => _runGroupAction(
    GroupBusyAction.received,
    emit,
    _groupRepository.markReceived,
  );

  Future<void> _onLeave(
    GroupLeaveRequested event,
    Emitter<GroupState> emit,
  ) async {
    final ready = _readyState;
    final groupId = _groupId;
    if (ready == null || groupId == null) return;

    emit(
      ready.copyWith(busyAction: GroupBusyAction.leave, transientMessage: null),
    );

    final result = await _groupRepository.leave(groupId);
    if (isClosed) return;

    switch (result) {
      case Ok<Group, AppFailure>():
        // The caller is out, whether the group runs on without them or this
        // leave closed it (fewer than two members). In the second case the
        // close event can beat this response; the caller still left.
        emit(const GroupState.ended(left: true));
      case Err<Group, AppFailure>(:final error):
        final latestReady = _readyState;
        if (latestReady == null) return;
        await _emitActionFailure(latestReady, error, emit);
    }
  }

  Future<void> _onClose(
    GroupCloseRequested event,
    Emitter<GroupState> emit,
  ) async {
    final ready = _readyState;
    final groupId = _groupId;
    if (ready == null || groupId == null) return;

    emit(
      ready.copyWith(busyAction: GroupBusyAction.close, transientMessage: null),
    );

    final result = await _groupRepository.close(groupId);
    if (isClosed) return;

    final latestReady = _readyState;
    if (latestReady == null) return;

    switch (result) {
      case Ok<void, AppFailure>():
        emit(const GroupState.ended(closeReason: GroupCloseReason.hostLeft));
      case Err<void, AppFailure>(:final error):
        await _emitActionFailure(latestReady, error, emit);
    }
  }

  Future<void> _onFindMore(
    GroupFindMoreRequested event,
    Emitter<GroupState> emit,
  ) async {
    final ready = _readyState;
    final groupId = _groupId;
    if (ready == null || groupId == null) return;

    emit(
      ready.copyWith(
        busyAction: GroupBusyAction.findMore,
        transientMessage: null,
      ),
    );

    final fix = await _locationService.currentFix();
    if (isClosed) return;

    final latestReady = _readyState;
    if (latestReady == null) return;

    switch (fix) {
      case LocationFixed(:final point):
        final result = await _groupRepository.findMore(
          groupId,
          lat: point.lat,
          lng: point.lng,
          landmark: event.landmark,
        );
        if (isClosed) return;

        final postReady = _readyState;
        if (postReady == null) return;

        switch (result) {
          case Ok<LiveIntent, AppFailure>():
            emit(
              postReady.copyWith(
                busyAction: null,
                transientMessage: const GroupTransientMessage.findMorePosted(),
              ),
            );
          case Err<LiveIntent, AppFailure>(:final error):
            await _emitActionFailure(postReady, error, emit);
        }
      case LocationServiceOff() ||
          LocationDenied() ||
          LocationDeniedForever() ||
          LocationTimeout():
        emit(
          latestReady.copyWith(
            busyAction: null,
            transientMessage: const GroupTransientMessage.locationRequired(),
          ),
        );
    }
  }

  void _onClearTransient(
    GroupTransientCleared event,
    Emitter<GroupState> emit,
  ) {
    final ready = _readyState;
    if (ready == null) return;
    emit(ready.copyWith(transientMessage: null, paymentPrompt: null));
  }

  /// Refetches the REST snapshot; emits nothing once the group has ended.
  Future<void> _fetchAndEmit(Emitter<GroupState> emit) async {
    final groupId = _groupId;
    final userId = _currentUserId;
    if (groupId == null || userId == null) return;

    final result = await _groupRepository.getGroup(groupId);
    // A cancelled handler can no longer emit, so it must not move [_group]
    // ahead of what the screen shows.
    if (isClosed || emit.isDone || _hasEnded) return;

    switch (result) {
      case Ok<Group, AppFailure>(:final value):
        if (value.status == GroupStatus.closed) {
          await _endWithoutCloseEvent(emit);
          return;
        }
        final current = _group;
        final next = current == null || value.version >= current.version
            ? value
            : current;
        _group = next;
        final ready = _readyState;
        emit(
          GroupState.ready(
            group: next,
            me: next.me(userId),
            busyAction: ready?.busyAction,
            transientMessage: ready?.transientMessage,
            paymentPrompt: ready?.paymentPrompt,
          ),
        );
      case Err<Group, AppFailure>(:final error):
        await _onFetchFailed(error, emit);
    }
  }

  Future<void> _onFetchFailed(
    AppFailure error,
    Emitter<GroupState> emit,
  ) async {
    if (_isNotFound(error)) {
      await _endWithoutCloseEvent(emit);
      return;
    }

    final ready = _readyState;
    if (ready == null) {
      emit(switch (error) {
        NetworkFailure() => const GroupState.offline(),
        ServerUnavailableFailure() => const GroupState.serverWaking(),
        ApiFailure() ||
        AuthFailure() ||
        UnknownFailure() => GroupState.error(error),
      });
      return;
    }

    // A background refresh (reconnect, resume, realtime) keeps the snapshot
    // and any action still in flight; it only says why it could not refresh.
    // Other failures keep the last snapshot until the next change or resume.
    final message = switch (error) {
      NetworkFailure() => const GroupTransientMessage.offline(),
      ServerUnavailableFailure() => const GroupTransientMessage.serverWaking(),
      ApiFailure() || AuthFailure() || UnknownFailure() => null,
    };
    if (message != null) emit(ready.copyWith(transientMessage: message));
  }

  /// Ends the group when the server no longer has it but its deleted change
  /// never arrived (missed while offline or in the background).
  ///
  /// An `ordered` group only closes as `completed` (state-machines §3), and
  /// that close creates a rating prompt whose order reference is the group
  /// id, so it is looked up to keep the post-order rating flow.
  Future<void> _endWithoutCloseEvent(Emitter<GroupState> emit) async {
    final lastKnown = _group;
    if (lastKnown == null || lastKnown.status != GroupStatus.ordered) {
      emit(const GroupState.ended());
      return;
    }

    final prompts = await _ratingsRepository.listPrompts();
    if (isClosed || _hasEnded) return;

    final ratingPromptId = switch (prompts) {
      Ok<List<RatingPrompt>, AppFailure>(:final value) =>
        value
            .where((prompt) => prompt.orderRef == lastKnown.id)
            .firstOrNull
            ?.id,
      Err<List<RatingPrompt>, AppFailure>() => null,
    };
    emit(
      GroupState.ended(
        closeReason: GroupCloseReason.completed,
        ratingPromptId: ratingPromptId,
      ),
    );
  }

  Future<void> _runGroupAction(
    GroupBusyAction action,
    Emitter<GroupState> emit,
    Future<Result<Group, AppFailure>> Function(String groupId) call, {
    bool clearPaymentPrompt = false,
  }) async {
    final ready = _readyState;
    final groupId = _groupId;
    final userId = _currentUserId;
    if (ready == null || groupId == null || userId == null) return;

    emit(
      ready.copyWith(
        busyAction: action,
        transientMessage: null,
        paymentPrompt: clearPaymentPrompt ? null : ready.paymentPrompt,
      ),
    );

    final result = await call(groupId);
    if (isClosed) return;

    final latestReady = _readyState;
    if (latestReady == null) return;

    switch (result) {
      case Ok<Group, AppFailure>(:final value):
        final currentGroup = _group;
        final next =
            currentGroup == null || value.version > currentGroup.version
            ? value
            : currentGroup;
        _group = next;
        emit(
          latestReady.copyWith(
            group: next,
            me: next.me(userId),
            busyAction: null,
            paymentPrompt: clearPaymentPrompt
                ? null
                : latestReady.paymentPrompt,
          ),
        );
      case Err<Group, AppFailure>(:final error):
        await _emitActionFailure(latestReady, error, emit);
    }
  }

  Future<void> _emitActionFailure(
    GroupReady ready,
    AppFailure error,
    Emitter<GroupState> emit,
  ) async {
    if (_isNotFound(error)) {
      await _onActionNotFound(emit);
      return;
    }
    emit(
      ready.copyWith(
        busyAction: null,
        transientMessage: _mapTransientFailure(error, ready.group),
      ),
    );
  }

  /// An action's 404 means either the group is gone or only the member it
  /// targeted has left, so the snapshot decides.
  Future<void> _onActionNotFound(Emitter<GroupState> emit) async {
    final groupId = _groupId;
    final userId = _currentUserId;
    if (groupId == null || userId == null) return;

    final result = await _groupRepository.getGroup(groupId);
    if (isClosed || emit.isDone) return;
    final ready = _readyState;
    if (ready == null) return;

    switch (result) {
      case Ok<Group, AppFailure>(:final value)
          when value.status != GroupStatus.closed:
        final current = _group;
        final next = current == null || value.version >= current.version
            ? value
            : current;
        _group = next;
        emit(
          ready.copyWith(
            group: next,
            me: next.me(userId),
            busyAction: null,
            transientMessage: const GroupTransientMessage.memberGone(),
          ),
        );
      case Ok<Group, AppFailure>():
        await _endWithoutCloseEvent(emit);
      case Err<Group, AppFailure>(:final error) when _isNotFound(error):
        await _endWithoutCloseEvent(emit);
      case Err<Group, AppFailure>(:final error):
        emit(
          ready.copyWith(
            busyAction: null,
            transientMessage: _mapTransientFailure(error, ready.group),
          ),
        );
    }
  }

  GroupTransientMessage _mapTransientFailure(AppFailure failure, Group group) {
    return switch (failure) {
      NetworkFailure() => const GroupTransientMessage.offline(),
      ServerUnavailableFailure() => const GroupTransientMessage.serverWaking(),
      ApiFailure(:final code) => switch (code) {
        'PAYMENTS_NOT_SETTLED' =>
          const GroupTransientMessage.paymentsNotSettled(),
        'ITEMS_MISSING' => const GroupTransientMessage.itemsMissing(),
        'HOST_CHANGE_LOCKED' => const GroupTransientMessage.hostChangeLocked(),
        'SHARE_REQUIRED' => const GroupTransientMessage.shareRequired(),
        'HOST_HAS_NO_UPI' => GroupTransientMessage.hostHasNoUpi(
          hostName: group.hostId == null
              ? null
              : group.me(group.hostId!)?.firstName,
        ),
        'REMIND_TOO_SOON' => const GroupTransientMessage.remindTooSoon(),
        'LEAVE_NOT_ALLOWED' => const GroupTransientMessage.leaveNotAllowed(),
        _ => GroupTransientMessage.failure(failure),
      },
      AuthFailure() ||
      UnknownFailure() => GroupTransientMessage.failure(failure),
    };
  }

  static bool _isNotFound(AppFailure failure) =>
      failure is ApiFailure && failure.code == 'NOT_FOUND';

  bool get _hasEnded => state is GroupEnded;

  GroupReady? get _readyState {
    final current = state;
    return current is GroupReady ? current : null;
  }

  /// Subscribes to realtime changes of [groupId] (replacing any earlier
  /// group's subscription) and, once, to reconnects.
  void _subscribe(String groupId) {
    final previous = _changesSub;
    _changesSub = _groupRepository.changes(groupId).listen((change) {
      if (isClosed) return;
      // Dropped before the restartable handler, so a late old version never
      // cancels the refetch of a newer one.
      if (!change.deleted && change.version <= (_group?.version ?? 0)) return;
      add(GroupEvent.realtimeReceived(change));
    });
    unawaited(previous?.cancel());
    _onConnectedSub ??= _realtimeClient.onConnected.listen((_) {
      if (!isClosed) add(const GroupEvent.refreshed());
    });
  }

  @override
  Future<void> close() async {
    final cancels = <Future<void>>[
      ?_changesSub?.cancel(),
      ?_onConnectedSub?.cancel(),
    ];
    _changesSub = null;
    _onConnectedSub = null;
    await Future.wait(cancels);
    await super.close();
  }
}
