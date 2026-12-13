import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/session/domain/session_user.dart';

/// Contract for session and private profile operations against the API.
abstract interface class SessionRepository {
  /// Creates or refreshes the backend session for the current Firebase user.
  Future<Result<SessionStart, AppFailure>> startSession();

  /// Fetches the current user's private profile.
  Future<Result<SessionUser, AppFailure>> fetchMe();

  /// Records acceptance of the given terms and privacy policy versions.
  /// Always confirms the user is 18+.
  Future<Result<SessionUser, AppFailure>> acceptLegal({
    required String termsVersion,
    required String privacyVersion,
  });

  /// Updates the current user's profile fields.
  Future<Result<SessionUser, AppFailure>> updateProfile(ProfileDraft draft);

  /// Fetches the current terms and privacy policy versions from the server.
  Future<Result<({String terms, String privacy}), AppFailure>>
  fetchLegalVersions();
}
