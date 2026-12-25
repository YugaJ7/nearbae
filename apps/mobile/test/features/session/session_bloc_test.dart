import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockSessionRepository extends Mock implements SessionRepository;

const _account = AuthAccount(
  uid: 'uid-1',
  email: 'aditi@example.com',
  emailVerified: true,
);

const _user = SessionUser(id: 'u1', email: 'aditi@example.com', verified: true);

const _updatedUser = SessionUser(
  id: 'u1',
  email: 'aditi@example.com',
  verified: true,
  displayName: 'Aditi',
  avatarColor: AvatarColorId.teal,
  gender: ProfileGender.female,
  upiId: 'aditi@upi',
);

const _draft = ProfileDraft(
  name: 'Aditi',
  gender: ProfileGender.female,
  avatarColor: AvatarColorId.teal,
  upiId: 'aditi@upi',
);

const _onboardingLegal = OnboardingStatus(
  needsLegal: true,
  needsProfile: true,
  needsCircle: true,
);

const _onboardingProfile = OnboardingStatus(
  needsLegal: false,
  needsProfile: true,
  needsCircle: true,
);

const _onboardingDone = OnboardingStatus(
  needsLegal: false,
  needsProfile: false,
  needsCircle: true,
);

void main() {
  late _MockAuthRepository authRepo;
  late _MockSessionRepository sessionRepo;
  late StreamController<AuthAccount?> accountController;

  setUpAll(() {
    registerFallbackValue(_draft);
  });

  setUp(() {
    authRepo = _MockAuthRepository();
    sessionRepo = _MockSessionRepository();
    accountController = StreamController<AuthAccount?>.broadcast();

    when(() => authRepo.accountChanges())
        .thenAnswer((_) => accountController.stream);
    when(() => authRepo.currentAccount).thenReturn(null);
    when(() => authRepo.signOut()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await accountController.close();
  });

  SessionBloc buildBloc() =>
      SessionBloc(authRepository: authRepo, sessionRepository: sessionRepo);

  blocTest<SessionBloc, SessionState>(
    'emits SessionSignedOut when accountChanges emits null',
    build: buildBloc,
    act: (bloc) async {
      bloc.add(const SessionStarted());
      await Future<void>.delayed(Duration.zero);
      accountController.add(null);
    },
    expect: () => [const SessionSignedOut()],
  );

  blocTest<SessionBloc, SessionState>(
    'emits SessionStarting then SessionReady when startSession succeeds',
    setUp: () {
      when(() => sessionRepo.startSession()).thenAnswer(
        (_) async => const Ok(
          SessionStart(
            user: _user,
            onboarding: _onboardingLegal,
            isNewUser: true,
          ),
        ),
      );
    },
    build: buildBloc,
    act: (bloc) async {
      bloc.add(const SessionStarted());
      await Future<void>.delayed(Duration.zero);
      accountController.add(_account);
    },
    expect: () => [
      const SessionStarting(),
      const SessionReady(user: _user, onboarding: _onboardingLegal),
    ],
  );

  blocTest<SessionBloc, SessionState>(
    'ignores the same account emitted again while ready',
    setUp: () {
      when(() => sessionRepo.startSession()).thenAnswer(
        (_) async => const Ok(
          SessionStart(
            user: _user,
            onboarding: _onboardingLegal,
            isNewUser: false,
          ),
        ),
      );
    },
    build: buildBloc,
    act: (bloc) async {
      bloc.add(const SessionStarted());
      await Future<void>.delayed(Duration.zero);
      accountController.add(_account);
      await Future<void>.delayed(Duration.zero);
      accountController.add(_account);
    },
    expect: () => [
      const SessionStarting(),
      const SessionReady(user: _user, onboarding: _onboardingLegal),
    ],
    verify: (_) => verify(() => sessionRepo.startSession()).called(1),
  );

  for (final code in const [
    'UNAUTHENTICATED',
    'ACCOUNT_DELETED',
    'EMAIL_NOT_VERIFIED',
    'FORBIDDEN',
  ]) {
    blocTest<SessionBloc, SessionState>(
      'signs out and stays SessionFailed on ApiFailure($code)',
      setUp: () {
        when(
          () => sessionRepo.startSession(),
        ).thenAnswer((_) async => Err(ApiFailure(statusCode: 403, code: code)));
        when(() => authRepo.signOut()).thenAnswer((_) async {
          accountController.add(null);
        });
      },
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const SessionStarted());
        await Future<void>.delayed(Duration.zero);
        accountController.add(_account);
      },
      expect: () => [
        const SessionStarting(),
        SessionFailed(ApiFailure(statusCode: 403, code: code)),
      ],
      verify: (_) {
        verify(() => authRepo.signOut()).called(1);
      },
    );
  }

  blocTest<SessionBloc, SessionState>(
    'a suspended account stays signed in to Firebase',
    setUp: () => when(() => sessionRepo.startSession()).thenAnswer(
      (_) async =>
          const Err(ApiFailure(statusCode: 403, code: 'ACCOUNT_SUSPENDED')),
    ),
    build: buildBloc,
    act: (bloc) async {
      bloc.add(const SessionStarted());
      await Future<void>.delayed(Duration.zero);
      accountController.add(_account);
    },
    expect: () => [
      const SessionStarting(),
      isA<SessionFailed>().having((s) => s.isSuspended, 'isSuspended', isTrue),
    ],
    verify: (_) => verifyNever(() => authRepo.signOut()),
  );

  blocTest<SessionBloc, SessionState>(
    'SessionSuspended ends a ready session and is ignored otherwise',
    build: buildBloc,
    seed: () => const SessionReady(user: _user, onboarding: _onboardingLegal),
    act: (bloc) => bloc
      ..add(const SessionSuspended())
      ..add(const SessionSuspended()),
    expect: () => [const SessionFailed(SessionFailed.suspendedFailure)],
  );

  blocTest<SessionBloc, SessionState>(
    'a refresh that finds the account suspended ends the session',
    setUp: () => when(() => sessionRepo.fetchMe()).thenAnswer(
      (_) async =>
          const Err(ApiFailure(statusCode: 403, code: 'ACCOUNT_SUSPENDED')),
    ),
    build: buildBloc,
    seed: () => const SessionReady(user: _user, onboarding: _onboardingLegal),
    act: (bloc) => bloc.add(const SessionRefreshRequested()),
    expect: () => [const SessionFailed(SessionFailed.suspendedFailure)],
  );

  blocTest<SessionBloc, SessionState>(
    'does not sign out on non-fatal NetworkFailure',
    setUp: () {
      when(() => sessionRepo.startSession())
          .thenAnswer((_) async => const Err(NetworkFailure()));
    },
    build: buildBloc,
    act: (bloc) async {
      bloc.add(const SessionStarted());
      await Future<void>.delayed(Duration.zero);
      accountController.add(_account);
    },
    expect: () => [
      const SessionStarting(),
      const SessionFailed(NetworkFailure()),
    ],
    verify: (_) {
      verifyNever(() => authRepo.signOut());
    },
  );

  blocTest<SessionBloc, SessionState>(
    'SessionLegalAccepted fetches versions, accepts, and clears needsLegal',
    setUp: () {
      when(() => sessionRepo.fetchLegalVersions())
          .thenAnswer((_) async => const Ok((terms: '2.0', privacy: '1.5')));
      when(
        () =>
            sessionRepo.acceptLegal(termsVersion: '2.0', privacyVersion: '1.5'),
      ).thenAnswer((_) async => const Ok(_user));
    },
    build: buildBloc,
    seed: () => const SessionReady(user: _user, onboarding: _onboardingLegal),
    act: (bloc) => bloc.add(const SessionLegalAccepted()),
    expect: () => [
      const SessionReady(
        user: _user,
        onboarding: _onboardingLegal,
        isSubmitting: true,
      ),
      const SessionReady(user: _user, onboarding: _onboardingProfile),
    ],
  );

  blocTest<SessionBloc, SessionState>(
    'SessionLegalAccepted keeps Ready and sets actionFailure on error',
    setUp: () {
      when(() => sessionRepo.fetchLegalVersions())
          .thenAnswer((_) async => const Err(NetworkFailure()));
    },
    build: buildBloc,
    seed: () => const SessionReady(user: _user, onboarding: _onboardingLegal),
    act: (bloc) => bloc.add(const SessionLegalAccepted()),
    expect: () => [
      const SessionReady(
        user: _user,
        onboarding: _onboardingLegal,
        isSubmitting: true,
      ),
      const SessionReady(
        user: _user,
        onboarding: _onboardingLegal,
        actionFailure: NetworkFailure(),
      ),
    ],
  );

  blocTest<SessionBloc, SessionState>(
    'SessionProfileSubmitted updates user and clears needsProfile',
    setUp: () {
      when(() => sessionRepo.updateProfile(_draft))
          .thenAnswer((_) async => const Ok(_updatedUser));
    },
    build: buildBloc,
    seed: () => const SessionReady(user: _user, onboarding: _onboardingProfile),
    act: (bloc) => bloc.add(const SessionProfileSubmitted(_draft)),
    expect: () => [
      const SessionReady(
        user: _user,
        onboarding: _onboardingProfile,
        isSubmitting: true,
      ),
      const SessionReady(user: _updatedUser, onboarding: _onboardingDone),
    ],
  );

  blocTest<SessionBloc, SessionState>(
    'SessionProfileSubmitted keeps Ready and sets actionFailure on error',
    setUp: () {
      when(() => sessionRepo.updateProfile(_draft)).thenAnswer(
        (_) async =>
            const Err(ApiFailure(statusCode: 400, code: 'INVALID_UPI_ID')),
      );
    },
    build: buildBloc,
    seed: () => const SessionReady(user: _user, onboarding: _onboardingProfile),
    act: (bloc) => bloc.add(const SessionProfileSubmitted(_draft)),
    expect: () => [
      const SessionReady(
        user: _user,
        onboarding: _onboardingProfile,
        isSubmitting: true,
      ),
      const SessionReady(
        user: _user,
        onboarding: _onboardingProfile,
        actionFailure: ApiFailure(statusCode: 400, code: 'INVALID_UPI_ID'),
      ),
    ],
  );

  blocTest<SessionBloc, SessionState>(
    'SessionSignOutRequested calls authRepository.signOut()',
    setUp: () {
      when(() => authRepo.signOut()).thenAnswer((_) async {
        accountController.add(null);
      });
    },
    build: buildBloc,
    seed: () => const SessionReady(user: _user, onboarding: _onboardingDone),
    act: (bloc) async {
      bloc.add(const SessionStarted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SessionSignOutRequested());
    },
    expect: () => [const SessionSignedOut()],
    verify: (_) {
      verify(() => authRepo.signOut()).called(1);
    },
  );

  late Completer<Result<SessionUser, AppFailure>> profileGate;
  blocTest<SessionBloc, SessionState>(
    'a profile response after sign-out does not revive the session',
    setUp: () {
      profileGate = Completer<Result<SessionUser, AppFailure>>();
      when(() => sessionRepo.updateProfile(_draft))
          .thenAnswer((_) => profileGate.future);
    },
    build: buildBloc,
    seed: () => const SessionReady(user: _user, onboarding: _onboardingProfile),
    act: (bloc) async {
      bloc
        ..add(const SessionStarted())
        ..add(const SessionProfileSubmitted(_draft));
      await Future<void>.delayed(Duration.zero);
      accountController.add(null);
      await Future<void>.delayed(Duration.zero);
      profileGate.complete(const Ok(_updatedUser));
      await Future<void>.delayed(Duration.zero);
    },
    expect: () => [
      const SessionReady(
        user: _user,
        onboarding: _onboardingProfile,
        isSubmitting: true,
      ),
      const SessionSignedOut(),
    ],
  );

  blocTest<SessionBloc, SessionState>(
    'SessionRefreshRequested re-fetches me and flips verified while Ready',
    setUp: () {
      when(() => sessionRepo.fetchMe())
          .thenAnswer((_) async => const Ok(_user));
    },
    build: buildBloc,
    seed: () => const SessionReady(
      user: SessionUser(id: 'u1', email: 'aditi@example.com', verified: false),
      onboarding: _onboardingDone,
    ),
    act: (bloc) => bloc.add(const SessionRefreshRequested()),
    expect: () => [
      const SessionReady(
        user: _user,
        onboarding: OnboardingStatus(
          needsLegal: false,
          needsProfile: false,
          needsCircle: false,
        ),
      ),
    ],
    verify: (_) {
      verify(() => sessionRepo.fetchMe()).called(1);
    },
  );

  blocTest<SessionBloc, SessionState>(
    'SessionRefreshRequested keeps Ready state on transient fetchMe failure',
    setUp: () {
      when(() => sessionRepo.fetchMe())
          .thenAnswer((_) async => const Err(NetworkFailure()));
    },
    build: buildBloc,
    seed: () => const SessionReady(
      user: SessionUser(id: 'u1', email: 'aditi@example.com', verified: false),
      onboarding: _onboardingDone,
    ),
    act: (bloc) => bloc.add(const SessionRefreshRequested()),
    expect: () => <SessionState>[],
    verify: (_) {
      verify(() => sessionRepo.fetchMe()).called(1);
    },
  );

  blocTest<SessionBloc, SessionState>(
    'SessionRefreshRequested is a no-op when not Ready',
    build: buildBloc,
    seed: () => const SessionSignedOut(),
    act: (bloc) => bloc.add(const SessionRefreshRequested()),
    expect: () => <SessionState>[],
    verify: (_) {
      verifyNever(() => sessionRepo.fetchMe());
    },
  );

  group('signing in again after a failed start', () {
    late List<Result<SessionStart, AppFailure>> results;

    setUp(() {
      results = [
        const Err(NetworkFailure()),
        const Ok(
          SessionStart(
            user: _user,
            onboarding: _onboardingDone,
            isNewUser: false,
          ),
        ),
      ];
      when(() => authRepo.currentAccount).thenReturn(_account);
      when(() => sessionRepo.startSession())
          .thenAnswer((_) async => results.removeAt(0));
    });

    Future<void> failFirstStart(SessionBloc bloc) async {
      bloc.add(const SessionStarted());
      await Future<void>.delayed(Duration.zero);
      accountController.add(_account);
      await Future<void>.delayed(Duration.zero);
    }

    blocTest<SessionBloc, SessionState>(
      'starts the session although the account did not change',
      build: buildBloc,
      act: (bloc) async {
        await failFirstStart(bloc);
        bloc.add(const SessionRetryRequested());
      },
      expect: () => [
        const SessionStarting(),
        const SessionFailed(NetworkFailure()),
        const SessionStarting(),
        const SessionReady(user: _user, onboarding: _onboardingDone),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'leaves a different account to its own account change',
      build: buildBloc,
      act: (bloc) async {
        await failFirstStart(bloc);
        when(() => authRepo.currentAccount)
            .thenReturn(const AuthAccount(uid: 'uid-2', emailVerified: true));
        bloc.add(const SessionRetryRequested());
      },
      expect: () => [
        const SessionStarting(),
        const SessionFailed(NetworkFailure()),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'drops a late retry result after signing out',
      build: buildBloc,
      act: (bloc) async {
        await failFirstStart(bloc);
        final pending = Completer<Result<SessionStart, AppFailure>>();
        when(() => sessionRepo.startSession())
            .thenAnswer((_) => pending.future);
        bloc.add(const SessionRetryRequested());
        await Future<void>.delayed(Duration.zero);
        accountController.add(null);
        await Future<void>.delayed(Duration.zero);
        pending.complete(results.last);
      },
      expect: () => [
        const SessionStarting(),
        const SessionFailed(NetworkFailure()),
        const SessionStarting(),
        const SessionSignedOut(),
      ],
    );
  });

  blocTest<SessionBloc, SessionState>(
    'SessionRetryRequested does not restart a ready session',
    setUp: () => when(() => authRepo.currentAccount).thenReturn(_account),
    build: buildBloc,
    seed: () => const SessionReady(user: _user, onboarding: _onboardingDone),
    act: (bloc) => bloc.add(const SessionRetryRequested()),
    expect: () => const <SessionState>[],
    verify: (_) => verifyNever(() => sessionRepo.startSession()),
  );
}
