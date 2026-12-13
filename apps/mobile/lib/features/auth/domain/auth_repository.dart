import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/auth/domain/auth_account.dart';

/// Contract for identity provider sign-in and account state operations.
abstract interface class AuthRepository {
  /// Emits whenever the signed-in account changes.
  Stream<AuthAccount?> accountChanges();

  /// Currently signed-in account, or `null` if signed out.
  AuthAccount? get currentAccount;

  /// Signs in with Google.
  Future<Result<void, AppFailure>> signInWithGoogle();

  /// Sends a passwordless email sign-in link to [email].
  Future<Result<void, AppFailure>> sendEmailLink(String email);

  /// Completes passwordless sign-in using [email] and the received [link].
  Future<Result<void, AppFailure>> signInWithEmailLink({
    required String email,
    required Uri link,
  });

  /// Returns `true` when [link] is a valid email sign-in link.
  bool isEmailSignInLink(Uri link);

  /// Signs the current user out.
  Future<void> signOut();
}
