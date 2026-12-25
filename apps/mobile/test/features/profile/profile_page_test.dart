import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/profile/presentation/pages/profile_page.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockStorage extends Mock implements Storage;

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockSessionRepository extends Mock implements SessionRepository;

void main() {
  late Storage storage;
  late ThemeCubit themeCubit;
  late _MockAuthRepository authRepo;
  late _MockSessionRepository sessionRepo;
  late StreamController<AuthAccount?> accountController;
  late SessionBloc sessionBloc;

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
    accountController = StreamController<AuthAccount?>.broadcast();
    when(() => authRepo.accountChanges())
        .thenAnswer((_) => accountController.stream);
    when(() => authRepo.currentAccount).thenReturn(null);
    when(() => authRepo.signOut()).thenAnswer((_) async {
      accountController.add(null);
    });
    sessionBloc = SessionBloc(
      authRepository: authRepo,
      sessionRepository: sessionRepo,
    )..add(const SessionStarted());
  });

  tearDown(() async {
    await sessionBloc.close();
    await accountController.close();
    await themeCubit.close();
    HydratedBloc.storage = null;
  });

  Widget buildSubject({double textScale = 1.0}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: themeCubit),
        BlocProvider<SessionBloc>.value(value: sessionBloc),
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
        home: const ProfilePage(),
      ),
    );
  }

  testWidgets('renders title, account info, theme chips, and log out', (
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
      ratingUp: 3,
      ratingDown: 1,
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

    expect(find.text('Your profile'), findsOneWidget);
    expect(find.text('ACCOUNT'), findsOneWidget);
    expect(find.text('Aman Kumar'), findsOneWidget);
    expect(find.text('aman@example.com'), findsOneWidget);
    expect(find.text('APPEARANCE'), findsOneWidget);
    expect(find.text('₹240'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.byKey(ProfilePage.logoutKey), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
  });

  testWidgets('tapping theme chips updates ThemeCubit', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(themeCubit.state, ThemeMode.system);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(themeCubit.state, ThemeMode.dark);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(themeCubit.state, ThemeMode.light);

    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();
    expect(themeCubit.state, ThemeMode.system);
  });

  testWidgets('confirming log out calls signOut; cancelling does not', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(ProfilePage.logoutKey));
    await tester.tap(find.byKey(ProfilePage.logoutKey));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => authRepo.signOut());

    await tester.ensureVisible(find.byKey(ProfilePage.logoutKey));
    await tester.tap(find.byKey(ProfilePage.logoutKey));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log out').last);
    await tester.pumpAndSettle();
    verify(() => authRepo.signOut()).called(1);
  });

  testWidgets('does not overflow at 360x640 with 1.3x text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildSubject(textScale: 1.3));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
