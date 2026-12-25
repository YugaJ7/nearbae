import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/core/network/interceptors.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/session/data/session_mapper.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart';

/// [SessionRepository] backed by the generated [AuthClient], [MeClient], and
/// [LegalClient].
@LazySingleton(as: SessionRepository)
final class ApiSessionRepository implements SessionRepository {
  new(this._authClient, this._meClient, this._legalClient);

  final AuthClient _authClient;
  final MeClient _meClient;
  final LegalClient _legalClient;

  @override
  Future<Result<SessionStart, AppFailure>> startSession() async {
    try {
      // Get-or-create on the server, so repeating it is safe. It is often the
      // first call after a cold start, which outlasts one request timeout.
      final response = await _authClient.createSession(
        options: RetryInterceptor.repeatable(),
      );
      return Ok(response.toDomain());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<SessionUser, AppFailure>> fetchMe() async {
    try {
      final response = await _meClient.getMe();
      return Ok(response.toDomain());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<SessionUser, AppFailure>> acceptLegal({
    required String termsVersion,
    required String privacyVersion,
  }) async {
    try {
      final response = await _meClient.acceptLegal(
        body: LegalAcceptanceRequest(
          termsVersion: termsVersion,
          privacyVersion: privacyVersion,
          ageConfirmed: LegalAcceptanceRequestAgeConfirmed.true2,
        ),
      );
      return Ok(response.toDomain());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<SessionUser, AppFailure>> updateProfile(
    ProfileDraft draft,
  ) async {
    try {
      final response = await _meClient.updateMe(
        body: _FullProfileUpdate(
          name: draft.name,
          gender: draft.gender.toApi(),
          avatar: draft.avatarColor.toApi(),
          upiId: draft.upiId,
        ),
      );
      return Ok(response.toDomain());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<({String terms, String privacy}), AppFailure>>
  fetchLegalVersions() async {
    try {
      final response = await _legalClient.getCurrentLegal();
      return Ok((
        terms: response.termsVersion,
        privacy: response.privacyVersion,
      ));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }
}

/// Sends `upiId` also when it is `null`: that removes it, while a missing key
/// means "keep it", and the generated request leaves null fields out.
class _FullProfileUpdate extends UpdateMeRequest {
  const new({super.name, super.gender, super.avatar, super.upiId});

  @override
  Map<String, Object?> toJson() => {...super.toJson(), 'upiId': upiId};
}
