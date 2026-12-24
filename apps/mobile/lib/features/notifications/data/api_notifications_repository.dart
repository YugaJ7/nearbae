import 'dart:async';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/features/notifications/data/inbox_mapper.dart';
import 'package:nearbae/features/notifications/domain/inbox_item.dart';
import 'package:nearbae/features/notifications/domain/notifications_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// [NotificationsRepository] backed by the generated
/// [api.NotificationsClient] and the realtime socket.
@LazySingleton(as: NotificationsRepository)
final class ApiNotificationsRepository implements NotificationsRepository {
  /// Creates an [ApiNotificationsRepository].
  new(api.NearbaeApiClient apiClient, this._realtime)
    : _client = apiClient.notifications;

  /// Creates an [ApiNotificationsRepository] for unit tests.
  @visibleForTesting
  new forTesting(this._client, this._realtime);

  final api.NotificationsClient _client;
  final RealtimeClient _realtime;
  final StreamController<void> _allRead = StreamController<void>.broadcast();

  @override
  Stream<({InboxItem item, int unreadCount})> get incoming =>
      _realtime.notificationCreated.map(
        (event) => (
          item: event.data.notification.toDomain(),
          unreadCount: event.data.unreadCount,
        ),
      );

  @override
  Stream<void> get resyncNeeded => _realtime.onConnected;

  @override
  Stream<void> get allRead => _allRead.stream;

  @override
  Future<Result<InboxPageData, AppFailure>> list({
    String? before,
    int? limit,
  }) => _guard(() async {
    final page = await _client.listNotifications(before: before, limit: limit);
    return page.toDomain();
  });

  @override
  Future<Result<void, AppFailure>> markRead(String id) => _guard(
    () => _client.markNotificationsRead(
      body: api.MarkReadRequest(ids: [api.ObjectId(id)]),
    ),
  );

  @override
  Future<Result<void, AppFailure>> markAllRead() => _guard(() async {
    await _client.markNotificationsRead(
      body: const api.MarkReadRequest(all: true),
    );
    _allRead.add(null);
  });

  /// Releases the [allRead] stream (the app keeps it for its lifetime).
  Future<void> dispose() => _allRead.close();

  Future<Result<T, AppFailure>> _guard<T>(Future<T> Function() run) async {
    try {
      return Ok(await run());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    } on FormatException catch (e) {
      return Err(UnknownFailure(e));
    }
  }
}
