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

const _user = SessionUser(
  id: 'u1',
  email: 'aditi@example.com',
  verified: true,
  displayName: 'Aditi',
  avatarColor: AvatarColorId.teal,
  gender: ProfileGender.female,
  upiId: 'aditi@upi',
);

const _otherUser = SessionUser(
  id: 'u2',
  email: 'rohan@example.com',
  verified: false,
);

const _onboardingLegal = OnboardingStatus(
  needsLegal: true,
  needsProfile: true,
  needsCircle: true,
);

const _onboardingDone = OnboardingStatus(
  needsLegal: false,
  needsProfile: false,
  needsCircle: true,
);

const _failure = NetworkFailure();

void main() {
  group('SessionUser, OnboardingStatus, SessionStart equality & hashCode', () {
    test('SessionUser supports equality and consistent hashCode', () {
      const a = SessionUser(
        id: 'u1',
        email: 'aditi@example.com',
        verified: true,
        displayName: 'Aditi',
        avatarColor: AvatarColorId.teal,
        gender: ProfileGender.female,
        upiId: 'aditi@upi',
      );
      const b = SessionUser(
        id: 'u1',
        email: 'aditi@example.com',
        verified: true,
        displayName: 'Aditi',
        avatarColor: AvatarColorId.teal,
        gender: ProfileGender.female,
        upiId: 'aditi@upi',
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(_otherUser)));
      expect(a.hashCode, isNot(equals(_otherUser.hashCode)));
    });

    test('OnboardingStatus supports equality and consistent hashCode', () {
      const a = OnboardingStatus(
        needsLegal: true,
        needsProfile: true,
        needsCircle: true,
      );
      const b = OnboardingStatus(
        needsLegal: true,
        needsProfile: true,
        needsCircle: true,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(_onboardingDone)));
    });

    test('SessionStart supports equality and consistent hashCode', () {
      const a = SessionStart(
        user: _user,
        onboarding: _onboardingLegal,
        isNewUser: true,
      );
      const b = SessionStart(
        user: _user,
        onboarding: _onboardingLegal,
        isNewUser: true,
      );
      const c = SessionStart(
        user: _otherUser,
        onboarding: _onboardingDone,
        isNewUser: false,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });

  group('SessionState equality, hashCode, and copyWith', () {
    test('unit states support equality and consistent hashCode', () {
      expect(const SessionUnknown(), equals(const SessionUnknown()));
      expect(
        const SessionUnknown().hashCode,
        equals(const SessionUnknown().hashCode),
      );
      expect(const SessionSignedOut(), equals(const SessionSignedOut()));
      expect(
        const SessionSignedOut().hashCode,
        equals(const SessionSignedOut().hashCode),
      );
      expect(const SessionStarting(), equals(const SessionStarting()));
      expect(
        const SessionStarting().hashCode,
        equals(const SessionStarting().hashCode),
      );
    });

    test('SessionFailed supports equality and consistent hashCode', () {
      const a = SessionFailed(_failure);
      const b = SessionFailed(_failure);
      const c = SessionFailed(AuthFailure(AuthFailureReason.cancelled));

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });

    test('SessionReady copyWith, equality, and hashCode', () {
      const initial = SessionReady(
        user: _user,
        onboarding: _onboardingLegal,
        actionFailure: _failure,
      );
      final preserved = initial.copyWith(isSubmitting: true);
      final cleared = initial.copyWith(clearActionFailure: true);

      expect(preserved.user, equals(_user));
      expect(preserved.onboarding, equals(_onboardingLegal));
      expect(preserved.isSubmitting, isTrue);
      expect(preserved.actionFailure, equals(_failure));

      expect(cleared.actionFailure, isNull);
      expect(cleared.isSubmitting, isFalse);

      expect(
        initial,
        equals(
          const SessionReady(
            user: _user,
            onboarding: _onboardingLegal,
            actionFailure: _failure,
          ),
        ),
      );
      expect(
        initial.hashCode,
        equals(
          const SessionReady(
            user: _user,
            onboarding: _onboardingLegal,
            actionFailure: _failure,
          ).hashCode,
        ),
      );
      expect(initial, isNot(equals(cleared)));
    });
  });

  group('SessionEvent constructors', () {
    test('constructs retry and profile submitted events', () {
      const draft = ProfileDraft(
        name: 'Aditi',
        gender: ProfileGender.female,
        avatarColor: AvatarColorId.teal,
        upiId: 'aditi@upi',
      );
      const retry = SessionRetryRequested();
      const submitted = SessionProfileSubmitted(draft);

      expect(retry, isA<SessionEvent>());
      expect(submitted.draft, equals(draft));
    });
  });

  group('SessionBloc uncovered paths', () {
    late _MockAuthRepository authRepo;
    late _MockSessionRepository sessionRepo;
    late StreamController<AuthAccount?> accountController;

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
      'emits SessionSignedOut on SessionRetryRequested when no account exists',
      build: buildBloc,
      seed: () => const SessionFailed(_failure),
      act: (bloc) => bloc.add(const SessionRetryRequested()),
      expect: () => [const SessionSignedOut()],
    );

    blocTest<SessionBloc, SessionState>(
      'retries startSession on SessionRetryRequested when signed in',
      setUp: () {
        when(() => authRepo.currentAccount).thenReturn(_account);
        when(() => sessionRepo.startSession()).thenAnswer(
          (_) async => const Ok(
            SessionStart(
              user: _user,
              onboarding: _onboardingDone,
              isNewUser: false,
            ),
          ),
        );
      },
      build: buildBloc,
      seed: () => const SessionFailed(_failure),
      act: (bloc) => bloc.add(const SessionRetryRequested()),
      expect: () => [
        const SessionStarting(),
        const SessionReady(user: _user, onboarding: _onboardingDone),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'emits actionFailure when acceptLegal fails during SessionLegalAccepted',
      setUp: () {
        when(() => sessionRepo.fetchLegalVersions()).thenAnswer(
          (_) async => const Ok((terms: '1.0', privacy: '1.0')),
        );
        when(
          () => sessionRepo.acceptLegal(
            termsVersion: '1.0',
            privacyVersion: '1.0',
          ),
        ).thenAnswer((_) async => const Err(_failure));
      },
      build: buildBloc,
      seed: () =>
          const SessionReady(user: _user, onboarding: _onboardingLegal),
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
          actionFailure: _failure,
        ),
      ],
    );
  });
}
