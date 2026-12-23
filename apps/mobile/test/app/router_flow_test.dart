import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/app/app.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/presentation/cubit/location_cubit.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';

class _MockStorage extends Mock implements Storage;

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockSessionRepository extends Mock implements SessionRepository;

class _MockAppLinks extends Mock implements AppLinks;

class _MockLocationService extends Mock implements LocationService;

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
        .thenAnswer((_) => Stream<AuthAccount?>.value(null));
    when(() => authRepo.currentAccount).thenReturn(null);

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

  testWidgets('splash -> Get started -> onboarding -> Skip -> sign-in', (
    tester,
  ) async {
    await tester.pumpWidget(const NearbaeApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Get started'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Skip the delivery fee.'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in to Nearbae'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with email'), findsOneWidget);
  });

  group('after a failed session start', () {
    setUpAll(() => registerFallbackValue(Uri()));

    // Firebase keeps the user signed in, so signing in again with the same
    // account emits no account change.
    Future<void> openSignInWithFailedSession(WidgetTester tester) async {
      const account = AuthAccount(uid: 'uid-1', emailVerified: true);
      when(() => authRepo.accountChanges())
          .thenAnswer((_) => Stream<AuthAccount?>.value(account));
      when(() => authRepo.currentAccount).thenReturn(account);
      when(() => sessionRepo.startSession())
          .thenAnswer((_) async => const Err(NetworkFailure()));

      await tester.pumpWidget(const NearbaeApp());
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      verify(() => sessionRepo.startSession()).called(1);
    }

    testWidgets('Google with the same account starts the session again', (
      tester,
    ) async {
      await openSignInWithFailedSession(tester);
      when(() => authRepo.signInWithGoogle())
          .thenAnswer((_) async => const Ok(null));

      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();

      verify(() => sessionRepo.startSession()).called(1);
    });

    testWidgets('an email link for the same account starts it again', (
      tester,
    ) async {
      when(() => storage.read('PendingEmailCubit'))
          .thenReturn(<String, dynamic>{'email': 'a@example.com'});
      await openSignInWithFailedSession(tester);
      when(() => authRepo.isEmailSignInLink(any())).thenReturn(true);
      when(
        () => authRepo.signInWithEmailLink(
          email: any(named: 'email'),
          link: any(named: 'link'),
        ),
      ).thenAnswer((_) async => const Ok(null));

      linkController.add(Uri.parse('https://example.com/link'));
      await tester.pumpAndSettle();

      verify(() => sessionRepo.startSession()).called(1);
    });
  });
}
