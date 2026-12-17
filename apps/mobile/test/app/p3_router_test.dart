import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/app/app.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/config/app_env.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/presentation/bloc/circle_search_bloc.dart';
import 'package:nearbae/features/circles/presentation/cubit/invite_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/join_circle_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/request_circle_cubit.dart';
import 'package:nearbae/features/circles/presentation/pages/choose_circle_page.dart';
import 'package:nearbae/features/circles/presentation/pages/invite_friends_page.dart';
import 'package:nearbae/features/circles/presentation/pages/request_circle_page.dart';
import 'package:nearbae/features/circles/presentation/pages/verify_circle_page.dart';
import 'package:nearbae/features/circles/presentation/widgets/join_circle_prompt.dart';
import 'package:nearbae/features/home/presentation/pages/home_page.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/presentation/cubit/location_cubit.dart';
import 'package:nearbae/features/location/presentation/pages/location_off_view.dart';
import 'package:nearbae/features/location/presentation/pages/set_location_page.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/domain/session_user.dart';

class _MockStorage extends Mock implements Storage;

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockSessionRepository extends Mock implements SessionRepository;

class _MockAppLinks extends Mock implements AppLinks;

class _MockCirclesRepository extends Mock implements CirclesRepository;

class _MockLocationService extends Mock implements LocationService;

const _circlesOnEnv = AppEnv(
  apiBaseUrl: 'https://api.example.com',
  socketUrl: 'https://api.example.com',
  webBaseUrl: 'https://nearbae-in.web.app',
  firebaseAuthDomain: 'nearbae.firebaseapp.com',
  googleServerClientId: 'client-id',
  enableDevTools: false,
  circlesEnabled: true,
);

const _circlesOffEnv = AppEnv(
  apiBaseUrl: 'https://api.example.com',
  socketUrl: 'https://api.example.com',
  webBaseUrl: 'https://nearbae-in.web.app',
  firebaseAuthDomain: 'nearbae.firebaseapp.com',
  googleServerClientId: 'client-id',
  enableDevTools: false,
);

const _account = AuthAccount(
  uid: 'uid-1',
  email: 'aditi@example.com',
  emailVerified: true,
);

const _unverifiedUser = SessionUser(
  id: 'u1',
  email: 'aditi@example.com',
  verified: false,
  gender: ProfileGender.female,
);

const _testCircle = Circle(
  id: 'c1',
  name: 'Kaveri Hostel',
  type: CircleType.hostel,
  city: 'Bengaluru',
  memberCount: 12,
  isMember: false,
);

const _verifiedUser = SessionUser(
  id: 'u1',
  email: 'aditi@example.com',
  verified: true,
  gender: ProfileGender.female,
);

const _testMyCircle = MyCircle(
  circle: _testCircle,
  role: CircleRole.member,
  verifiedBy: CircleVerifiedBy.code,
);

void main() {
  late Storage storage;
  late ThemeCubit themeCubit;
  late ServerStatusCubit serverStatusCubit;
  late _MockAuthRepository authRepo;
  late _MockSessionRepository sessionRepo;
  late _MockAppLinks appLinks;
  late _MockCirclesRepository circlesRepo;
  late _MockLocationService locationService;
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
    when(() => authRepo.accountChanges())
        .thenAnswer((_) => accountController.stream);
    when(() => authRepo.currentAccount).thenReturn(_account);

    sessionRepo = _MockSessionRepository();
    when(() => sessionRepo.startSession()).thenAnswer(
      (_) async => const Ok(
        SessionStart(
          user: _unverifiedUser,
          onboarding: OnboardingStatus(
            needsLegal: false,
            needsProfile: false,
            needsCircle: true,
          ),
          isNewUser: false,
        ),
      ),
    );

    circlesRepo = _MockCirclesRepository();
    when(() => circlesRepo.mine()).thenAnswer((_) async => const Ok([]));
    when(
      () => circlesRepo.search(
        query: any(named: 'query'),
        near: any(named: 'near'),
      ),
    ).thenAnswer((_) async => const Ok([_testCircle]));
    when(() => circlesRepo.preview(any()))
        .thenAnswer((_) async => const Ok(_testCircle));
    when(() => circlesRepo.inviteLink(any())).thenAnswer(
      (_) async => const Ok(
        InviteLink(
          code: 'AB23CD45',
          url: 'https://nearbae-in.web.app/join/AB23CD45',
        ),
      ),
    );

    locationService = _MockLocationService();

    themeCubit = ThemeCubit();
    serverStatusCubit = ServerStatusCubit();

    getIt
      ..registerSingleton<AppEnv>(_circlesOnEnv)
      ..registerSingleton<ThemeCubit>(themeCubit)
      ..registerSingleton<ServerStatusCubit>(serverStatusCubit)
      ..registerSingleton<AuthRepository>(authRepo)
      ..registerSingleton<SessionRepository>(sessionRepo)
      ..registerSingleton<AppLinks>(appLinks)
      ..registerSingleton<CirclesRepository>(circlesRepo)
      ..registerSingleton<LocationService>(locationService)
      ..registerFactory<CircleSearchBloc>(() => CircleSearchBloc(circlesRepo))
      ..registerFactory<JoinCircleCubit>(() => JoinCircleCubit(circlesRepo))
      ..registerFactory<RequestCircleCubit>(
        () => RequestCircleCubit(circlesRepo, locationService),
      )
      ..registerFactory<InviteCubit>(() => InviteCubit(circlesRepo))
      ..registerFactory<LocationCubit>(() => LocationCubit(locationService));
  });

  tearDown(() async {
    await linkController.close();
    await accountController.close();
    await themeCubit.close();
    await serverStatusCubit.close();
    await getIt.reset();
    HydratedBloc.storage = null;
  });

  Future<void> pumpSignedInApp(WidgetTester tester) async {
    await tester.pumpWidget(const NearbaeApp());
    accountController.add(_account);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pumpAndSettle();
  }

  testWidgets('unverified user routes to ChooseCirclePage and skip goes to '
      'SetLocationPage', (tester) async {
    await pumpSignedInApp(tester);

    expect(find.byType(ChooseCirclePage), findsOneWidget);

    await tester.tap(find.text('Skip, use location only'));
    await tester.pumpAndSettle();

    expect(find.byType(SetLocationPage), findsOneWidget);
  });

  testWidgets('unverified user skips circle, hits deniedForever location, and '
      'Skip for now navigates to home', (tester) async {
    when(() => locationService.currentFix())
        .thenAnswer((_) async => const LocationDeniedForever());

    await pumpSignedInApp(tester);
    expect(find.byType(ChooseCirclePage), findsOneWidget);

    await tester.tap(find.text('Skip, use location only'));
    await tester.pumpAndSettle();
    expect(find.byType(SetLocationPage), findsOneWidget);

    await tester.tap(find.text('Use this location'));
    await tester.pumpAndSettle();
    expect(find.byType(LocationOffView), findsOneWidget);
    expect(find.text('Open settings'), findsOneWidget);

    await tester.tap(find.text('Skip for now'));
    await tester.pumpAndSettle();

    expect(find.byKey(HomePage.startSearchingKey), findsOneWidget);
    expect(find.byType(JoinCirclePrompt), findsOneWidget);
  });

  testWidgets('selecting a circle navigates to VerifyCirclePage', (
    tester,
  ) async {
    await pumpSignedInApp(tester);
    expect(find.byType(ChooseCirclePage), findsOneWidget);

    await tester.tap(find.text('Kaveri Hostel'));
    await tester.pumpAndSettle();

    expect(find.byType(VerifyCirclePage), findsOneWidget);
  });

  testWidgets('tapping request circle opens RequestCirclePage', (tester) async {
    await pumpSignedInApp(tester);
    expect(find.byType(ChooseCirclePage), findsOneWidget);

    final requestCta = find.text('Can’t find your circle? Request one');
    await tester.ensureVisible(requestCta);
    await tester.tap(requestCta);
    await tester.pumpAndSettle();
    expect(find.byType(RequestCirclePage), findsOneWidget);
  });

  testWidgets(
    'pending /join/<CODE> link opens VerifyCirclePage after sign-in',
    (tester) async {
      when(() => appLinks.getInitialLink()).thenAnswer(
        (_) async => Uri.parse('https://nearbae-in.web.app/join/ab23cd45'),
      );

      await pumpSignedInApp(tester);

      expect(find.byType(VerifyCirclePage), findsOneWidget);
      verify(() => circlesRepo.preview('AB23CD45')).called(1);
    },
  );

  testWidgets('skipped unverified user with location sees JoinCirclePrompt on '
      'home', (tester) async {
    when(() => storage.read('CircleOnboardingCubit'))
        .thenReturn(<String, dynamic>{'skipped': true});
    when(() => storage.read('LocationCubit')).thenReturn(<String, dynamic>{
      'savedLocation': <String, dynamic>{
        'point': <String, dynamic>{'lat': 12.9716, 'lng': 77.5946},
        'savedAt': '2026-12-14T00:00:00.000Z',
      },
    });

    await pumpSignedInApp(tester);

    expect(find.byType(JoinCirclePrompt), findsOneWidget);
  });

  testWidgets('system back from /circles/request returns to /circles', (
    tester,
  ) async {
    await pumpSignedInApp(tester);
    expect(find.byType(ChooseCirclePage), findsOneWidget);

    final requestCta = find.text('Can’t find your circle? Request one');
    await tester.ensureVisible(requestCta);
    await tester.tap(requestCta);
    await tester.pumpAndSettle();
    expect(find.byType(RequestCirclePage), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ChooseCirclePage), findsOneWidget);
  });

  testWidgets(
    'system back from /circles/verify clears pending invite and returns to '
    '/circles',
    (tester) async {
      when(() => appLinks.getInitialLink()).thenAnswer(
        (_) async => Uri.parse('https://nearbae-in.web.app/join/ab23cd45'),
      );

      await pumpSignedInApp(tester);
      expect(find.byType(VerifyCirclePage), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ChooseCirclePage), findsOneWidget);
      verify(() => storage.delete('PendingInviteCubit')).called(1);
    },
  );

  testWidgets('invite route renders InviteFriendsPage', (tester) async {
    await pumpSignedInApp(tester);
    final ctx = tester.element(find.byType(ChooseCirclePage));
    final path = AppRoutes.circlesInvitePath('c1', name: 'Kaveri Hostel');
    expect(path, '/circles/c1/invite?name=Kaveri+Hostel');

    ctx.go(path);
    await tester.pumpAndSettle();

    expect(find.byType(InviteFriendsPage), findsOneWidget);
    verify(() => circlesRepo.inviteLink('c1')).called(1);
  });

  group('refresh before navigation after join/create', () {
    void stubSavedLocation() {
      when(() => storage.read('LocationCubit')).thenReturn(<String, dynamic>{
        'savedLocation': <String, dynamic>{
          'point': <String, dynamic>{'lat': 12.9716, 'lng': 77.5946},
          'savedAt': '2026-12-14T00:00:00.000Z',
        },
      });
    }

    testWidgets('unverified user joins circle, waits for refresh, lands on '
        'SetLocationPage when no saved location', (tester) async {
      final fetchCompleter = Completer<Result<SessionUser, AppFailure>>();
      when(() => sessionRepo.fetchMe())
          .thenAnswer((_) => fetchCompleter.future);

      await pumpSignedInApp(tester);
      await tester.tap(find.text('Kaveri Hostel'));
      await tester.pumpAndSettle();
      expect(find.byType(VerifyCirclePage), findsOneWidget);

      tester
          .widget<VerifyCirclePage>(find.byType(VerifyCirclePage))
          .onJoined(_testMyCircle);
      await tester.pump();

      // Still waiting for refresh; must not have bounced back to chooser.
      expect(find.byType(VerifyCirclePage), findsOneWidget);

      fetchCompleter.complete(const Ok(_verifiedUser));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      expect(find.byType(SetLocationPage), findsOneWidget);
      verify(() => sessionRepo.fetchMe()).called(1);
    });

    testWidgets(
      'unverified user joins circle, waits for refresh, lands on home when '
      'location is saved',
      (tester) async {
        stubSavedLocation();
        final fetchCompleter = Completer<Result<SessionUser, AppFailure>>();
        when(() => sessionRepo.fetchMe())
            .thenAnswer((_) => fetchCompleter.future);

        await pumpSignedInApp(tester);
        await tester.tap(find.text('Kaveri Hostel'));
        await tester.pumpAndSettle();
        expect(find.byType(VerifyCirclePage), findsOneWidget);

        tester
            .widget<VerifyCirclePage>(find.byType(VerifyCirclePage))
            .onJoined(_testMyCircle);
        await tester.pump();
        expect(find.byType(VerifyCirclePage), findsOneWidget);

        fetchCompleter.complete(const Ok(_verifiedUser));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pumpAndSettle();

        expect(find.byKey(HomePage.startSearchingKey), findsOneWidget);
        expect(find.byType(JoinCirclePrompt), findsNothing);
        verify(() => sessionRepo.fetchMe()).called(1);
      },
    );

    testWidgets(
      'unverified user creates circle -> invite -> done waits for refresh and '
      'lands on SetLocationPage when no saved location',
      (tester) async {
        final fetchCompleter = Completer<Result<SessionUser, AppFailure>>();
        when(() => sessionRepo.fetchMe())
            .thenAnswer((_) => fetchCompleter.future);

        await pumpSignedInApp(tester);
        final requestCta = find.text('Can’t find your circle? Request one');
        await tester.ensureVisible(requestCta);
        await tester.tap(requestCta);
        await tester.pumpAndSettle();
        expect(find.byType(RequestCirclePage), findsOneWidget);

        tester
            .widget<RequestCirclePage>(find.byType(RequestCirclePage))
            .onCreated(_testMyCircle);
        await tester.pumpAndSettle();
        expect(find.byType(InviteFriendsPage), findsOneWidget);

        // User taps Done before the refresh started by onCreated completes.
        tester
            .widget<InviteFriendsPage>(find.byType(InviteFriendsPage))
            .onDone();
        await tester.pump();
        expect(find.byType(InviteFriendsPage), findsOneWidget);

        fetchCompleter.complete(const Ok(_verifiedUser));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pumpAndSettle();

        expect(find.byType(SetLocationPage), findsOneWidget);
        verify(() => sessionRepo.fetchMe()).called(1);
      },
    );

    testWidgets(
      'unverified user creates circle -> invite -> done waits for refresh and '
      'lands on home when location is saved',
      (tester) async {
        stubSavedLocation();
        final fetchCompleter = Completer<Result<SessionUser, AppFailure>>();
        when(() => sessionRepo.fetchMe())
            .thenAnswer((_) => fetchCompleter.future);

        await pumpSignedInApp(tester);
        final requestCta = find.text('Can’t find your circle? Request one');
        await tester.ensureVisible(requestCta);
        await tester.tap(requestCta);
        await tester.pumpAndSettle();
        expect(find.byType(RequestCirclePage), findsOneWidget);

        tester
            .widget<RequestCirclePage>(find.byType(RequestCirclePage))
            .onCreated(_testMyCircle);
        await tester.pumpAndSettle();
        expect(find.byType(InviteFriendsPage), findsOneWidget);

        tester
            .widget<InviteFriendsPage>(find.byType(InviteFriendsPage))
            .onDone();
        await tester.pump();
        expect(find.byType(InviteFriendsPage), findsOneWidget);

        fetchCompleter.complete(const Ok(_verifiedUser));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pumpAndSettle();

        expect(find.byKey(HomePage.startSearchingKey), findsOneWidget);
        expect(find.byType(JoinCirclePrompt), findsNothing);
        verify(() => sessionRepo.fetchMe()).called(1);
      },
    );
  });

  group('circlesEnabled = false', () {
    setUp(() async {
      await getIt.unregister<AppEnv>();
      getIt.registerSingleton<AppEnv>(_circlesOffEnv);
    });

    testWidgets(
      'unverified user skips circle step and lands on SetLocationPage',
      (tester) async {
        await pumpSignedInApp(tester);

        expect(find.byType(SetLocationPage), findsOneWidget);
        expect(find.byType(ChooseCirclePage), findsNothing);
      },
    );

    testWidgets(
      'pending /join/<CODE> link does not open VerifyCirclePage when circles OFF',
      (tester) async {
        when(() => appLinks.getInitialLink()).thenAnswer(
          (_) async => Uri.parse('https://nearbae-in.web.app/join/ab23cd45'),
        );

        await pumpSignedInApp(tester);

        expect(find.byType(SetLocationPage), findsOneWidget);
        expect(find.byType(VerifyCirclePage), findsNothing);
        verifyNever(() => circlesRepo.preview(any()));
      },
    );

    testWidgets('unverified user with saved location lands on home without '
        'JoinCirclePrompt', (tester) async {
      when(() => storage.read('LocationCubit')).thenReturn(<String, dynamic>{
        'savedLocation': <String, dynamic>{
          'point': <String, dynamic>{'lat': 12.9716, 'lng': 77.5946},
          'savedAt': '2026-12-14T00:00:00.000Z',
        },
      });

      await pumpSignedInApp(tester);

      expect(find.byKey(HomePage.startSearchingKey), findsOneWidget);
      expect(find.byType(JoinCirclePrompt), findsNothing);
    });
  });
}
