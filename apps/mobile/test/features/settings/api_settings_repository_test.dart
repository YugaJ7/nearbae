import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/settings/data/api_settings_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart';

class _MockMeClient extends Mock implements MeClient;

const _notifications = NotificationSettings(
  nearbyOrders: false,
  requests: true,
  orderUpdates: false,
  orderRuns: true,
  messages: true,
);

const _currentSettings = UserSettings(
  notifications: _notifications,
  womenOnlyRadar: false,
  verifiedOnly: true,
  theme: ThemePreference.dark,
);

Me _buildMe() => const Me(
  id: ObjectId('507f1f77bcf86cd799439011'),
  email: 'a@b.edu',
  emailDomain: 'b.edu',
  avatar: Avatar(type: AvatarType.initial, value: 'blue'),
  stats: UserStats(
    ratingUp: 0,
    ratingDown: 0,
    ordersPooled: 0,
    feesSavedInr: Inr(0),
  ),
  settings: _currentSettings,
  status: UserStatus.active,
  verified: true,
);

DioException _apiError(int statusCode, String code) => DioException(
  requestOptions: RequestOptions(path: '/v1/me/settings'),
  type: DioExceptionType.badResponse,
  response: Response<Object?>(
    requestOptions: RequestOptions(path: '/v1/me/settings'),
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
  requestOptions: RequestOptions(path: '/v1/me/settings'),
  type: DioExceptionType.connectionError,
);

void main() {
  late _MockMeClient meClient;
  late ApiSettingsRepository repository;

  setUpAll(() {
    registerFallbackValue(_currentSettings);
  });

  setUp(() {
    meClient = _MockMeClient();
    repository = ApiSettingsRepository(meClient);
  });

  group('setWomenOnlyRadar', () {
    test('preserves other settings and returns updated value', () async {
      UserSettings? sent;
      when(() => meClient.getMe()).thenAnswer((_) async => _buildMe());
      when(() => meClient.replaceSettings(body: any(named: 'body')))
          .thenAnswer((invocation) async {
            sent = invocation.namedArguments[#body] as UserSettings;
            return sent!;
          });

      final result = await repository.setWomenOnlyRadar(true);

      expect(result, const Ok<bool, AppFailure>(true));
      expect(sent?.womenOnlyRadar, isTrue);
      expect(sent?.verifiedOnly, isTrue);
      expect(sent?.theme, ThemePreference.dark);
      expect(sent?.notifications, _notifications);
    });

    test('preserves ApiFailure WOMEN_ONLY_NOT_ALLOWED', () async {
      when(() => meClient.getMe()).thenAnswer((_) async => _buildMe());
      when(() => meClient.replaceSettings(body: any(named: 'body')))
          .thenThrow(_apiError(403, 'WOMEN_ONLY_NOT_ALLOWED'));

      final result = await repository.setWomenOnlyRadar(true);
      expect(
        result,
        const Err<bool, AppFailure>(
          ApiFailure(statusCode: 403, code: 'WOMEN_ONLY_NOT_ALLOWED'),
        ),
      );
    });

    test('maps NetworkFailure from getMe', () async {
      when(() => meClient.getMe()).thenThrow(_networkError());

      final result = await repository.setWomenOnlyRadar(false);
      expect(result, const Err<bool, AppFailure>(NetworkFailure()));
    });

    test('maps NetworkFailure from replaceSettings', () async {
      when(() => meClient.getMe()).thenAnswer((_) async => _buildMe());
      when(() => meClient.replaceSettings(body: any(named: 'body')))
          .thenThrow(_networkError());

      final result = await repository.setWomenOnlyRadar(false);
      expect(result, const Err<bool, AppFailure>(NetworkFailure()));
    });
  });
}
