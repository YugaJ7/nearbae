import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/notifications/domain/notifications_repository.dart';

/// App-wide number of unread notifications, shown as the dot on Home's bell.
///
/// Failures keep the last known count: the bell is a hint, not a blocker.
@injectable
final class UnreadNotificationsCubit extends Cubit<int> {
  /// Creates an [UnreadNotificationsCubit].
  new(this._repository) : super(0);

  final NotificationsRepository _repository;
  final List<StreamSubscription<void>> _subscriptions = [];

  /// Changes whenever a newer count arrives, so a slow refresh is dropped.
  int _revision = 0;

  /// Starts following the signed-in user's inbox. Safe to call again.
  void start() {
    if (_subscriptions.isNotEmpty) return;
    _subscriptions.addAll([
      _repository.incoming.listen((event) => _set(event.unreadCount)),
      _repository.allRead.listen((_) => _onAllRead()),
      _repository.resyncNeeded.listen((_) => unawaited(refresh())),
    ]);
    unawaited(refresh());
  }

  /// Stops following and forgets the count (sign-out).
  void stop() {
    _cancel();
    _set(0);
  }

  /// Fetches the count from the server.
  Future<void> refresh() async {
    final revision = ++_revision;
    final result = await _repository.list(limit: 1);
    if (isClosed || revision != _revision) return;
    if (result case Ok(:final value)) emit(value.unreadCount);
  }

  /// Marks the row of a tapped push read.
  Future<void> markRead(String id) async {
    final result = await _repository.markRead(id);
    if (isClosed || _subscriptions.isEmpty) return;
    if (result is Ok) await refresh();
  }

  /// Clears the dot at once, then recounts: a row may have arrived between
  /// the server marking everything read and its answer.
  void _onAllRead() {
    _set(0);
    unawaited(refresh());
  }

  void _set(int count) {
    _revision++;
    if (!isClosed) emit(count);
  }

  void _cancel() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
  }

  @override
  Future<void> close() {
    _cancel();
    return super.close();
  }
}
