import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart' hide IntentStatus;
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/circles/presentation/widgets/join_circle_prompt.dart';
import 'package:nearbae/features/home/presentation/pages/home_page.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/intent/presentation/widgets/live_intent_strip_view.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockStorage extends Mock implements Storage;

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockSessionRepository extends Mock implements SessionRepository;

class _MockIntentRepository extends Mock implements IntentRepository;

class _MockRealtimeClient extends Mock implements RealtimeClient;

final _now = DateTime.utc(2026, 12, 14, 18, 30);

LiveIntent _activeIntent() {
  return LiveIntent(
    id: 'intent-1',
    platform: DeliveryPlatform.blinkit,
    cartValueInr: 140,
    freeDeliveryGapInr: 59,
    radiusM: RadiusM.m50,
    status: IntentStatus.active,
    renewCount: 0,
    expiresAt: _now.add(const Duration(minutes: 24)),
    createdAt: _now,
  );
}

void main() {
  late Storage storage;
  late ThemeCubit themeCubit;
  late _MockAuthRepository authRepo;
  late _MockSessionRepository sessionRepo;
  late _MockIntentRepository intentRepo;
  late _MockRealtimeClient realtimeClient;
  late StreamController<AuthAccount?> accountController;
  late SessionBloc sessionBloc;
  late LiveIntentCubit liveIntentCubit;

  setUp(() {
    storage = _MockStorage();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.delete(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    HydratedBloc.storage = storage;
    themeCubit = ThemeCubit();

    authRepo = _MockAuthRepository();
    sessionRepo = _MockSessionRepository();
    intentRepo = _MockIntentRepository();
    realtimeClient = _MockRealtimeClient();
    accountController = StreamController<AuthAccount?>.broadcast();

    when(() => authRepo.accountChanges())
        .thenAnswer((_) => accountController.stream);
    when(() => authRepo.currentAccount).thenReturn(null);
    when(() => authRepo.signOut()).thenAnswer((_) async {
      accountController.add(null);
    });
    when(() => realtimeClient.intentUpdated)
        .thenAnswer((_) => const Stream<IntentUpdatedEvent>.empty());

    sessionBloc = SessionBloc(
      authRepository: authRepo,
      sessionRepository: sessionRepo,
    )..add(const SessionStarted());
    liveIntentCubit = LiveIntentCubit.forTesting(
      intentRepo,
      realtimeClient,
      now: () => _now,
      periodicTimer: (_, _) => Timer(Duration.zero, () {})..cancel(),
    );
  });

  tearDown(() async {
    await liveIntentCubit.close();
    await sessionBloc.close();
    await accountController.close();
    await themeCubit.close();
    HydratedBloc.storage = null;
  });

  Widget buildSubject({
    double textScale = 1.0,
    bool circlesEnabled = false,
    VoidCallback? onStartSearching,
    VoidCallback? onOpenNearby,
    ValueChanged<LiveIntent>? onEditIntent,
    VoidCallback? onOpenDevMenu,
    ValueChanged<String>? onOpenGroup,
  }) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: themeCubit),
        BlocProvider<SessionBloc>.value(value: sessionBloc),
        BlocProvider<LiveIntentCubit>.value(value: liveIntentCubit),
      ],
      child: MaterialApp(
        theme: NbTheme.light(),
        darkTheme: NbTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: NbTextScaleClamp(child: child!),
        ),
        home: HomePage(
          circlesEnabled: circlesEnabled,
          onStartSearching: onStartSearching ?? () {},
          onOpenNearby: onOpenNearby ?? () {},
          onEditIntent: onEditIntent ?? (_) {},
          onOpenDevMenu: onOpenDevMenu,
          onOpenGroup: onOpenGroup,
          clock: () => DateTime(2026, 12, 17, 19),
        ),
      ),
    );
  }

  testWidgets(
    'renders greeting, savings hero, Start searching CTA, and no theme/logout',
    (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.text('Good evening, there.'), findsOneWidget);
      expect(find.text('DELIVERY FEES SAVED'), findsOneWidget);
      expect(find.text('₹0'), findsOneWidget);
      expect(find.text('No pooled orders yet'), findsOneWidget);
      expect(find.byKey(HomePage.startSearchingKey), findsOneWidget);
      expect(find.text('Start searching'), findsOneWidget);
      expect(find.text('System'), findsNothing);
      expect(find.text('Log out'), findsNothing);
    },
  );

  testWidgets('a user in a group gets "Open your group", not Start searching', (
    tester,
  ) async {
    const account = AuthAccount(
      uid: 'uid-1',
      email: 'aman@example.com',
      emailVerified: true,
    );
    when(() => authRepo.currentAccount).thenReturn(account);
    when(() => sessionRepo.startSession()).thenAnswer(
      (_) async => const Ok(
        SessionStart(
          user: SessionUser(
            id: 'u1',
            email: 'aman@example.com',
            verified: true,
            activeGroupId: 'grp-1',
          ),
          onboarding: OnboardingStatus(
            needsLegal: false,
            needsProfile: false,
            needsCircle: false,
          ),
          isNewUser: false,
        ),
      ),
    );
    String? opened;
    await tester.pumpWidget(buildSubject(onOpenGroup: (id) => opened = id));
    accountController.add(account);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.byKey(HomePage.startSearchingKey), findsNothing);
    await tester.tap(find.text('Open your group'));
    expect(opened, 'grp-1');
  });

  testWidgets('displays user first name and savings from SessionBloc', (
    tester,
  ) async {
    const account = AuthAccount(
      uid: 'uid-1',
      email: 'aman@example.com',
      emailVerified: true,
    );
    const user = SessionUser(
      id: 'u1',
      email: 'aman@example.com',
      displayName: 'Aman Kumar',
      verified: true,
      feesSavedInr: 240,
      ordersPooled: 8,
    );
    when(() => authRepo.currentAccount).thenReturn(account);
    when(() => sessionRepo.startSession()).thenAnswer(
      (_) async => const Ok(
        SessionStart(
          user: user,
          onboarding: OnboardingStatus(
            needsLegal: false,
            needsProfile: false,
            needsCircle: false,
          ),
          isNewUser: false,
        ),
      ),
    );

    await tester.pumpWidget(buildSubject());
    accountController.add(account);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('Good evening, Aman.'), findsOneWidget);
    expect(find.text('₹240'), findsOneWidget);
    expect(find.text('Across 8 pooled orders'), findsOneWidget);
  });

  testWidgets(
    'Start searching calls onStartSearching when no live intent exists',
    (tester) async {
      var started = 0;
      var openedNearby = 0;
      await tester.pumpWidget(
        buildSubject(
          onStartSearching: () => started++,
          onOpenNearby: () => openedNearby++,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(HomePage.startSearchingKey));
      await tester.pump();

      expect(started, 1);
      expect(openedNearby, 0);
    },
  );

  testWidgets(
    'shows live strip when intent is active and routes CTA/strip to Nearby',
    (tester) async {
      var started = 0;
      var openedNearby = 0;
      liveIntentCubit.setIntent(_activeIntent());

      await tester.pumpWidget(
        buildSubject(
          onStartSearching: () => started++,
          onOpenNearby: () => openedNearby++,
        ),
      );
      await tester.pump();

      expect(find.byType(LiveIntentStripView), findsOneWidget);

      await tester.tap(find.byKey(HomePage.startSearchingKey));
      await tester.pump();
      expect(started, 0);
      expect(openedNearby, 1);

      await tester.tap(find.byType(LiveIntentStripView));
      await tester.pump();
      expect(openedNearby, 2);
    },
  );

  testWidgets('long-pressing Home title calls onOpenDevMenu', (tester) async {
    var openedDev = 0;
    await tester.pumpWidget(buildSubject(onOpenDevMenu: () => openedDev++));
    await tester.pumpAndSettle();

    await tester.longPress(find.byKey(HomePage.titleKey));
    await tester.pump();

    expect(openedDev, 1);
  });

  testWidgets('does not overflow at 360x640 with 1.3x text scale', (
    tester,
  ) async {
    liveIntentCubit.setIntent(_activeIntent());
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildSubject(textScale: 1.3));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  group('JoinCirclePrompt visibility', () {
    const account = AuthAccount(
      uid: 'uid-1',
      email: 'a@example.com',
      emailVerified: true,
    );
    const unverifiedUser = SessionUser(
      id: 'u1',
      email: 'a@example.com',
      verified: false,
    );

    setUp(() {
      when(() => authRepo.currentAccount).thenReturn(account);
      when(() => sessionRepo.startSession()).thenAnswer(
        (_) async => const Ok(
          SessionStart(
            user: unverifiedUser,
            onboarding: OnboardingStatus(
              needsLegal: false,
              needsProfile: false,
              needsCircle: true,
            ),
            isNewUser: false,
          ),
        ),
      );
    });

    testWidgets('hides JoinCirclePrompt when circlesEnabled is false', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      accountController.add(account);
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      expect(find.byType(JoinCirclePrompt), findsNothing);
    });

    testWidgets('shows JoinCirclePrompt when circlesEnabled is true', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(circlesEnabled: true));
      accountController.add(account);
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      expect(find.byType(JoinCirclePrompt), findsOneWidget);
    });
  });
}
