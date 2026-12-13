import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/pending_email_cubit.dart';

class _MockStorage extends Mock implements Storage;

class _MockAuthRepository extends Mock implements AuthRepository;

final Uri _authLink = Uri.parse(
  'https://nearbae-in.firebaseapp.com/__/auth/links?apiKey=test&mode=signIn&oobCode=abc',
);
final Uri _inviteLink = Uri.parse('https://nearbae.in/invite/123');

void main() {
  late Storage storage;
  late _MockAuthRepository authRepo;
  late PendingEmailCubit pendingEmailCubit;

  setUpAll(() {
    registerFallbackValue(_authLink);
  });

  setUp(() {
    storage = _MockStorage();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.delete(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    HydratedBloc.storage = storage;

    authRepo = _MockAuthRepository();
    pendingEmailCubit = PendingEmailCubit();
  });

  tearDown(() async {
    await pendingEmailCubit.close();
    HydratedBloc.storage = null;
  });

  blocTest<EmailLinkCubit, EmailLinkState>(
    'ignores non-sign-in links',
    setUp: () {
      when(() => authRepo.isEmailSignInLink(_inviteLink)).thenReturn(false);
    },
    build: () => EmailLinkCubit(
      authRepository: authRepo,
      pendingEmailCubit: pendingEmailCubit,
    ),
    act: (cubit) => cubit.handle(_inviteLink),
    expect: () => <EmailLinkState>[],
    verify: (_) {
      verifyNever(
        () => authRepo.signInWithEmailLink(
          email: any(named: 'email'),
          link: any(named: 'link'),
        ),
      );
    },
  );

  blocTest<EmailLinkCubit, EmailLinkState>(
    'same-device link signs in and clears pending email',
    setUp: () {
      pendingEmailCubit.save('user@example.com');
      when(() => authRepo.isEmailSignInLink(_authLink)).thenReturn(true);
      when(
        () => authRepo.signInWithEmailLink(
          email: 'user@example.com',
          link: _authLink,
        ),
      ).thenAnswer((_) async => const Ok(null));
    },
    build: () => EmailLinkCubit(
      authRepository: authRepo,
      pendingEmailCubit: pendingEmailCubit,
    ),
    act: (cubit) => cubit.handle(_authLink),
    expect: () => const <EmailLinkState>[
      EmailLinkSubmitting(),
      EmailLinkSucceeded(),
    ],
    verify: (_) {
      expect(pendingEmailCubit.state, isNull);
    },
  );

  blocTest<EmailLinkCubit, EmailLinkState>(
    'invalid link emits EmailLinkInvalid',
    setUp: () {
      pendingEmailCubit.save('user@example.com');
      when(() => authRepo.isEmailSignInLink(_authLink)).thenReturn(true);
      when(
        () => authRepo.signInWithEmailLink(
          email: 'user@example.com',
          link: _authLink,
        ),
      ).thenAnswer(
        (_) async => const Err(AuthFailure(AuthFailureReason.invalidLink)),
      );
    },
    build: () => EmailLinkCubit(
      authRepository: authRepo,
      pendingEmailCubit: pendingEmailCubit,
    ),
    act: (cubit) => cubit.handle(_authLink),
    expect: () => const <EmailLinkState>[
      EmailLinkSubmitting(),
      EmailLinkInvalid(),
    ],
  );

  blocTest<EmailLinkCubit, EmailLinkState>(
    'other failure emits EmailLinkError',
    setUp: () {
      pendingEmailCubit.save('user@example.com');
      when(() => authRepo.isEmailSignInLink(_authLink)).thenReturn(true);
      when(
        () => authRepo.signInWithEmailLink(
          email: 'user@example.com',
          link: _authLink,
        ),
      ).thenAnswer((_) async => const Err(NetworkFailure()));
    },
    build: () => EmailLinkCubit(
      authRepository: authRepo,
      pendingEmailCubit: pendingEmailCubit,
    ),
    act: (cubit) => cubit.handle(_authLink),
    expect: () => const <EmailLinkState>[
      EmailLinkSubmitting(),
      EmailLinkError(NetworkFailure()),
    ],
  );

  blocTest<EmailLinkCubit, EmailLinkState>(
    'other-device link emits EmailLinkNeedsEmail and confirmEmail completes it',
    setUp: () {
      when(() => authRepo.isEmailSignInLink(_authLink)).thenReturn(true);
      when(
        () => authRepo.signInWithEmailLink(
          email: 'other@example.com',
          link: _authLink,
        ),
      ).thenAnswer((_) async => const Ok(null));
    },
    build: () => EmailLinkCubit(
      authRepository: authRepo,
      pendingEmailCubit: pendingEmailCubit,
    ),
    act: (cubit) async {
      await cubit.handle(_authLink);
      await cubit.confirmEmail('other@example.com');
    },
    expect: () => <EmailLinkState>[
      EmailLinkNeedsEmail(_authLink),
      const EmailLinkSubmitting(),
      const EmailLinkSucceeded(),
    ],
    verify: (_) {
      expect(pendingEmailCubit.state, isNull);
    },
  );

  test('drops concurrent calls while submitting', () async {
    pendingEmailCubit.save('user@example.com');
    final completer = Completer<Result<void, AppFailure>>();
    when(() => authRepo.isEmailSignInLink(_authLink)).thenReturn(true);
    when(
      () => authRepo.signInWithEmailLink(
        email: 'user@example.com',
        link: _authLink,
      ),
    ).thenAnswer((_) => completer.future);

    final cubit = EmailLinkCubit(
      authRepository: authRepo,
      pendingEmailCubit: pendingEmailCubit,
    );

    final first = cubit.handle(_authLink);
    final second = cubit.handle(_authLink);
    completer.complete(const Ok(null));
    await Future.wait([first, second]);

    verify(
      () => authRepo.signInWithEmailLink(
        email: 'user@example.com',
        link: _authLink,
      ),
    ).called(1);
    expect(cubit.state, const EmailLinkSucceeded());
    await cubit.close();
  });

  blocTest<EmailLinkCubit, EmailLinkState>(
    'confirmEmail does nothing when no link is stored',
    build: () => EmailLinkCubit(
      authRepository: authRepo,
      pendingEmailCubit: pendingEmailCubit,
    ),
    act: (cubit) => cubit.confirmEmail('user@example.com'),
    expect: () => <EmailLinkState>[],
  );
}
