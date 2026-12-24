import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';
import 'package:nearbae/features/notifications/data/api_notifications_repository.dart';
import 'package:nearbae/features/notifications/data/inbox_mapper.dart';
import 'package:nearbae/features/notifications/domain/inbox_item.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockClient extends Mock implements api.NotificationsClient;

class _MockRealtime extends Mock implements RealtimeClient;

const _id = '65a1f0c2e4b0a1b2c3d4e630';

api.Notification _notification({
  api.NotificationType type = api.NotificationType.requestIncoming,
  api.NotificationCategory category = api.NotificationCategory.requests,
  DateTime? readAt,
}) => api.Notification(
  id: const api.ObjectId(_id),
  type: type,
  category: category,
  title: 'Nearbae',
  body: 'Aman wants to join',
  data: const api.NotificationData(route: '/requests/incoming/r1'),
  readAt: readAt,
  createdAt: DateTime.utc(2026, 12, 20, 12),
);

void main() {
  late _MockClient client;
  late _MockRealtime realtime;
  late ApiNotificationsRepository repo;

  setUpAll(() => registerFallbackValue(const api.MarkReadRequest(all: true)));

  setUp(() {
    client = _MockClient();
    realtime = _MockRealtime();
    repo = ApiNotificationsRepository.forTesting(client, realtime);
  });

  tearDown(() => repo.dispose());

  test('maps rows, read state and the icon kind', () {
    final item = _notification().toDomain();
    expect(item.id, _id);
    expect(item.route, '/requests/incoming/r1');
    expect(item.isRead, isFalse);
    expect(
      _notification(readAt: DateTime.utc(2026, 12, 21)).toDomain().isRead,
      isTrue,
    );

    final kinds = {
      (api.NotificationType.nearbyOrder, api.NotificationCategory.nearbyOrders):
          InboxItemKind.nearby,
      (api.NotificationType.requestIncoming, api.NotificationCategory.requests):
          InboxItemKind.request,
      (api.NotificationType.paymentSent, api.NotificationCategory.orderUpdates):
          InboxItemKind.payment,
      (api.NotificationType.refundDue, api.NotificationCategory.orderUpdates):
          InboxItemKind.payment,
      (api.NotificationType.orderPlaced, api.NotificationCategory.orderUpdates):
          InboxItemKind.order,
      (api.NotificationType.message, api.NotificationCategory.messages):
          InboxItemKind.message,
      // A type or category added on the server later must not break the list.
      (
        api.NotificationType.fromJson('brand_new'),
        api.NotificationCategory.fromJson('brand_new'),
      ): InboxItemKind.other,
    };
    for (final MapEntry(key: input, value: kind) in kinds.entries) {
      expect(
        _notification(type: input.$1, category: input.$2).toDomain().kind,
        kind,
        reason: input.$1.toJson(),
      );
    }
  });

  test('list forwards the cursor and maps the page', () async {
    when(() => client.listNotifications(before: 'c1', limit: 20)).thenAnswer(
      (_) async => api.NotificationPage(
        items: [_notification()],
        nextBefore: const api.Cursor('c2'),
        unreadCount: 4,
      ),
    );

    final result = await repo.list(before: 'c1', limit: 20);

    final page = (result as Ok<InboxPageData, AppFailure>).value;
    expect(page.items.single.id, _id);
    expect(page.nextBefore, 'c2');
    expect(page.unreadCount, 4);
  });

  test('list maps a connection error to NetworkFailure', () async {
    when(
      () => client.listNotifications(
        before: any(named: 'before'),
        limit: any(named: 'limit'),
      ),
    ).thenThrow(
      DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionError,
      ),
    );

    final result = await repo.list();
    expect(
      (result as Err<InboxPageData, AppFailure>).error,
      isA<NetworkFailure>(),
    );
  });

  test(
    'markRead sends one id; markAllRead sends all and announces it',
    () async {
      final sent = <Map<String, Object?>>[];
      when(
        () => client.markNotificationsRead(body: any(named: 'body')),
      ).thenAnswer((invocation) async {
        final body = invocation.namedArguments[#body] as api.MarkReadRequest;
        sent.add(body.toJson());
      });
      var announced = 0;
      final sub = repo.allRead.listen((_) => announced++);
      addTearDown(sub.cancel);

      await repo.markRead(_id);
      await pumpEventQueue();
      expect(announced, 0);

      await repo.markAllRead();
      await pumpEventQueue();
      expect(announced, 1);
      expect(sent, [
        {
          'ids': [_id],
        },
        {'all': true},
      ]);
    },
  );

  test('incoming maps notification.created events', () async {
    final events = StreamController<NotificationCreatedEvent>.broadcast();
    addTearDown(events.close);
    when(() => realtime.notificationCreated).thenAnswer((_) => events.stream);

    final next = repo.incoming.first;
    events.add(
      NotificationCreatedEvent.fromJson(<String, Object?>{
        'eventId': '0193b7c2-0000-7000-8000-000000000008',
        'v': 1,
        'sentAt': '2026-12-20T12:00:00.000Z',
        'data': <String, Object?>{
          'notification': _notification().toJson(),
          'unreadCount': 2,
        },
      }),
    );

    final event = await next;
    expect(event.item.id, _id);
    expect(event.unreadCount, 2);
  });
}
