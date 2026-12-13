import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/config/app_env.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/auth/data/firebase_auth_repository.dart';

class _Auth extends Mock implements FirebaseAuth;

class _Google extends Mock implements GoogleSignIn;

class _User extends Mock implements User;

const _env = AppEnv(
  apiBaseUrl: 'http://localhost:3000',
  socketUrl: 'http://localhost:3000',
  webBaseUrl: 'https://nearbae-in.web.app',
  firebaseAuthDomain: 'nearbae-in.firebaseapp.com',
  googleServerClientId: '',
  enableDevTools: false,
);

void main() {
  late _Auth auth;
  late _Google google;
  late FirebaseAuthRepository repo;
  final link = Uri.parse(
    'https://nearbae-in.firebaseapp.com/__/auth/links?oob=1',
  );

  setUpAll(() {
    registerFallbackValue(ActionCodeSettings(url: 'https://x'));
  });

  setUp(() {
    auth = _Auth();
    google = _Google();
    repo = FirebaseAuthRepository(auth, google, _env);
  });

  test('sendEmailLink uses the ADR 0007 action code settings', () async {
    when(
      () => auth.sendSignInLinkToEmail(
        email: any(named: 'email'),
        actionCodeSettings: any(named: 'actionCodeSettings'),
      ),
    ).thenAnswer((_) async {});

    final result = await repo.sendEmailLink(' a@b.in ');

    expect(result.isOk, isTrue);
    final settings =
        verify(
              () => auth.sendSignInLinkToEmail(
                email: 'a@b.in',
                actionCodeSettings: captureAny(named: 'actionCodeSettings'),
              ),
            ).captured.single
            as ActionCodeSettings;
    expect(settings.url, 'https://nearbae-in.web.app/auth/email-link');
    expect(settings.handleCodeInApp, isTrue);
    expect(settings.androidPackageName, 'com.nearbae.app');
    expect(settings.linkDomain, isNull);
  });

  test(
    'signInWithEmailLink rejects a non-sign-in link without calling Firebase',
    () async {
      when(() => auth.isSignInWithEmailLink(any())).thenReturn(false);

      final result = await repo.signInWithEmailLink(
        email: 'a@b.in',
        link: link,
      );

      expect(
        result,
        const Err<void, AppFailure>(AuthFailure(AuthFailureReason.invalidLink)),
      );
      verifyNever(
        () => auth.signInWithEmailLink(
          email: any(named: 'email'),
          emailLink: any(named: 'emailLink'),
        ),
      );
    },
  );

  test('signInWithEmailLink maps an expired code to invalidLink', () async {
    when(() => auth.isSignInWithEmailLink(any())).thenReturn(true);
    when(
      () => auth.signInWithEmailLink(
        email: any(named: 'email'),
        emailLink: any(named: 'emailLink'),
      ),
    ).thenThrow(FirebaseAuthException(code: 'expired-action-code'));

    final result = await repo.signInWithEmailLink(email: 'a@b.in', link: link);

    expect(
      result,
      const Err<void, AppFailure>(AuthFailure(AuthFailureReason.invalidLink)),
    );
  });

  test('a cancelled Google sheet is AuthFailureReason.cancelled', () async {
    when(() => google.initialize(serverClientId: any(named: 'serverClientId')))
        .thenAnswer((_) async {});
    when(() => google.authenticate()).thenThrow(
      const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
    );

    final result = await repo.signInWithGoogle();

    expect(
      result,
      const Err<void, AppFailure>(AuthFailure(AuthFailureReason.cancelled)),
    );
    verify(() => google.initialize()).called(1);
  });

  test('signOut signs out of Firebase even if Google was never used', () async {
    when(() => auth.signOut()).thenAnswer((_) async {});

    await repo.signOut();

    verify(() => auth.signOut()).called(1);
    verifyNever(() => google.signOut());
  });

  test('mapFirebaseAuthCode', () {
    expect(
      mapFirebaseAuthCode('invalid-action-code'),
      const AuthFailure(AuthFailureReason.invalidLink),
    );
    expect(
      mapFirebaseAuthCode('too-many-requests'),
      const AuthFailure(AuthFailureReason.throttled),
    );
    expect(
      mapFirebaseAuthCode('user-disabled'),
      const AuthFailure(AuthFailureReason.accountDisabled),
    );
    expect(
      mapFirebaseAuthCode('network-request-failed'),
      const NetworkFailure(),
    );
    expect(
      mapFirebaseAuthCode('weird'),
      const AuthFailure(AuthFailureReason.unknown),
    );
  });

  test('accountChanges follows sign-in state, not token refreshes', () async {
    final user = _User();
    when(() => user.uid).thenReturn('u1');
    when(() => user.email).thenReturn('a@b.in');
    when(() => user.emailVerified).thenReturn(true);
    when(() => auth.authStateChanges())
        .thenAnswer((_) => Stream.fromIterable([null, user, user, null]));

    final accounts = await repo.accountChanges().toList();

    expect(accounts.map((a) => a?.uid), [null, 'u1', null]);
    verifyNever(() => auth.idTokenChanges());
  });
}
