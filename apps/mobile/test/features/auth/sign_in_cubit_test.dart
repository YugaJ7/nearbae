import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/auth/presentation/cubit/sign_in_cubit.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAuthRepository authRepo;

  setUp(() {
    authRepo = _MockAuthRepository();
  });

  blocTest<SignInCubit, SignInState>(
    'emits busy then idle on Google sign-in success',
    setUp: () {
      when(() => authRepo.signInWithGoogle())
          .thenAnswer((_) async => const Ok(null));
    },
    build: () => SignInCubit(authRepo),
    act: (cubit) => cubit.google(),
    expect: () => [const SignInState(isBusy: true), const SignInState()],
  );

  blocTest<SignInCubit, SignInState>(
    'emits busy then idle with no failure when cancelled',
    setUp: () {
      when(() => authRepo.signInWithGoogle()).thenAnswer(
        (_) async => const Err(AuthFailure(AuthFailureReason.cancelled)),
      );
    },
    build: () => SignInCubit(authRepo),
    act: (cubit) => cubit.google(),
    expect: () => [const SignInState(isBusy: true), const SignInState()],
  );

  blocTest<SignInCubit, SignInState>(
    'emits busy then failure on non-cancelled error',
    setUp: () {
      when(() => authRepo.signInWithGoogle())
          .thenAnswer((_) async => const Err(NetworkFailure()));
    },
    build: () => SignInCubit(authRepo),
    act: (cubit) => cubit.google(),
    expect: () => [
      const SignInState(isBusy: true),
      const SignInState(failure: NetworkFailure()),
    ],
  );

  test('calls onSignedIn after success only, not after a cancel', () async {
    var calls = 0;
    final cubit = SignInCubit(authRepo, onSignedIn: () => calls++);
    addTearDown(cubit.close);

    when(() => authRepo.signInWithGoogle()).thenAnswer(
      (_) async => const Err(AuthFailure(AuthFailureReason.cancelled)),
    );
    await cubit.google();
    expect(calls, 0);

    when(() => authRepo.signInWithGoogle())
        .thenAnswer((_) async => const Ok(null));
    await cubit.google();
    expect(calls, 1);
  });
}
