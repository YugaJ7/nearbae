import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/app/app.dart';
import 'package:nearbae/app/router/app_router.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/presentation/cubit/circle_onboarding_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/join_circle_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/pending_invite_cubit.dart';
import 'package:nearbae/features/home/presentation/pages/home_page.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/presentation/cubit/location_cubit.dart';
import 'package:nearbae/features/onboarding/presentation/cubit/onboarding_status_cubit.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockStorage extends Mock implements Storage;

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockSessionRepository extends Mock implements SessionRepository;

class _MockAppLinks extends Mock implements AppLinks;

class _MockLocationService extends Mock implements LocationService;

class _MockCirclesRepository extends Mock implements CirclesRepository;

const _testAccount = AuthAccount(
  uid: 'uid-1',
  email: 'test@example.com',
  emailVerified: true,
);

const _testUser = SessionUser(
  id: 'u1',
  email: 'test@example.com',
  verified: true,
);

const _readyStart = SessionStart(
  user: _testUser,
  onboarding: OnboardingStatus(
    needsLegal: false,
    needsProfile: false,
    needsCircle: false,
  ),
  isNewUser: false,
);

void main() {
  late Storage storage;
  late ThemeCubit themeCubit;
  late ServerStatusCubit serverStatusCubit;
  late _MockAuthRepository authRepo;
  late _MockSessionRepository sessionRepo;
  late _MockAppLinks appLinks;
  late StreamController<AuthAccount?> accountController;
  late StreamController<Uri> linkController;

  setUp(() async {
    await getIt.reset();
    storage = _MockStorage();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.read('PushPermissionStatusCubit'))
        .thenReturn(<String, dynamic>{'push_permission_prompted': true});
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.delete(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    HydratedBloc.storage = storage;

    accountController = StreamController<AuthAccount?>.broadcast();
    linkController = StreamController<Uri>.broadcast();
    appLinks = _MockAppLinks();
    when(() => appLinks.uriLinkStream).thenAnswer((_) => linkController.stream);
    when(() => appLinks.getInitialLink()).thenAnswer((_) async => null);
    authRepo = _MockAuthRepository();
    sessionRepo = _MockSessionRepository();
    when(() => authRepo.accountChanges())
        .thenAnswer((_) => accountController.stream);
    when(() => authRepo.currentAccount).thenReturn(_testAccount);
    when(() => sessionRepo.startSession())
        .thenAnswer((_) async => const Ok(_readyStart));

    themeCubit = ThemeCubit();
    serverStatusCubit = ServerStatusCubit();
    getIt
      ..registerSingleton<ThemeCubit>(themeCubit)
      ..registerSingleton<ServerStatusCubit>(serverStatusCubit)
      ..registerSingleton<AuthRepository>(authRepo)
      ..registerSingleton<SessionRepository>(sessionRepo)
      ..registerSingleton<AppLinks>(appLinks)
      ..registerFactory<LocationCubit>(
        () => LocationCubit(_MockLocationService()),
      );
  });

  tearDown(() async {
    await linkController.close();
    await accountController.close();
    await themeCubit.close();
    await serverStatusCubit.close();
    await getIt.reset();
    HydratedBloc.storage = null;
  });

  testWidgets('default router starts on splash', (tester) async {
    await tester.pumpWidget(const NearbaeApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('builds with light and dark themes', (tester) async {
    final sessionBloc = SessionBloc(
      authRepository: authRepo,
      sessionRepository: sessionRepo,
    )..add(const SessionStarted());
    final onboardingCubit = OnboardingStatusCubit();
    final refresh = GoRouterRefreshStream(sessionBloc.stream);
    final locationCubit = LocationCubit(_MockLocationService())
      ..fromJson(<String, dynamic>{});
    when(() => storage.read('LocationCubit')).thenReturn(<String, dynamic>{
      'savedLocation': <String, dynamic>{
        'point': <String, dynamic>{'lat': 12.9716, 'lng': 77.5946},
        'savedAt': '2026-12-14T00:00:00.000Z',
      },
    });
    final savedLocationCubit = LocationCubit(_MockLocationService());
    final router = createAppRouter(
      sessionBloc: sessionBloc,
      authRepository: authRepo,
      onboardingStatusCubit: onboardingCubit,
      locationCubit: savedLocationCubit,
      refreshListenable: refresh,
      initialLocation: AppRoutes.home,
    );

    await tester.pumpWidget(NearbaeApp(router: router));
    accountController.add(_testAccount);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byKey(HomePage.startSearchingKey), findsOneWidget);

    themeCubit.setMode(ThemeMode.light);
    await tester.pumpAndSettle();
    final homeScaffoldFinder = find.descendant(
      of: find.byType(HomePage),
      matching: find.byType(Scaffold),
    );
    final lightScaffold = tester.widget<Scaffold>(homeScaffoldFinder);
    expect(lightScaffold.backgroundColor, NbColors.light.bgCanvas);

    themeCubit.setMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    final darkScaffold = tester.widget<Scaffold>(homeScaffoldFinder);
    expect(darkScaffold.backgroundColor, NbColors.dark.bgCanvas);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    refresh.dispose();
    await onboardingCubit.close();
    await locationCubit.close();
    await savedLocationCubit.close();
    unawaited(sessionBloc.close());
  });

  testWidgets('does not overflow at 360x640 with 1.3x text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final sessionBloc = SessionBloc(
      authRepository: authRepo,
      sessionRepository: sessionRepo,
    )..add(const SessionStarted());
    final onboardingCubit = OnboardingStatusCubit();
    final refresh = GoRouterRefreshStream(sessionBloc.stream);
    when(() => storage.read('LocationCubit')).thenReturn(<String, dynamic>{
      'savedLocation': <String, dynamic>{
        'point': <String, dynamic>{'lat': 12.9716, 'lng': 77.5946},
        'savedAt': '2026-12-14T00:00:00.000Z',
      },
    });
    final savedLocationCubit = LocationCubit(_MockLocationService());
    final router = createAppRouter(
      sessionBloc: sessionBloc,
      authRepository: authRepo,
      onboardingStatusCubit: onboardingCubit,
      locationCubit: savedLocationCubit,
      refreshListenable: refresh,
      initialLocation: AppRoutes.home,
    );

    await tester.pumpWidget(NearbaeApp(router: router));
    accountController.add(_testAccount);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    refresh.dispose();
    await onboardingCubit.close();
    await savedLocationCubit.close();
    unawaited(sessionBloc.close());
  });

  testWidgets('shows the connecting banner over the app while waking', (
    tester,
  ) async {
    final sessionBloc = SessionBloc(
      authRepository: authRepo,
      sessionRepository: sessionRepo,
    )..add(const SessionStarted());
    final onboardingCubit = OnboardingStatusCubit();
    final refresh = GoRouterRefreshStream(sessionBloc.stream);
    when(() => storage.read('LocationCubit')).thenReturn(<String, dynamic>{
      'savedLocation': <String, dynamic>{
        'point': <String, dynamic>{'lat': 12.9716, 'lng': 77.5946},
        'savedAt': '2026-12-14T00:00:00.000Z',
      },
    });
    final savedLocationCubit = LocationCubit(_MockLocationService());
    final router = createAppRouter(
      sessionBloc: sessionBloc,
      authRepository: authRepo,
      onboardingStatusCubit: onboardingCubit,
      locationCubit: savedLocationCubit,
      refreshListenable: refresh,
      initialLocation: AppRoutes.home,
    );

    await tester.pumpWidget(NearbaeApp(router: router));
    accountController.add(_testAccount);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Connecting to Nearbae…'), findsNothing);

    serverStatusCubit.serverSlow();
    await tester.pumpAndSettle();
    final text = tester.widget<Text>(find.text('Connecting to Nearbae…'));
    expect(text, isNotNull);
    final style = DefaultTextStyle.of(
      tester.element(find.text('Connecting to Nearbae…')),
    ).style;
    expect(style.decoration, isNot(TextDecoration.underline));

    serverStatusCubit.serverHealthy();
    await tester.pumpAndSettle();
    expect(find.text('Connecting to Nearbae…'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    refresh.dispose();
    await onboardingCubit.close();
    await savedLocationCubit.close();
    unawaited(sessionBloc.close());
  });

  testWidgets(
    'sign-out clears circle skip flag, saved location, and pending invite code',
    (tester) async {
      final circleOnboardingCubit = CircleOnboardingCubit()..skip();
      final pendingInviteCubit = PendingInviteCubit()..save('AB23CD45');
      final circlesRepo = _MockCirclesRepository();
      when(() => circlesRepo.preview(any())).thenAnswer(
        (_) async => const Ok(
          Circle(
            id: 'c1',
            name: 'Kaveri Hostel',
            type: CircleType.hostel,
            city: 'Bengaluru',
            memberCount: 12,
            isMember: false,
          ),
        ),
      );
      getIt
        ..registerSingleton<CircleOnboardingCubit>(circleOnboardingCubit)
        ..registerSingleton<PendingInviteCubit>(pendingInviteCubit)
        ..registerFactory<JoinCircleCubit>(() => JoinCircleCubit(circlesRepo));

      var locationReadCount = 0;
      when(() => storage.read('LocationCubit')).thenAnswer((_) {
        locationReadCount++;
        if (locationReadCount == 1) {
          return <String, dynamic>{
            'savedLocation': <String, dynamic>{
              'point': <String, dynamic>{'lat': 12.9716, 'lng': 77.5946},
              'savedAt': '2026-12-14T00:00:00.000Z',
            },
          };
        }
        return null;
      });

      final sessionBloc = SessionBloc(
        authRepository: authRepo,
        sessionRepository: sessionRepo,
      )..add(const SessionStarted());
      final onboardingCubit = OnboardingStatusCubit();
      final refresh = GoRouterRefreshStream(sessionBloc.stream);
      final router = createAppRouter(
        sessionBloc: sessionBloc,
        authRepository: authRepo,
        onboardingStatusCubit: onboardingCubit,
        circleOnboardingCubit: circleOnboardingCubit,
        pendingInviteCubit: pendingInviteCubit,
        refreshListenable: refresh,
        initialLocation: AppRoutes.home,
      );

      await tester.pumpWidget(NearbaeApp(router: router));
      accountController.add(_testAccount);
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      await tester.pumpAndSettle();

      final initialContext = tester.element(find.byType(Scaffold).first);
      final initialLocationCubit = initialContext.read<LocationCubit>();
      expect(circleOnboardingCubit.skipped, isTrue);
      expect(pendingInviteCubit.state, 'AB23CD45');
      expect(initialLocationCubit.hasLocation, isTrue);

      // Simulate real sign-out (Ready -> SignedOut).
      accountController.add(null);
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(circleOnboardingCubit.skipped, isFalse);
      expect(pendingInviteCubit.state, isNull);
      final afterContext = tester.element(find.byType(Scaffold).first);
      final afterLocationCubit = afterContext.read<LocationCubit>();
      expect(identical(initialLocationCubit, afterLocationCubit), isTrue);
      expect(afterLocationCubit.hasLocation, isFalse);
      verify(() => storage.delete('CircleOnboardingCubit')).called(1);
      verify(() => storage.delete('PendingInviteCubit')).called(1);
      verify(() => storage.delete('LocationCubit')).called(1);

      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
      refresh.dispose();
      await onboardingCubit.close();
      unawaited(sessionBloc.close());
    },
  );
}
