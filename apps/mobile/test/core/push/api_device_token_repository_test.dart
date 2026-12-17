import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/config/app_info.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/push/api_device_token_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart';

class _MockMeClient extends Mock implements MeClient;

void main() {
  late _MockMeClient meClient;
  late ApiDeviceTokenRepository repository;

  setUpAll(() {
    registerFallbackValue(
      const DeviceRegistration(
        token: 'tok',
        platform: DevicePlatform.android,
        appVersion: '0.0.1',
      ),
    );
    registerFallbackValue(const DeviceUnregistration(token: 'tok'));
  });

  setUp(() {
    meClient = _MockMeClient();
    repository = ApiDeviceTokenRepository(
      meClient,
      const AppInfo(version: '1.2.3'),
    );
  });

  test('registerDevice sends token, platform, and appVersion', () async {
    when(() => meClient.registerDevice(body: any(named: 'body')))
        .thenAnswer((_) async {});

    final result = await repository.registerDevice(
      token: 'fcm-tok',
      platform: DevicePlatform.android,
    );

    expect(result, isA<Ok<void, AppFailure>>());
    final captured =
        verify(() => meClient.registerDevice(body: captureAny(named: 'body')))
                .captured
                .single
            as DeviceRegistration;
    expect(captured.token, 'fcm-tok');
    expect(captured.platform, DevicePlatform.android);
    expect(captured.appVersion, '1.2.3');
  });

  test('registerDevice maps DioException to Err', () async {
    when(() => meClient.registerDevice(body: any(named: 'body'))).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/v1/me/devices'),
        type: DioExceptionType.connectionError,
      ),
    );

    final result = await repository.registerDevice(
      token: 'fcm-tok',
      platform: DevicePlatform.android,
    );

    expect(result, isA<Err<void, AppFailure>>());
  });

  test('unregisterDevice sends token and returns Ok', () async {
    when(() => meClient.unregisterDevice(body: any(named: 'body')))
        .thenAnswer((_) async {});

    final result = await repository.unregisterDevice(token: 'fcm-tok');

    expect(result, isA<Ok<void, AppFailure>>());
    final captured =
        verify(() => meClient.unregisterDevice(body: captureAny(named: 'body')))
                .captured
                .single
            as DeviceUnregistration;
    expect(captured.token, 'fcm-tok');
  });

  test('unregisterDevice maps DioException to Err', () async {
    when(() => meClient.unregisterDevice(body: any(named: 'body'))).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/v1/me/devices'),
        type: DioExceptionType.connectionError,
      ),
    );

    final result = await repository.unregisterDevice(token: 'fcm-tok');

    expect(result, isA<Err<void, AppFailure>>());
  });
}
