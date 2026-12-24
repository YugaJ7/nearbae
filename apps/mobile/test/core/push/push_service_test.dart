import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/push/device_token_repository.dart';
import 'package:nearbae/core/push/push_route_guard.dart';
import 'package:nearbae/core/push/push_service.dart';
import 'package:nearbae/core/realtime/event_dedupe.dart';
import 'package:nearbae/l10n/gen/app_localizations_en.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart'
    hide NotificationSettings;

class _MockPushMessagingClient extends Mock implements PushMessagingClient;

class _MockLocalNotificationsClient extends Mock
    implements LocalNotificationsClient;

class _MockDeviceTokenRepository extends Mock implements DeviceTokenRepository;

void main() {
  late _MockPushMessagingClient messaging;
  late _MockLocalNotificationsClient localNotifications;
  late _MockDeviceTokenRepository deviceTokenRepository;
  late EventDedupe eventDedupe;
  late StreamController<RemoteMessage> onMessageController;
  late StreamController<RemoteMessage> onOpenedController;
  late StreamController<String> onTokenRefreshController;
  late void Function(String? payload) capturedOnTap;
  late List<PushTapDestination> navigated;
  late PushService service;
  final l10n = AppLocalizationsEn();
  final fixedNow = DateTime.utc(2026, 12, 16, 12);

  setUpAll(() {
    registerFallbackValue(DevicePlatform.android);
    registerFallbackValue(
      const AndroidNotificationDetails('order_updates', 'Order updates'),
    );
    registerFallbackValue(<AndroidNotificationChannel>[]);
  });

  setUp(() {
    messaging = _MockPushMessagingClient();
    localNotifications = _MockLocalNotificationsClient();
    deviceTokenRepository = _MockDeviceTokenRepository();
    eventDedupe = EventDedupe.withOptions(clock: () => fixedNow);
    onMessageController = StreamController<RemoteMessage>.broadcast();
    onOpenedController = StreamController<RemoteMessage>.broadcast();
    onTokenRefreshController = StreamController<String>.broadcast();
    navigated = <PushTapDestination>[];

    when(() => messaging.onMessage)
        .thenAnswer((_) => onMessageController.stream);
    when(() => messaging.onMessageOpenedApp)
        .thenAnswer((_) => onOpenedController.stream);
    when(() => messaging.onTokenRefresh)
        .thenAnswer((_) => onTokenRefreshController.stream);
    when(() => messaging.getInitialMessage()).thenAnswer((_) async => null);
    when(() => messaging.getToken()).thenAnswer((_) async => 'tok_1');
    when(() => messaging.requestPermission()).thenAnswer(
      (_) async => const NotificationSettings(
        authorizationStatus: AuthorizationStatus.authorized,
        alert: AppleNotificationSetting.enabled,
        announcement: AppleNotificationSetting.notSupported,
        badge: AppleNotificationSetting.enabled,
        carPlay: AppleNotificationSetting.notSupported,
        lockScreen: AppleNotificationSetting.enabled,
        notificationCenter: AppleNotificationSetting.enabled,
        showPreviews: AppleShowPreviewSetting.always,
        timeSensitive: AppleNotificationSetting.notSupported,
        criticalAlert: AppleNotificationSetting.notSupported,
        sound: AppleNotificationSetting.enabled,
        providesAppNotificationSettings: AppleNotificationSetting.notSupported,
      ),
    );

    when(() => localNotifications.createAndroidChannels(any()))
        .thenAnswer((_) async {});
    when(() => localNotifications.initialize(onTap: any(named: 'onTap')))
        .thenAnswer((invocation) async {
          capturedOnTap =
              invocation.namedArguments[#onTap] as void Function(String?);
        });
    when(
      () => localNotifications.show(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        androidDetails: any(named: 'androidDetails'),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((_) async {});

    when(
      () => deviceTokenRepository.registerDevice(
        token: any(named: 'token'),
        platform: any(named: 'platform'),
      ),
    ).thenAnswer((_) async => const Ok(null));
    when(
      () => deviceTokenRepository.unregisterDevice(token: any(named: 'token')),
    ).thenAnswer((_) async => const Ok(null));

    service = PushService(
      messaging: messaging,
      localNotifications: localNotifications,
      deviceTokenRepository: deviceTokenRepository,
      eventDedupe: eventDedupe,
      platformOverride: DevicePlatform.android,
      clock: () => fixedNow,
    );
  });

  tearDown(() async {
    await service.dispose();
    await onMessageController.close();
    await onOpenedController.close();
    await onTokenRefreshController.close();
  });

  test('init creates 6 channels, initializes local notifications, and is '
      'idempotent', () async {
    await service.init(l10n: l10n, onNavigate: navigated.add);
    await service.init(l10n: l10n, onNavigate: navigated.add);

    final capturedChannels =
        verify(() => localNotifications.createAndroidChannels(captureAny()))
                .captured
                .single
            as List<AndroidNotificationChannel>;
    expect(capturedChannels, hasLength(6));
    verify(() => localNotifications.initialize(onTap: any(named: 'onTap')))
        .called(1);
  });

  test(
    'foreground message shows private notification and skips duplicate eventId',
    () async {
      await service.init(l10n: l10n, onNavigate: navigated.add);

      const msg = RemoteMessage(
        data: <String, dynamic>{
          'eventId': 'evt_1',
          'type': 'request_incoming',
          'route': '/requests/incoming/r1',
        },
        notification: RemoteNotification(
          title: 'Nearbae',
          body: 'Kunal wants to add 1 item',
        ),
      );

      onMessageController.add(msg);
      await Future<void>.delayed(Duration.zero);

      final details =
          verify(
                () => localNotifications.show(
                  id: any(named: 'id'),
                  title: 'Nearbae',
                  body: 'Kunal wants to add 1 item',
                  androidDetails: captureAny(named: 'androidDetails'),
                  payload: jsonEncode(msg.data),
                ),
              ).captured.single
              as AndroidNotificationDetails;
      expect(details.channelId, 'requests');
      expect(details.visibility, NotificationVisibility.private);
      expect(details.icon, 'ic_stat_nearbae');

      // Second message with same eventId is dropped.
      onMessageController.add(msg);
      await Future<void>.delayed(Duration.zero);
      verifyNever(
        () => localNotifications.show(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          androidDetails: any(named: 'androidDetails'),
          payload: any(named: 'payload'),
        ),
      );
    },
  );

  test('foreground message already seen on socket is dropped', () async {
    await service.init(l10n: l10n, onNavigate: navigated.add);
    expect(eventDedupe.checkAndAdd('evt_socket'), isTrue);

    onMessageController.add(
      const RemoteMessage(
        data: <String, dynamic>{
          'eventId': 'evt_socket',
          'type': 'order_placed',
          'route': '/groups/g1',
        },
      ),
    );
    await Future<void>.delayed(Duration.zero);

    verifyNever(
      () => localNotifications.show(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        androidDetails: any(named: 'androidDetails'),
        payload: any(named: 'payload'),
      ),
    );
  });

  test(
    'foreground message without notification body uses notif_public_generic',
    () async {
      await service.init(l10n: l10n, onNavigate: navigated.add);

      onMessageController.add(
        const RemoteMessage(
          data: <String, dynamic>{'eventId': 'evt_2', 'type': 'message'},
        ),
      );
      await Future<void>.delayed(Duration.zero);

      verify(
        () => localNotifications.show(
          id: any(named: 'id'),
          title: l10n.app_title,
          body: l10n.notif_public_generic,
          androidDetails: any(named: 'androidDetails'),
          payload: any(named: 'payload'),
        ),
      ).called(1);
    },
  );

  test(
    'cold-start getInitialMessage buffers tap until onSessionReady',
    () async {
      when(() => messaging.getInitialMessage()).thenAnswer(
        (_) async => const RemoteMessage(
          data: <String, dynamic>{
            'type': 'request_accepted',
            'route': '/match/grp_1',
          },
        ),
      );

      await service.init(l10n: l10n, onNavigate: navigated.add);
      expect(navigated, isEmpty);

      await service.onSessionReady();
      expect(navigated, hasLength(1));
      expect(navigated.single.route, '/match/grp_1');
    },
  );

  test(
    'onMessageOpenedApp and local notification tap route through guard',
    () async {
      await service.init(l10n: l10n, onNavigate: navigated.add);
      await service.onSessionReady();

      onOpenedController.add(
        const RemoteMessage(
          data: <String, dynamic>{
            'type': 'request_incoming',
            'route': '/requests/incoming/req_expired',
            'expiresAt': '2026-12-16T11:00:00.000Z',
          },
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(navigated.last.route, AppRoutes.nearby);
      expect(navigated.last.expiredIncomingRequest, isTrue);

      capturedOnTap(
        jsonEncode(<String, Object?>{
          'type': 'order_placed',
          'route': 'https://evil.com/phish',
        }),
      );
      expect(navigated.last.route, AppRoutes.home);
      expect(navigated.last.expiredIncomingRequest, isFalse);
    },
  );

  // Every notification type of v1 with the route the server sends.
  const routes = <String, String>{
    'nearby_order': '/nearby',
    'request_incoming': '/requests/incoming/r1',
    'request_accepted': '/match/g1',
    'request_declined': '/nearby',
    'request_expired': '/nearby',
    'intent_expiring': '/',
    'intent_expired': '/',
    'payment_sent': '/groups/g1',
    'payment_confirmed': '/groups/g1',
    'payment_rejected': '/groups/g1',
    'payment_reminder': '/groups/g1',
    'order_placed': '/groups/g1',
    'item_unavailable': '/groups/g1',
    'member_left': '/groups/g1',
    'host_needed': '/groups/g1',
    'host_nudge': '/groups/g1',
    'delivery_reminder': '/groups/g1',
    'group_closed': '/',
    'refund_due': '/groups/g1',
    'rate_order': '/ratings/p1',
    'message': '/groups/g1',
  };
  for (final MapEntry(key: type, value: route) in routes.entries) {
    test('$type opens $route in foreground, background and killed', () async {
      final message = RemoteMessage(
        data: <String, dynamic>{
          'eventId': 'evt_$type',
          'type': type,
          'route': route,
          'notificationId': 'row_1',
        },
      );
      // Killed: the tap that launched the app waits for the session.
      when(() => messaging.getInitialMessage())
          .thenAnswer((_) async => message);
      await service.init(l10n: l10n, onNavigate: navigated.add);
      expect(navigated, isEmpty);
      await service.onSessionReady();

      // Background: the system tray opens the app.
      onOpenedController.add(message);
      await pumpEventQueue();

      // Foreground: a local notification is shown, then tapped.
      onMessageController.add(message);
      await pumpEventQueue();
      final payload =
          verify(
                () => localNotifications.show(
                  id: any(named: 'id'),
                  title: any(named: 'title'),
                  body: any(named: 'body'),
                  androidDetails: any(named: 'androidDetails'),
                  payload: captureAny(named: 'payload'),
                ),
              ).captured.single
              as String?;
      capturedOnTap(payload);

      expect([for (final tap in navigated) tap.route], List.filled(3, route));
      expect([
        for (final tap in navigated) tap.notificationId,
      ], List.filled(3, 'row_1'));
    });
  }

  test(
    'registers token on session ready and refresh, unregisters on sign-out',
    () async {
      await service.init(l10n: l10n, onNavigate: navigated.add);

      // Refresh before session ready is ignored.
      onTokenRefreshController.add('tok_early');
      await Future<void>.delayed(Duration.zero);
      verifyNever(
        () => deviceTokenRepository.registerDevice(
          token: any(named: 'token'),
          platform: any(named: 'platform'),
        ),
      );

      await service.onSessionReady();
      await service.onSessionReady(); // Idempotent for same active session.
      verify(
        () => deviceTokenRepository.registerDevice(
          token: 'tok_1',
          platform: DevicePlatform.android,
        ),
      ).called(1);

      onTokenRefreshController.add('tok_2');
      await Future<void>.delayed(Duration.zero);
      verify(
        () => deviceTokenRepository.registerDevice(
          token: 'tok_2',
          platform: DevicePlatform.android,
        ),
      ).called(1);

      await service.unregisterToken();
      verify(() => deviceTokenRepository.unregisterDevice(token: 'tok_1'))
          .called(1);

      // Refresh after sign-out is ignored.
      onTokenRefreshController.add('tok_3');
      await Future<void>.delayed(Duration.zero);
      verifyNever(
        () => deviceTokenRepository.registerDevice(
          token: 'tok_3',
          platform: any(named: 'platform'),
        ),
      );
    },
  );

  test('requestPermission delegates to messaging client', () async {
    await service.requestPermission();
    verify(() => messaging.requestPermission()).called(1);
  });

  test('handles edge cases and errors gracefully without throwing', () async {
    await service.init(l10n: l10n, onNavigate: navigated.add);

    // Local notification tap with null, empty, and invalid JSON.
    capturedOnTap(null);
    capturedOnTap('');
    capturedOnTap('{bad-json');

    // Token registration and unregistration errors are swallowed.
    when(
      () => deviceTokenRepository.registerDevice(
        token: any(named: 'token'),
        platform: any(named: 'platform'),
      ),
    ).thenThrow(Exception('network'));
    await service.onSessionReady();
    expect(navigated, hasLength(1));
    expect(navigated.single.route, AppRoutes.home);

    onTokenRefreshController
      ..add('')
      ..add('tok_err');
    await Future<void>.delayed(Duration.zero);

    when(() => messaging.getToken()).thenAnswer((_) async => null);
    when(
      () => deviceTokenRepository.unregisterDevice(token: any(named: 'token')),
    ).thenThrow(Exception('network'));
    await service.unregisterToken();
    verify(() => deviceTokenRepository.unregisterDevice(token: 'tok_err'))
        .called(1);
  });
}
