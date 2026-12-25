import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/interceptors.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/session/data/api_session_repository.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart';

class _MockAuthClient extends Mock implements AuthClient;

class _MockMeClient extends Mock implements MeClient;

class _MockLegalClient extends Mock implements LegalClient;

Me _buildMe({
  String? name = 'Asha',
  Gender? gender = Gender.female,
  Avatar avatar = const Avatar(type: AvatarType.initial, value: 'blue'),
  String? upiId = 'asha@upi',
}) => Me(
  id: const ObjectId('507f1f77bcf86cd799439011'),
  email: 'a@b.edu',
  emailDomain: 'b.edu',
  name: name,
  gender: gender,
  avatar: avatar,
  upiId: upiId,
  stats: const UserStats(
    ratingUp: 1,
    ratingDown: 0,
    ordersPooled: 1,
    feesSavedInr: Inr(50),
  ),
  settings: const UserSettings(
    notifications: NotificationSettings(
      nearbyOrders: true,
      requests: true,
      orderUpdates: true,
      orderRuns: true,
      messages: true,
    ),
    theme: ThemePreference.system,
  ),
  status: UserStatus.active,
  verified: true,
);

DioException _apiError(int statusCode, String code) => DioException(
  requestOptions: RequestOptions(path: '/v1/test'),
  type: DioExceptionType.badResponse,
  response: Response<Object?>(
    requestOptions: RequestOptions(path: '/v1/test'),
    statusCode: statusCode,
    data: <String, Object?>{
      'error': <String, Object?>{
        'code': code,
        'message': 'server message',
        'details': const <String, Object?>{},
      },
    },
  ),
);

DioException _networkError() => DioException(
  requestOptions: RequestOptions(path: '/v1/test'),
  type: DioExceptionType.connectionError,
);

void main() {
  late _MockAuthClient authClient;
  late _MockMeClient meClient;
  late _MockLegalClient legalClient;
  late ApiSessionRepository repository;

  setUpAll(() {
    registerFallbackValue(
      const LegalAcceptanceRequest(
        termsVersion: 'v1',
        privacyVersion: 'v1',
        ageConfirmed: LegalAcceptanceRequestAgeConfirmed.true2,
      ),
    );
    registerFallbackValue(const UpdateMeRequest());
  });

  setUp(() {
    authClient = _MockAuthClient();
    meClient = _MockMeClient();
    legalClient = _MockLegalClient();
    repository = ApiSessionRepository(authClient, meClient, legalClient);
  });

  group('startSession', () {
    test('marks the call as repeatable so a cold start is retried', () async {
      when(() => authClient.createSession(options: any(named: 'options')))
          .thenThrow(_networkError());

      await repository.startSession();

      final options =
          verify(
                () => authClient.createSession(
                  options: captureAny(named: 'options'),
                ),
              ).captured.single
              as Options?;
      expect(options?.extra, RetryInterceptor.repeatable().extra);
    });

    test('returns Ok(SessionStart) on success', () async {
      final response = SessionResponse(
        user: _buildMe(),
        needsOnboarding: const OnboardingFlags(
          legal: false,
          profile: true,
          circle: true,
        ),
        isNewUser: true,
      );
      when(() => authClient.createSession(options: any(named: 'options')))
          .thenAnswer((_) async => response);

      final result = await repository.startSession();

      expect(result, isA<Ok<SessionStart, AppFailure>>());
      final start = (result as Ok<SessionStart, AppFailure>).value;
      expect(start.isNewUser, isTrue);
      expect(
        start.onboarding,
        const OnboardingStatus(
          needsLegal: false,
          needsProfile: true,
          needsCircle: true,
        ),
      );
      expect(start.user.id, '507f1f77bcf86cd799439011');
    });

    test('returns Err(ApiFailure) on 4xx response', () async {
      when(() => authClient.createSession(options: any(named: 'options')))
          .thenThrow(_apiError(401, 'UNAUTHENTICATED'));

      final result = await repository.startSession();

      expect(
        result,
        const Err<SessionStart, AppFailure>(
          ApiFailure(statusCode: 401, code: 'UNAUTHENTICATED'),
        ),
      );
    });

    test('returns Err(NetworkFailure) on connection error', () async {
      when(() => authClient.createSession(options: any(named: 'options')))
          .thenThrow(_networkError());

      final result = await repository.startSession();

      expect(result, const Err<SessionStart, AppFailure>(NetworkFailure()));
    });
  });

  group('fetchMe', () {
    test('returns Ok(SessionUser) on success', () async {
      when(() => meClient.getMe()).thenAnswer((_) async => _buildMe());

      final result = await repository.fetchMe();

      expect(result, isA<Ok<SessionUser, AppFailure>>());
      expect((result as Ok<SessionUser, AppFailure>).value.displayName, 'Asha');
    });

    test('returns Err(ApiFailure) on 4xx response', () async {
      when(() => meClient.getMe()).thenThrow(_apiError(404, 'NOT_FOUND'));

      final result = await repository.fetchMe();

      expect(
        result,
        const Err<SessionUser, AppFailure>(
          ApiFailure(statusCode: 404, code: 'NOT_FOUND'),
        ),
      );
    });

    test('returns Err(NetworkFailure) on connection error', () async {
      when(() => meClient.getMe()).thenThrow(_networkError());

      final result = await repository.fetchMe();

      expect(result, const Err<SessionUser, AppFailure>(NetworkFailure()));
    });
  });

  group('acceptLegal', () {
    test('sends ageConfirmed true and returns Ok(SessionUser)', () async {
      when(() => meClient.acceptLegal(body: any(named: 'body')))
          .thenAnswer((_) async => _buildMe());

      final result = await repository.acceptLegal(
        termsVersion: '2026-01-01',
        privacyVersion: '2026-01-02',
      );

      expect(result, isA<Ok<SessionUser, AppFailure>>());
      final captured =
          verify(() => meClient.acceptLegal(body: captureAny(named: 'body')))
                  .captured
                  .single
              as LegalAcceptanceRequest;
      expect(captured.termsVersion, '2026-01-01');
      expect(captured.privacyVersion, '2026-01-02');
      expect(captured.ageConfirmed, LegalAcceptanceRequestAgeConfirmed.true2);
    });

    test('returns Err(ApiFailure) on 409 outdated version', () async {
      when(() => meClient.acceptLegal(body: any(named: 'body')))
          .thenThrow(_apiError(409, 'LEGAL_VERSION_OUTDATED'));

      final result = await repository.acceptLegal(
        termsVersion: 'old',
        privacyVersion: 'old',
      );

      expect(
        result,
        const Err<SessionUser, AppFailure>(
          ApiFailure(statusCode: 409, code: 'LEGAL_VERSION_OUTDATED'),
        ),
      );
    });

    test('returns Err(NetworkFailure) on connection error', () async {
      when(() => meClient.acceptLegal(body: any(named: 'body')))
          .thenThrow(_networkError());

      final result = await repository.acceptLegal(
        termsVersion: 'v1',
        privacyVersion: 'v1',
      );

      expect(result, const Err<SessionUser, AppFailure>(NetworkFailure()));
    });
  });

  group('updateProfile', () {
    const draft = ProfileDraft(
      name: 'Riya',
      gender: ProfileGender.preferNot,
      avatarColor: AvatarColorId.coral,
      upiId: 'riya@upi',
    );

    test('sends mapped UpdateMeRequest and returns Ok(SessionUser)', () async {
      when(() => meClient.updateMe(body: any(named: 'body'))).thenAnswer(
        (_) async => _buildMe(
          name: 'Riya',
          gender: Gender.preferNot,
          avatar: const Avatar(type: AvatarType.initial, value: 'coral'),
          upiId: 'riya@upi',
        ),
      );

      final result = await repository.updateProfile(draft);

      expect(result, isA<Ok<SessionUser, AppFailure>>());
      final captured =
          verify(() => meClient.updateMe(body: captureAny(named: 'body')))
                  .captured
                  .single
              as UpdateMeRequest;
      expect(captured.name, 'Riya');
      expect(captured.gender, Gender.preferNot);
      expect(
        captured.avatar,
        const Avatar(type: AvatarType.initial, value: 'coral'),
      );
      expect(captured.upiId, 'riya@upi');
    });

    test('sends an explicit null to remove the UPI ID', () async {
      when(() => meClient.updateMe(body: any(named: 'body')))
          .thenAnswer((_) async => _buildMe());

      await repository.updateProfile(
        const ProfileDraft(
          name: 'Riya',
          gender: ProfileGender.preferNot,
          avatarColor: AvatarColorId.coral,
        ),
      );

      final sent =
          verify(() => meClient.updateMe(body: captureAny(named: 'body')))
                  .captured
                  .single
              as UpdateMeRequest;
      final json = sent.toJson();
      expect(json, containsPair('upiId', null));
      expect(json['name'], 'Riya');
    });

    test('returns Err(ApiFailure) on 403 response', () async {
      when(() => meClient.updateMe(body: any(named: 'body')))
          .thenThrow(_apiError(403, 'LEGAL_ACCEPTANCE_REQUIRED'));

      final result = await repository.updateProfile(draft);

      expect(
        result,
        const Err<SessionUser, AppFailure>(
          ApiFailure(statusCode: 403, code: 'LEGAL_ACCEPTANCE_REQUIRED'),
        ),
      );
    });

    test('returns Err(NetworkFailure) on connection error', () async {
      when(() => meClient.updateMe(body: any(named: 'body')))
          .thenThrow(_networkError());

      final result = await repository.updateProfile(draft);

      expect(result, const Err<SessionUser, AppFailure>(NetworkFailure()));
    });
  });

  group('fetchLegalVersions', () {
    test('returns Ok with mapped terms and privacy versions', () async {
      when(() => legalClient.getCurrentLegal()).thenAnswer(
        (_) async => const LegalCurrent(
          termsVersion: '2026-01-01',
          privacyVersion: '2026-02-01',
          termsUrl: 'https://nearbae.in/terms',
          privacyUrl: 'https://nearbae.in/privacy',
          deleteAccountUrl: 'https://nearbae.in/delete',
        ),
      );

      final result = await repository.fetchLegalVersions();

      expect(
        result,
        const Ok<({String terms, String privacy}), AppFailure>((
          terms: '2026-01-01',
          privacy: '2026-02-01',
        )),
      );
    });

    test('returns Err(ApiFailure) on bad response', () async {
      when(() => legalClient.getCurrentLegal())
          .thenThrow(_apiError(503, 'SERVICE_UNAVAILABLE'));

      final result = await repository.fetchLegalVersions();

      expect(
        result,
        const Err<({String terms, String privacy}), AppFailure>(
          ApiFailure(statusCode: 503, code: 'SERVICE_UNAVAILABLE'),
        ),
      );
    });

    test('returns Err(NetworkFailure) on connection error', () async {
      when(() => legalClient.getCurrentLegal()).thenThrow(_networkError());

      final result = await repository.fetchLegalVersions();

      expect(
        result,
        const Err<({String terms, String privacy}), AppFailure>(
          NetworkFailure(),
        ),
      );
    });
  });
}
