import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/settings/data/api_settings_repository.dart';
import 'package:nearbae/features/settings/domain/account_settings.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockMeClient extends Mock implements api.MeClient;

class _MockMe extends Mock implements api.Me;

const _stored = api.UserSettings(
  notifications: api.NotificationSettings(
    nearbyOrders: true,
    requests: false,
    orderUpdates: true,
    orderRuns: false,
    messages: true,
  ),
  theme: api.ThemePreference.dark,
);

void main() {
  late _MockMeClient client;
  late ApiSettingsRepository repo;

  setUpAll(() => registerFallbackValue(_stored));

  setUp(() {
    client = _MockMeClient();
    repo = ApiSettingsRepository.forTesting(client);
  });

  test('load reads the settings of the signed-in user', () async {
    final me = _MockMe();
    when(() => me.settings).thenReturn(_stored);
    when(() => client.getMe()).thenAnswer((_) async => me);

    final result = await repo.load();

    expect(
      (result as Ok<AccountSettings, AppFailure>).value,
      const AccountSettings(
        nearbyOrders: true,
        requests: false,
        orderUpdates: true,
        messages: true,
        orderRuns: false,
        theme: 'dark',
      ),
    );
  });

  test(
    'save sends every setting, with order runs and theme unchanged',
    () async {
      when(() => client.replaceSettings(body: any(named: 'body'))).thenAnswer(
        (invocation) async =>
            invocation.namedArguments[#body] as api.UserSettings,
      );

      final result = await repo.save(
        const AccountSettings(
          nearbyOrders: false,
          requests: true,
          orderUpdates: true,
          messages: false,
          orderRuns: false,
          theme: 'dark',
        ),
      );

      expect(result, isA<Ok<AccountSettings, AppFailure>>());
      final body =
          verify(() => client.replaceSettings(body: captureAny(named: 'body')))
                  .captured
                  .single
              as api.UserSettings;
      expect(body.toJson(), {
        'notifications': {
          'nearby_orders': false,
          'requests': true,
          'order_updates': true,
          'order_runs': false,
          'messages': false,
        },
        'theme': 'dark',
      });
    },
  );

  test('maps a connection error to NetworkFailure', () async {
    when(() => client.getMe()).thenThrow(
      DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionError,
      ),
    );
    final result = await repo.load();
    expect(
      (result as Err<AccountSettings, AppFailure>).error,
      isA<NetworkFailure>(),
    );
  });
}
