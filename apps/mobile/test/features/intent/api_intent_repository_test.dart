import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/intent/data/api_intent_repository.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockIntentsClient extends Mock implements api.IntentsClient;

const _intentId = '507f1f77bcf86cd799439011';
final _createdAt = DateTime.utc(2026, 12, 14, 10);
final _expiresAt = DateTime.utc(2026, 12, 14, 10, 30);

api.Intent _apiIntent({
  api.RadiusM radiusM = api.RadiusM.field50,
  int renewCount = 0,
}) => api.Intent(
  id: const api.ObjectId(_intentId),
  mode: api.IntentMode.needItem,
  platform: api.Platform.blinkit,
  itemName: 'Amul milk 500 ml',
  amountInr: const api.Inr(34),
  radiusM: radiusM,
  status: api.IntentStatus.active,
  renewCount: renewCount,
  expiresAt: _expiresAt,
  createdAt: _createdAt,
);

const _draft = IntentDraft(
  mode: IntentMode.needItem,
  platform: DeliveryPlatform.blinkit,
  itemName: 'Amul milk 500 ml',
  amountInr: 34,
  radiusM: RadiusM.m50,
  location: GeoPoint(lat: 28.633149, lng: 77.446561),
  landmark: 'Block C lobby',
);

DioException _apiError(int statusCode, String code) => DioException(
  requestOptions: RequestOptions(path: '/v1/intents'),
  type: DioExceptionType.badResponse,
  response: Response<Object?>(
    requestOptions: RequestOptions(path: '/v1/intents'),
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
  requestOptions: RequestOptions(path: '/v1/intents'),
  type: DioExceptionType.connectionError,
);

void main() {
  late _MockIntentsClient intentsClient;
  late ApiIntentRepository repository;

  setUpAll(() {
    registerFallbackValue(
      const api.IntentCreateRequest(
        mode: api.IntentMode.needItem,
        platform: api.Platform.blinkit,
        itemName: 'fallback',
        amountInr: 10,
        radiusM: api.RadiusM.field50,
        location: api.GeoPointInput(lat: 28.6, lng: 77.4),
      ),
    );
    registerFallbackValue(const api.IntentUpdateRequest());
    registerFallbackValue(const api.ObjectId(_intentId));
  });

  setUp(() {
    intentsClient = _MockIntentsClient();
    repository = ApiIntentRepository.forTesting(intentsClient);
  });

  group('create', () {
    test('returns mapped LiveIntent and rounds coordinates', () async {
      api.IntentCreateRequest? captured;
      when(
        () => intentsClient.createIntent(body: any(named: 'body')),
      ).thenAnswer((invocation) async {
        captured = invocation.namedArguments[#body] as api.IntentCreateRequest;
        return _apiIntent();
      });

      final result = await repository.create(_draft);

      expect(captured?.location.lat, 28.6331);
      expect(captured?.location.lng, 77.4466);
      expect(result, isA<Ok<LiveIntent, AppFailure>>());
      final intent = (result as Ok<LiveIntent, AppFailure>).value;
      expect(intent.id, _intentId);
      expect(intent.platform, DeliveryPlatform.blinkit);
      expect(intent.radiusM, RadiusM.m50);
    });

    test('preserves 409 INTENT_ALREADY_ACTIVE', () async {
      when(() => intentsClient.createIntent(body: any(named: 'body')))
          .thenThrow(_apiError(409, 'INTENT_ALREADY_ACTIVE'));

      final result = await repository.create(_draft);
      expect(
        result,
        const Err<LiveIntent, AppFailure>(
          ApiFailure(statusCode: 409, code: 'INTENT_ALREADY_ACTIVE'),
        ),
      );
    });

    test('preserves 400 VALIDATION_FAILED', () async {
      when(() => intentsClient.createIntent(body: any(named: 'body')))
          .thenThrow(_apiError(400, 'VALIDATION_FAILED'));

      final result = await repository.create(_draft);
      expect(
        result,
        const Err<LiveIntent, AppFailure>(
          ApiFailure(statusCode: 400, code: 'VALIDATION_FAILED'),
        ),
      );
    });

    test('maps network failure', () async {
      when(() => intentsClient.createIntent(body: any(named: 'body')))
          .thenThrow(_networkError());

      final result = await repository.create(_draft);
      expect(result, const Err<LiveIntent, AppFailure>(NetworkFailure()));
    });
  });

  group('current', () {
    test('returns mapped LiveIntent on 200', () async {
      when(() => intentsClient.getMyIntent())
          .thenAnswer((_) async => _apiIntent());

      final result = await repository.current();
      expect(result, isA<Ok<LiveIntent?, AppFailure>>());
      expect((result as Ok<LiveIntent?, AppFailure>).value?.id, _intentId);
    });

    test('returns Ok(null) on 204', () async {
      when(() => intentsClient.getMyIntent()).thenAnswer((_) async => null);

      final result = await repository.current();
      expect(result, const Ok<LiveIntent?, AppFailure>(null));
    });

    test('maps ApiFailure', () async {
      when(() => intentsClient.getMyIntent())
          .thenThrow(_apiError(401, 'UNAUTHENTICATED'));

      final result = await repository.current();
      expect(
        result,
        const Err<LiveIntent?, AppFailure>(
          ApiFailure(statusCode: 401, code: 'UNAUTHENTICATED'),
        ),
      );
    });

    test('maps UnknownFailure when server sends unknown enum', () async {
      when(() => intentsClient.getMyIntent()).thenAnswer(
        (_) async => api.Intent(
          id: const api.ObjectId(_intentId),
          mode: api.IntentMode.needItem,
          platform: const api.PlatformUnknown('future_app'),
          itemName: 'Milk',
          amountInr: const api.Inr(30),
          radiusM: api.RadiusM.field50,
          status: api.IntentStatus.active,
          renewCount: 0,
          expiresAt: _expiresAt,
          createdAt: _createdAt,
        ),
      );

      final result = await repository.current();
      expect(result, isA<Err<LiveIntent?, AppFailure>>());
      expect(
        (result as Err<LiveIntent?, AppFailure>).error,
        isA<UnknownFailure>(),
      );
    });
  });

  group('update', () {
    test('omits location by default', () async {
      api.IntentUpdateRequest? captured;
      when(
        () => intentsClient.updateIntent(
          intentId: const api.ObjectId(_intentId),
          body: any(named: 'body'),
        ),
      ).thenAnswer((invocation) async {
        captured = invocation.namedArguments[#body] as api.IntentUpdateRequest;
        return _apiIntent(radiusM: api.RadiusM.field100);
      });

      final result = await repository.update(_intentId, _draft);
      expect(captured?.location, isNull);
      expect(result, isA<Ok<LiveIntent, AppFailure>>());
      expect(
        (result as Ok<LiveIntent, AppFailure>).value.radiusM,
        RadiusM.m100,
      );
    });

    test('includes rounded coordinates when moveLocation is true', () async {
      api.IntentUpdateRequest? captured;
      when(
        () => intentsClient.updateIntent(
          intentId: const api.ObjectId(_intentId),
          body: any(named: 'body'),
        ),
      ).thenAnswer((invocation) async {
        captured = invocation.namedArguments[#body] as api.IntentUpdateRequest;
        return _apiIntent(radiusM: api.RadiusM.field100);
      });

      final result = await repository.update(
        _intentId,
        _draft,
        moveLocation: true,
      );
      expect(captured?.location?.lat, 28.6331);
      expect(captured?.location?.lng, 77.4466);
      expect(result, isA<Ok<LiveIntent, AppFailure>>());
    });

    test('preserves 409 INTENT_NOT_ACTIVE', () async {
      when(
        () => intentsClient.updateIntent(
          intentId: any(named: 'intentId'),
          body: any(named: 'body'),
        ),
      ).thenThrow(_apiError(409, 'INTENT_NOT_ACTIVE'));

      final result = await repository.update(_intentId, _draft);
      expect(
        result,
        const Err<LiveIntent, AppFailure>(
          ApiFailure(statusCode: 409, code: 'INTENT_NOT_ACTIVE'),
        ),
      );
    });
  });

  group('setRadius', () {
    test('sends only radiusM and never sends location', () async {
      api.IntentUpdateRequest? captured;
      when(
        () => intentsClient.updateIntent(
          intentId: const api.ObjectId(_intentId),
          body: any(named: 'body'),
        ),
      ).thenAnswer((invocation) async {
        captured = invocation.namedArguments[#body] as api.IntentUpdateRequest;
        return _apiIntent(radiusM: api.RadiusM.field200);
      });

      final result = await repository.setRadius(_intentId, RadiusM.m200);
      expect(captured?.radiusM, api.RadiusM.field200);
      expect(captured?.location, isNull);
      expect(captured?.platform, isNull);
      expect(captured?.itemName, isNull);
      expect(captured?.amountInr, isNull);
      expect(result, isA<Ok<LiveIntent, AppFailure>>());
      expect(
        (result as Ok<LiveIntent, AppFailure>).value.radiusM,
        RadiusM.m200,
      );
    });

    test('maps network failure', () async {
      when(
        () => intentsClient.updateIntent(
          intentId: any(named: 'intentId'),
          body: any(named: 'body'),
        ),
      ).thenThrow(_networkError());

      final result = await repository.setRadius(_intentId, RadiusM.m100);
      expect(result, const Err<LiveIntent, AppFailure>(NetworkFailure()));
    });
  });

  group('stop', () {
    test('returns Ok(null) on success', () async {
      when(
        () => intentsClient.stopIntent(intentId: const api.ObjectId(_intentId)),
      ).thenAnswer((_) async {});

      final result = await repository.stop(_intentId);
      expect(result, const Ok<void, AppFailure>(null));
    });

    test('maps network failure', () async {
      when(() => intentsClient.stopIntent(intentId: any(named: 'intentId')))
          .thenThrow(_networkError());

      final result = await repository.stop(_intentId);
      expect(result, const Err<void, AppFailure>(NetworkFailure()));
    });
  });

  group('renew', () {
    test('returns renewed LiveIntent on success', () async {
      when(
        () =>
            intentsClient.renewIntent(intentId: const api.ObjectId(_intentId)),
      ).thenAnswer((_) async => _apiIntent(renewCount: 1));

      final result = await repository.renew(_intentId);
      expect(result, isA<Ok<LiveIntent, AppFailure>>());
      expect((result as Ok<LiveIntent, AppFailure>).value.renewCount, 1);
    });

    test('preserves 409 INTENT_NOT_ACTIVE', () async {
      when(() => intentsClient.renewIntent(intentId: any(named: 'intentId')))
          .thenThrow(_apiError(409, 'INTENT_NOT_ACTIVE'));

      final result = await repository.renew(_intentId);
      expect(
        result,
        const Err<LiveIntent, AppFailure>(
          ApiFailure(statusCode: 409, code: 'INTENT_NOT_ACTIVE'),
        ),
      );
    });
  });
}
