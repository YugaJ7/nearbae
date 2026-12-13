import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/config/app_env.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';

/// [AuthRepository] on Firebase Auth + Google Sign-In 7 (ADR 0007).
///
/// Never logs emails, tokens or links.
@LazySingleton(as: AuthRepository)
class FirebaseAuthRepository implements AuthRepository {
  new(this._auth, this._google, this._env);

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
  final AppEnv _env;
  Future<void>? _googleReady;

  static const String androidPackageName = 'com.nearbae.app';
  static const String emailLinkPath = '/auth/email-link';

  @override
  // authStateChanges, not idTokenChanges: hourly token refreshes must not
  // look like a new sign-in (that would restart the session).
  Stream<AuthAccount?> accountChanges() =>
      _auth.authStateChanges().map(_toAccount).distinct();

  @override
  AuthAccount? get currentAccount => _toAccount(_auth.currentUser);

  @override
  Future<Result<void, AppFailure>> signInWithGoogle() async {
    try {
      await _ensureGoogleReady();
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        return const Err(AuthFailure(AuthFailureReason.unknown));
      }
      await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      return const Ok(null);
    } on GoogleSignInException catch (e) {
      return Err(
        AuthFailure(
          e.code == GoogleSignInExceptionCode.canceled
              ? AuthFailureReason.cancelled
              : AuthFailureReason.unknown,
        ),
      );
    } on FirebaseAuthException catch (e) {
      return Err(mapFirebaseAuthCode(e.code));
    }
  }

  @override
  Future<Result<void, AppFailure>> sendEmailLink(String email) => _guard(
    () => _auth.sendSignInLinkToEmail(
      email: email.trim(),
      actionCodeSettings: ActionCodeSettings(
        // linkDomain omitted: links come from <authDomain>/__/auth/links.
        url: Uri.parse(_env.webBaseUrl).resolve(emailLinkPath).toString(),
        handleCodeInApp: true,
        androidPackageName: androidPackageName,
        androidInstallApp: true,
      ),
    ),
  );

  @override
  bool isEmailSignInLink(Uri link) =>
      _auth.isSignInWithEmailLink(link.toString());

  @override
  Future<Result<void, AppFailure>> signInWithEmailLink({
    required String email,
    required Uri link,
  }) {
    if (!isEmailSignInLink(link)) {
      return Future.syncValue(
        const Err(AuthFailure(AuthFailureReason.invalidLink)),
      );
    }
    return _guard(
      () => _auth.signInWithEmailLink(
        email: email.trim(),
        emailLink: link.toString(),
      ),
    );
  }

  @override
  Future<void> signOut() async {
    // Google first so the account picker shows again next time.
    try {
      if (_googleReady != null) await _google.signOut();
    } on Object {
      // Best effort: the Firebase sign-out below is what matters.
    }
    await _auth.signOut();
  }

  /// `initialize` must run exactly once; a failed attempt may be retried.
  Future<void> _ensureGoogleReady() async {
    final ready = _googleReady ??= _google.initialize(
      serverClientId: _env.googleServerClientId.isEmpty
          ? null
          : _env.googleServerClientId,
    );
    try {
      await ready;
    } on Object {
      _googleReady = null;
      rethrow;
    }
  }

  Future<Result<void, AppFailure>> _guard(
    Future<Object?> Function() run,
  ) async {
    try {
      await run();
      return const Ok(null);
    } on FirebaseAuthException catch (e) {
      return Err(mapFirebaseAuthCode(e.code));
    }
  }

  static AuthAccount? _toAccount(User? user) => user == null
      ? null
      : AuthAccount(
          uid: user.uid,
          email: user.email,
          emailVerified: user.emailVerified,
        );
}

/// Maps a `FirebaseAuthException.code` to an [AppFailure].
AppFailure mapFirebaseAuthCode(String code) => switch (code) {
  'invalid-action-code' ||
  'expired-action-code' ||
  'invalid-email' => const AuthFailure(AuthFailureReason.invalidLink),
  'too-many-requests' ||
  'quota-exceeded' => const AuthFailure(AuthFailureReason.throttled),
  'user-disabled' => const AuthFailure(AuthFailureReason.accountDisabled),
  'network-request-failed' => const NetworkFailure(),
  _ => const AuthFailure(AuthFailureReason.unknown),
};
