import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';
import 'package:nearbae/core/realtime/realtime_lifecycle_controller.dart';
import 'package:nearbae/core/realtime/realtime_scope.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockSessionRepository extends Mock implements SessionRepository;

class _MockRealtimeClient extends Mock implements RealtimeClient;

class _MockAuthProvider extends Mock implements RealtimeAuthProvider;

class _MockSessionGate extends Mock implements RealtimeSessionGate;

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

void main() {
  late _MockAuthRepository authRepo;
  late _MockSessionRepository sessionRepo;
  late _MockRealtimeClient realtimeClient;
  late _MockAuthProvider authProvider;
  late _MockSessionGate sessionGate;
  late ServerStatusCubit serverStatusCubit;
  late RealtimeLifecycleController lifecycleController;
  late SessionBloc sessionBloc;
  late StreamController<AuthAccount?> accountController;
  late StreamController<RealtimeConnectionState> connController;
  late StreamController<SessionRevokedEvent> revokedController;
  late StreamController<void> unauthenticatedController;

  setUp(() {
    authRepo = _MockAuthRepository();
    sessionRepo = _MockSessionRepository();
    realtimeClient = _MockRealtimeClient();
    authProvider = _MockAuthProvider();
    sessionGate = _MockSessionGate();
    serverStatusCubit = ServerStatusCubit();

    accountController = StreamController<AuthAccount?>.broadcast();
    connController = StreamController<RealtimeConnectionState>.broadcast();
    revokedController = StreamController<SessionRevokedEvent>.broadcast();
    unauthenticatedController = StreamController<void>.broadcast();

    when(() => authRepo.accountChanges())
        .thenAnswer((_) => accountController.stream);
    when(() => authRepo.currentAccount).thenReturn(_account);
    when(() => authRepo.signOut()).thenAnswer((_) async {
      accountController.add(null);
    });
    when(() => sessionRepo.startSession())
        .thenAnswer((_) async => const Ok(_readyStart));

    when(() => realtimeClient.connectionState)
        .thenAnswer((_) => connController.stream);
    when(() => realtimeClient.sessionRevoked)
        .thenAnswer((_) => revokedController.stream);
    when(() => realtimeClient.unauthenticated)
        .thenAnswer((_) => unauthenticatedController.stream);
    when(() => realtimeClient.connect()).thenAnswer((_) async {});
    when(() => realtimeClient.disconnect()).thenReturn(null);

    lifecycleController = RealtimeLifecycleController(
      client: realtimeClient,
      authProvider: authProvider,
      sessionGate: sessionGate,
      serverStatusCubit: serverStatusCubit,
    );
    sessionBloc = SessionBloc(
      authRepository: authRepo,
      sessionRepository: sessionRepo,
    )..add(const SessionStarted());
  });

  tearDown(() async {
    await sessionBloc.close();
    await lifecycleController.dispose();
    await serverStatusCubit.close();
    await revokedController.close();
    await unauthenticatedController.close();
    await connController.close();
    await accountController.close();
  });

  Widget buildSubject() {
    return BlocProvider<SessionBloc>.value(
      value: sessionBloc,
      child: MaterialApp(
        theme: NbTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: RealtimeScope(
            realtimeClient: realtimeClient,
            lifecycleController: lifecycleController,
            child: const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }

  testWidgets('connects on SessionReady and disconnects on sign-out', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    verifyNever(() => realtimeClient.connect());

    accountController.add(_account);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    verify(() => realtimeClient.connect()).called(1);

    accountController.add(null);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    verify(() => realtimeClient.disconnect()).called(1);
  });

  testWidgets('a refused socket signs out only when the API refuses too', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    accountController.add(_account);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    when(() => sessionRepo.fetchMe())
        .thenAnswer((_) async => const Err(NetworkFailure()));
    unauthenticatedController.add(null);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(sessionBloc.state, isA<SessionReady>());

    const refused = ApiFailure(statusCode: 401, code: 'UNAUTHENTICATED');
    when(() => sessionRepo.fetchMe())
        .thenAnswer((_) async => const Err(refused));
    unauthenticatedController.add(null);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(sessionBloc.state, const SessionFailed(refused));
    verify(() => authRepo.signOut()).called(1);
  });

  testWidgets('suspension keeps the Firebase sign-in, deletion signs out', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    accountController.add(_account);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    revokedController.add(
      RtSessionRevokedEvent(
        eventId: 'evt-1',
        v: RtEnvelopeV.field1,
        sentAt: DateTime.utc(2026, 12, 14),
        data: const RtSessionRevoked(reason: RtSessionRevokedReason.suspended),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    expect(
      sessionBloc.state,
      const SessionFailed(SessionFailed.suspendedFailure),
    );
    verifyNever(() => authRepo.signOut());

    revokedController.add(
      RtSessionRevokedEvent(
        eventId: 'evt-2',
        v: RtEnvelopeV.field1,
        sentAt: DateTime.utc(2026, 12, 14),
        data: const RtSessionRevoked(reason: RtSessionRevokedReason.deleted),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    verify(() => authRepo.signOut()).called(1);
  });
}
