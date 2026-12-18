import 'dart:async';

import 'package:app_links/app_links.dart';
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
import 'package:nearbae/features/home/presentation/pages/home_page.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/presentation/cubit/location_cubit.dart';
import 'package:nearbae/features/onboarding/presentation/cubit/onboarding_status_cubit.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';

class _MockStorage extends Mock implements Storage;

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockSessionRepository extends Mock implements SessionRepository;

class _MockAppLinks extends Mock implements AppLinks;

class _MockLocationService extends Mock implements LocationService;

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

  testWidgets('NearbaeApp smoke test', (tester) async {
    final sessionBloc = SessionBloc(
      authRepository: authRepo,
      sessionRepository: sessionRepo,
    )..add(const SessionStarted());
    final onboardingCubit = OnboardingStatusCubit();
    final locationCubit = LocationCubit(_MockLocationService());
    final refresh = GoRouterRefreshStream(sessionBloc.stream);
    final router = createAppRouter(
      sessionBloc: sessionBloc,
      authRepository: authRepo,
      onboardingStatusCubit: onboardingCubit,
      locationCubit: locationCubit,
      refreshListenable: refresh,
      initialLocation: AppRoutes.home,
    );

    await tester.pumpWidget(NearbaeApp(router: router));
    accountController.add(_testAccount);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byKey(HomePage.startSearchingKey), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    refresh.dispose();
    await onboardingCubit.close();
    await locationCubit.close();
    unawaited(sessionBloc.close());
  }, timeout: const Timeout(Duration(seconds: 10)));
}
