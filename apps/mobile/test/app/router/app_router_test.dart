import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/app/router/app_router.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/config/app_env.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart'
    hide IntentStatus, NearbyPerson;
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/dev/data/dev_seed_repository.dart';
import 'package:nearbae/features/dev/domain/location_override.dart';
import 'package:nearbae/features/dev/presentation/cubit/dev_menu_cubit.dart';
import 'package:nearbae/features/dev/presentation/pages/dev_menu_page.dart';
import 'package:nearbae/features/home/presentation/pages/home_page.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/presentation/cubit/location_cubit.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae/features/nearby/domain/nearby_repository.dart';
import 'package:nearbae/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:nearbae/features/nearby/presentation/pages/nearby_page.dart';
import 'package:nearbae/features/onboarding/presentation/cubit/onboarding_status_cubit.dart';
import 'package:nearbae/features/profile/presentation/pages/profile_page.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';
import 'package:nearbae/features/requests/domain/requests_repository.dart';
import 'package:nearbae/features/requests/presentation/cubit/outgoing_requests_cubit.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockStorage extends Mock implements Storage;

class _MockRequestsRepository extends Mock implements RequestsRepository;

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockSessionRepository extends Mock implements SessionRepository;

class _MockLocationService extends Mock implements LocationService;

class _MockIntentRepository extends Mock implements IntentRepository;

class _MockNearbyRepository extends Mock implements NearbyRepository;

class _MockRealtimeClient extends Mock implements RealtimeClient;

class _MockDevClient extends Mock implements api.DevClient;

const _env = AppEnv(
  apiBaseUrl: 'http://localhost:3000',
  socketUrl: 'http://localhost:3000',
  webBaseUrl: 'https://nearbae-in.web.app',
  firebaseAuthDomain: 'nearbae.firebaseapp.com',
  googleServerClientId: 'client-id',
  enableDevTools: true,
);

const _account = AuthAccount(
  uid: 'uid-1',
  email: 'test@example.com',
  emailVerified: true,
);

const _readyStart = SessionStart(
  user: SessionUser(id: 'u1', email: 'test@example.com', verified: true),
  onboarding: OnboardingStatus(
    needsLegal: false,
    needsProfile: false,
    needsCircle: false,
  ),
  isNewUser: false,
);

LiveIntent _activeIntent() {
  final now = DateTime.now().toUtc();
  return LiveIntent(
    id: 'intent-1',
    mode: IntentMode.needItem,
    platform: DeliveryPlatform.blinkit,
    itemName: 'Cold coffee',
    amountInr: 58,
    radiusM: RadiusM.m50,
    status: IntentStatus.active,
    renewCount: 0,
    expiresAt: now.add(const Duration(minutes: 25)),
    createdAt: now,
  );
}

void main() {
  late Storage storage;
  late _MockAuthRepository authRepo;
  late _MockSessionRepository sessionRepo;
  late _MockLocationService locationService;
  late _MockIntentRepository intentRepo;
  late _MockNearbyRepository nearbyRepo;
  late _MockRealtimeClient realtimeClient;
  late _MockDevClient devClient;
  late StreamController<AuthAccount?> accountController;
  late SessionBloc sessionBloc;
  late OnboardingStatusCubit onboardingCubit;
  late LocationCubit locationCubit;
  late ThemeCubit themeCubit;

  setUpAll(() {
    registerFallbackValue(const GeoPoint(lat: 0, lng: 0));
  });

  setUp(() async {
    await getIt.reset();
    storage = _MockStorage();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.read('LocationCubit')).thenReturn(<String, dynamic>{
      'savedLocation': <String, dynamic>{
        'point': <String, dynamic>{'lat': 12.9716, 'lng': 77.5946},
        'savedAt': '2026-12-14T00:00:00.000Z',
      },
    });
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.delete(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    HydratedBloc.storage = storage;

    accountController = StreamController<AuthAccount?>.broadcast();
    authRepo = _MockAuthRepository();
    sessionRepo = _MockSessionRepository();
    locationService = _MockLocationService();
    intentRepo = _MockIntentRepository();
    nearbyRepo = _MockNearbyRepository();
    realtimeClient = _MockRealtimeClient();
    devClient = _MockDevClient();

    when(() => authRepo.accountChanges())
        .thenAnswer((_) => accountController.stream);
    when(() => authRepo.currentAccount).thenReturn(_account);
    when(() => sessionRepo.startSession())
        .thenAnswer((_) async => const Ok(_readyStart));

    when(() => realtimeClient.currentState)
        .thenReturn(RealtimeConnectionState.disconnected);
    when(() => realtimeClient.connectionState)
        .thenAnswer((_) => const Stream.empty());
    when(() => realtimeClient.intentUpdated)
        .thenAnswer((_) => const Stream.empty());
    when(() => realtimeClient.nearbyChanged)
        .thenAnswer((_) => const Stream.empty());
    when(() => realtimeClient.onConnected)
        .thenAnswer((_) => const Stream.empty());
    when(() => realtimeClient.requestIncoming)
        .thenAnswer((_) => const Stream.empty());
    when(() => realtimeClient.requestUpdated)
        .thenAnswer((_) => const Stream.empty());
    final requestsRepo = _MockRequestsRepository();
    when(() => requestsRepo.listPending(RequestDirection.outgoing))
        .thenAnswer((_) async => const Ok([]));

    final intent = _activeIntent();
    when(() => intentRepo.current()).thenAnswer((_) async => Ok(intent));
    when(() => intentRepo.renew(any())).thenAnswer((_) async => Ok(intent));
    when(
      () => nearbyRepo.list(
        radiusM: any(named: 'radiusM'),
        at: any(named: 'at'),
      ),
    ).thenAnswer((_) async => const Ok(<NearbyPerson>[]));

    themeCubit = ThemeCubit();
    sessionBloc = SessionBloc(
      authRepository: authRepo,
      sessionRepository: sessionRepo,
    );
    onboardingCubit = OnboardingStatusCubit();
    locationCubit = LocationCubit(locationService)..skip();

    getIt
      ..registerSingleton<AppEnv>(_env)
      ..registerSingleton<ThemeCubit>(themeCubit)
      ..registerSingleton<LocationService>(locationService)
      ..registerFactory<LiveIntentCubit>(
        () => LiveIntentCubit.forTesting(
          intentRepo,
          realtimeClient,
          periodicTimer: (_, _) => Timer(Duration.zero, () {}),
        ),
      )
      ..registerFactory<NearbyBloc>(
        () => NearbyBloc(nearbyRepo, intentRepo, realtimeClient),
      )
      ..registerFactory<OutgoingRequestsCubit>(
        () => OutgoingRequestsCubit(requestsRepo, realtimeClient),
      )
      ..registerFactory<DevMenuCubit>(
        () => DevMenuCubit(
          _env,
          realtimeClient,
          LocationOverride(),
          locationService,
          DevSeedRepository.forTesting(devClient),
        ),
      );
  });

  tearDown(() async {
    await locationCubit.close();
    await onboardingCubit.close();
    await sessionBloc.close();
    await themeCubit.close();
    await accountController.close();
    await getIt.reset();
    HydratedBloc.storage = null;
  });

  Widget wrapWithProviders(Widget child) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: themeCubit),
        BlocProvider<SessionBloc>.value(value: sessionBloc),
        BlocProvider<OnboardingStatusCubit>.value(value: onboardingCubit),
        BlocProvider<LocationCubit>.value(value: locationCubit),
      ],
      child: child,
    );
  }

  testWidgets('/nearby renders NearbyPage and /nearby?renew=1 renews intent', (
    tester,
  ) async {
    final refresh = GoRouterRefreshStream(sessionBloc.stream);
    final router = createAppRouter(
      sessionBloc: sessionBloc,
      authRepository: authRepo,
      onboardingStatusCubit: onboardingCubit,
      locationCubit: locationCubit,
      refreshListenable: refresh,
    );

    await tester.pumpWidget(
      wrapWithProviders(
        MaterialApp.router(
          theme: NbTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    sessionBloc.add(const SessionStarted());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    accountController.add(_account);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    await tester.pump();
    router.go('${AppRoutes.nearby}?renew=1');
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byType(NearbyPage), findsOneWidget);
    verify(() => intentRepo.renew('intent-1')).called(1);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    refresh.dispose();
  });

  testWidgets('/dev is registered when enableDevTools is true', (tester) async {
    final refresh = GoRouterRefreshStream(sessionBloc.stream);
    final router = createAppRouter(
      sessionBloc: sessionBloc,
      authRepository: authRepo,
      onboardingStatusCubit: onboardingCubit,
      locationCubit: locationCubit,
      refreshListenable: refresh,
      enableDevTools: true,
    );

    await tester.pumpWidget(
      wrapWithProviders(
        MaterialApp.router(
          theme: NbTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    sessionBloc.add(const SessionStarted());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    accountController.add(_account);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    await tester.pump();
    router.go(AppRoutes.devMenu);
    await tester.pump();
    await tester.pump();

    expect(find.byType(DevMenuPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    refresh.dispose();
  });

  testWidgets('/dev is not registered when enableDevTools is false', (
    tester,
  ) async {
    final refresh = GoRouterRefreshStream(sessionBloc.stream);
    final router = createAppRouter(
      sessionBloc: sessionBloc,
      authRepository: authRepo,
      onboardingStatusCubit: onboardingCubit,
      locationCubit: locationCubit,
      refreshListenable: refresh,
    );

    await tester.pumpWidget(
      wrapWithProviders(
        MaterialApp.router(
          theme: NbTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    sessionBloc.add(const SessionStarted());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    accountController.add(_account);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    await tester.pump();
    router.go(AppRoutes.devMenu);
    await tester.pump();
    await tester.pump();

    expect(find.byType(DevMenuPage), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    refresh.dispose();
  });

  testWidgets('bottom nav switches between Home, Nearby, and Profile tabs', (
    tester,
  ) async {
    final refresh = GoRouterRefreshStream(sessionBloc.stream);
    final router = createAppRouter(
      sessionBloc: sessionBloc,
      authRepository: authRepo,
      onboardingStatusCubit: onboardingCubit,
      locationCubit: locationCubit,
      refreshListenable: refresh,
      initialLocation: AppRoutes.home,
      enableDevTools: true,
    );

    await tester.pumpWidget(
      wrapWithProviders(
        MaterialApp.router(
          theme: NbTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    sessionBloc.add(const SessionStarted());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    accountController.add(_account);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(NbBottomNav), findsOneWidget);
    expect(find.byKey(HomePage.startSearchingKey), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NbBottomNav),
        matching: find.text('Nearby'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(NearbyPage), findsOneWidget);
    expect(find.byType(NbBottomNav), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NbBottomNav),
        matching: find.text('Profile'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.byType(NbBottomNav), findsOneWidget);

    // Full-screen routes stay outside the shell.
    router.go(AppRoutes.devMenu);
    await tester.pumpAndSettle();
    expect(find.byType(DevMenuPage), findsOneWidget);
    expect(find.byType(NbBottomNav), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    refresh.dispose();
  });
}
