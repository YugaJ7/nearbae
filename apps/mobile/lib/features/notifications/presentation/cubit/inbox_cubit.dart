// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/notifications/domain/inbox_item.dart';
import 'package:nearbae/features/notifications/domain/notifications_repository.dart';

part 'inbox_cubit.freezed.dart';

/// States emitted by [InboxCubit].
@freezed
sealed class InboxState with _$InboxState {
  /// Before [InboxCubit.load] starts.
  const factory InboxState.initial() = InboxInitial;

  /// Loading the first page (renders skeleton rows).
  const factory InboxState.loading() = InboxLoading;

  /// No notifications in the last 30 days.
  const factory InboxState.empty() = InboxEmpty;

  /// Rows loaded, optionally with more pages available.
  const factory InboxState.loaded({
    required List<InboxItem> items,
    String? nextBefore,
    @Default(false) bool isLoadingMore,
    AppFailure? loadMoreFailure,
  }) = InboxLoaded;

  /// First load failed due to no connectivity.
  const factory InboxState.offline() = InboxOffline;

  /// First load failed with a non-network error.
  const factory InboxState.error(AppFailure failure) = InboxError;
}

/// Manages the inbox: first load, paging, live rows and marking everything
/// read once it is on screen (ADR 0035).
///
/// Rows that were unread when they appeared keep their dot until the user
/// leaves, so they can see what is new. Rows that arrive while the inbox is
/// covered or the app is in the background are marked once it is visible again.
@injectable
final class InboxCubit extends Cubit<InboxState> {
  /// Creates an [InboxCubit].
  InboxCubit(this._repository) : super(const InboxState.initial());

  /// Rows requested per page.
  static const int pageSize = 20;

  final NotificationsRepository _repository;
  final Set<String> _newIds = {};
  StreamSubscription<void>? _incomingSub;
  StreamSubscription<void>? _resyncSub;

  /// Rows that arrived while the first page was being fetched.
  List<InboxItem> _early = const [];
  bool _isFetchingFirstPage = false;

  /// Identifies the newest first-page fetch, so an older one cannot win.
  int _fetchRevision = 0;

  bool _isVisible = true;
  bool _hasPendingMark = false;

  /// Tells the cubit whether the user can see the inbox right now.
  void setVisible({required bool isVisible}) {
    _isVisible = isVisible;
    if (_isVisible && _hasPendingMark) _markAllRead();
  }

  /// Loads the first page and marks everything read.
  Future<void> load() async {
    _incomingSub ??= _repository.incoming.listen((e) => _onIncoming(e.item));
    _resyncSub ??= _repository.resyncNeeded.listen(
      (_) => unawaited(_refresh()),
    );
    emit(const InboxState.loading());
    final result = await _fetchFirstPage();
    if (result == null) return;
    switch (result) {
      case Ok(:final value):
        _showFirstPage(value);
      case Err(:final error):
        _early = const [];
        emit(
          error is NetworkFailure
              ? const InboxState.offline()
              : InboxState.error(error),
        );
    }
  }

  /// Loads the next page (droppable while already loading more).
  Future<void> loadMore() async {
    final current = state;
    if (current is! InboxLoaded ||
        current.isLoadingMore ||
        current.nextBefore == null) {
      return;
    }
    emit(current.copyWith(isLoadingMore: true, loadMoreFailure: null));
    final result = await _repository.list(
      before: current.nextBefore,
      limit: pageSize,
    );
    if (isClosed) return;
    final latest = state;
    // A resync replaced the list meanwhile: this page no longer follows it.
    if (latest is! InboxLoaded ||
        !latest.isLoadingMore ||
        latest.nextBefore != current.nextBefore) {
      return;
    }
    switch (result) {
      case Ok(:final value):
        emit(
          latest.copyWith(
            items: _merge(latest.items, value.items),
            nextBefore: value.nextBefore,
            isLoadingMore: false,
          ),
        );
      case Err(:final error):
        emit(latest.copyWith(isLoadingMore: false, loadMoreFailure: error));
    }
  }

  /// Fetches the first page; `null` when closed or a newer fetch started.
  Future<Result<InboxPageData, AppFailure>?> _fetchFirstPage() async {
    final revision = ++_fetchRevision;
    _isFetchingFirstPage = true;
    final result = await _repository.list(limit: pageSize);
    if (isClosed || revision != _fetchRevision) return null;
    _isFetchingFirstPage = false;
    return result;
  }

  void _showFirstPage(InboxPageData page) {
    final items = _merge(_early, page.items);
    _early = const [];
    if (items.isEmpty) {
      emit(const InboxState.empty());
      return;
    }
    emit(InboxState.loaded(items: items, nextBefore: page.nextBefore));
    if (page.unreadCount > 0 || items.any((item) => !item.isRead)) {
      _markAllRead();
    }
  }

  void _markAllRead() {
    _hasPendingMark = !_isVisible;
    if (_isVisible) unawaited(_repository.markAllRead());
  }

  void _onIncoming(InboxItem item) {
    if (_isFetchingFirstPage) _early = _merge([item], _early);
    switch (state) {
      case final InboxLoaded current:
        emit(current.copyWith(items: _merge([item], current.items)));
        _markAllRead();
      case InboxEmpty():
        emit(InboxState.loaded(items: _merge([item], const [])));
        _markAllRead();
      case InboxInitial() || InboxLoading() || InboxOffline() || InboxError():
        break;
    }
  }

  /// Picks up rows missed while disconnected; keeps the list if it fails.
  Future<void> _refresh() async {
    if (state is! InboxLoaded && state is! InboxEmpty) return;
    final result = await _fetchFirstPage();
    if (result == null) return;
    if (result case Ok(:final value)) {
      _showFirstPage(value);
    } else {
      _early = const [];
    }
  }

  /// [first] followed by the rows of [rest] it does not contain. Rows seen
  /// unread during this visit stay marked as new.
  List<InboxItem> _merge(List<InboxItem> first, List<InboxItem> rest) {
    final ids = {for (final item in first) item.id};
    final merged = [
      ...first,
      for (final item in rest)
        if (!ids.contains(item.id)) item,
    ];
    _newIds.addAll([
      for (final item in merged)
        if (!item.isRead) item.id,
    ]);
    return List.unmodifiable([
      for (final item in merged)
        if (_newIds.contains(item.id)) item.copyWith(isRead: false) else item,
    ]);
  }

  @override
  Future<void> close() async {
    await _incomingSub?.cancel();
    await _resyncSub?.cancel();
    await super.close();
  }
}
