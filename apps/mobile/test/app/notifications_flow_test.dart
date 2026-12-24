import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/app/app.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/push/device_token_repository.dart';
import 'package:nearbae/core/push/push_service.dart';
import 'package:nearbae/core/realtime/event_dedupe.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/home/presentation/pages/home_page.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/presentation/cubit/location_cubit.dart';
import 'package:nearbae/features/notifications/domain/inbox_item.dart';
import 'package:nearbae/features/notifications/presentation/cubit/inbox_cubit.dart';
import 'package:nearbae/features/notifications/presentation/cubit/unread_notifications_cubit.dart';
import 'package:nearbae/features/notifications/presentation/pages/inbox_page.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' show DevicePlatform;
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../features/notifications/fake_notifications_repository.dart';

class _MockStorage extends Mock implements Storage;

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockSessionRepository extends Mock implements SessionRepository;

class _MockAppLinks extends Mock implements AppLinks;

class _MockLocationService extends Mock implements LocationService;

class _MockMessaging extends Mock implements PushMessagingClient;

class _MockLocalNotifications extends Mock implements LocalNotificationsClient;

class _MockDeviceTokens extends Mock implements DeviceTokenRepository;

const _account = AuthAccount(
  uid: 'uid-1',
  email: 'test@example.com',
  emailVerified: true,
);

const _ready = SessionStart(
  user: SessionUser(id: 'u1', email: 'test@example.com', verified: true),
  onboarding: OnboardingStatus(
    needsLegal: false,
    needsProfile: false,
    needsCircle: false,
  ),
  isNewUser: false,
);

void main() {
  late FakeNotificationsRepository notifications;
  late ThemeCubit themeCubit;
  late ServerStatusCubit serverStatusCubit;
  late StreamController<AuthAccount?> accounts;
  late _MockMessaging messaging;

  setUpAll(() {
    registerFallbackValue(DevicePlatform.android);
    registerFallbackValue(<AndroidNotificationChannel>[]);
  });

  setUp(() async {
    await getIt.reset();
    final storage = _MockStorage();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.read('PushPermissionStatusCubit'))
        .thenReturn(<String, dynamic>{'push_permission_prompted': true});
    when(() => storage.read('LocationCubit')).thenReturn(<String, dynamic>{
      'savedLocation': <String, dynamic>{
        'point': <String, dynamic>{'lat': 12.9716, 'lng': 77.5946},
        'savedAt': '2026-12-14T00:00:00.000Z',
      },
    });
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.delete(any())).thenAnswer((_) async {});
    HydratedBloc.storage = storage;

    accounts = StreamController<AuthAccount?>.broadcast();
    final auth = _MockAuthRepository();
    when(auth.accountChanges).thenAnswer((_) => accounts.stream);
    when(() => auth.currentAccount).thenReturn(_account);
    final sessions = _MockSessionRepository();
    when(sessions.startSession).thenAnswer((_) async => const Ok(_ready));
    final appLinks = _MockAppLinks();
    when(() => appLinks.uriLinkStream)
        .thenAnswer((_) => const Stream<Uri>.empty());
    when(appLinks.getInitialLink).thenAnswer((_) async => null);

    messaging = _MockMessaging();
    when(() => messaging.onMessage).thenAnswer((_) => const Stream.empty());
    when(() => messaging.onMessageOpenedApp)
        .thenAnswer((_) => const Stream.empty());
    when(() => messaging.onTokenRefresh)
        .thenAnswer((_) => const Stream.empty());
    when(messaging.getInitialMessage).thenAnswer((_) async => null);
    when(messaging.getToken).thenAnswer((_) async => null);
    final local = _MockLocalNotifications();
    when(() => local.createAndroidChannels(any())).thenAnswer((_) async {});
    when(() => local.initialize(onTap: any(named: 'onTap')))
        .thenAnswer((_) async {});

    notifications = FakeNotificationsRepository();
    themeCubit = ThemeCubit();
    serverStatusCubit = ServerStatusCubit();
    getIt
      ..registerSingleton<ThemeCubit>(themeCubit)
      ..registerSingleton<ServerStatusCubit>(serverStatusCubit)
      ..registerSingleton<AuthRepository>(auth)
      ..registerSingleton<SessionRepository>(sessions)
      ..registerSingleton<AppLinks>(appLinks)
      ..registerFactory<LocationCubit>(
        () => LocationCubit(_MockLocationService()),
      )
      ..registerFactory<UnreadNotificationsCubit>(
        () => UnreadNotificationsCubit(notifications),
      )
      ..registerFactory<InboxCubit>(() => InboxCubit(notifications))
      ..registerSingleton<PushService>(
        PushService(
          messaging: messaging,
          localNotifications: local,
          deviceTokenRepository: _MockDeviceTokens(),
          eventDedupe: EventDedupe(),
          platformOverride: DevicePlatform.android,
        ),
      );
  });

  tearDown(() async {
    await accounts.close();
    await notifications.close();
    await themeCubit.close();
    await serverStatusCubit.close();
    await getIt.reset();
    HydratedBloc.storage = null;
  });

  Future<void> signIn(WidgetTester tester) async {
    await tester.pumpWidget(const NearbaeApp());
    accounts.add(_account);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  Finder bellDot() => find.descendant(
    of: find.byKey(HomePage.notificationsKey),
    matching: find.byType(NbUnreadDot),
  );

  testWidgets('the bell shows a dot, opens the inbox and is then clear', (
    tester,
  ) async {
    notifications.onList = (_) => Ok(
      InboxPageData(
        items: [inboxItem('a', body: 'Aman paid ₹58', isRead: false)],
        unreadCount: notifications.markAllCalls == 0 ? 1 : 0,
      ),
    );
    await signIn(tester);
    expect(bellDot(), findsOneWidget);
    expect(find.bySemanticsLabel('Notifications, 1 unread'), findsOneWidget);

    await tester.tap(find.byKey(HomePage.notificationsKey));
    await tester.pumpAndSettle();
    expect(find.byType(InboxPage), findsOneWidget);
    expect(find.text('Aman paid ₹58'), findsOneWidget);
    expect(notifications.markAllCalls, 1);

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(InboxPage), findsNothing);
    expect(bellDot(), findsNothing);
  });

  testWidgets('a tapped push marks its inbox row read', (tester) async {
    when(messaging.getInitialMessage).thenAnswer(
      (_) async => const RemoteMessage(
        data: <String, dynamic>{
          'type': 'intent_expired',
          'route': '/',
          'notificationId': 'row-7',
        },
      ),
    );
    await signIn(tester);
    expect(notifications.markedIds, ['row-7']);
    expect(find.byType(HomePage), findsOneWidget);
  });
}
