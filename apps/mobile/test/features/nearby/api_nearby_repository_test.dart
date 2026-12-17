import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/nearby/data/api_nearby_repository.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockNearbyClient extends Mock implements api.NearbyClient;

final _createdAt = DateTime.utc(2026, 12, 14, 10);
final _expiresAt = DateTime.utc(2026, 12, 14, 10, 30);

api.Intent _myApiIntent() => api.Intent(
  id: const api.ObjectId('507f1f77bcf86cd799439001'),
  groupId: null,
  platform: api.Platform.blinkit,
  cartValueInr: 120,
  freeDeliveryGapInr: 79,
  radiusM: api.RadiusM.field100,
  status: api.IntentStatus.active,
  renewCount: 0,
  expiresAt: _expiresAt,
  createdAt: _createdAt,
);

api.NearbyPerson _apiNearbyPerson({
  api.Platform platform = api.Platform.blinkit,
}) => api.NearbyPerson(
  kind: api.NearbyPersonKind.person,
  intentId: const api.ObjectId('507f1f77bcf86cd799439011'),
  user: const api.PublicUser(
    id: api.ObjectId('507f1f77bcf86cd799439099'),
    name: 'Aarav',
    avatar: api.Avatar(type: api.AvatarType.initial, value: 'blue'),
    ratingUp: 5,
    ratingDown: 0,
    verifiedCircleName: null,
  ),
  platform: platform,
  cartValueInr: 140,
  freeDeliveryGapInr: 59,
  closesMyGap: true,
  distanceM: 45,
  landmark: null,
  circleName: null,
  groupId: null,
  memberCount: null,
  memberFirstNames: const [],
  hasHost: false,
  postedAt: _createdAt,
  expiresAt: _expiresAt,
);

DioException _apiError(int statusCode, String code) => DioException(
  requestOptions: RequestOptions(path: '/v1/nearby'),
  type: DioExceptionType.badResponse,
  response: Response<Object?>(
    requestOptions: RequestOptions(path: '/v1/nearby'),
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
  requestOptions: RequestOptions(path: '/v1/nearby'),
  type: DioExceptionType.connectionError,
);

void main() {
  late _MockNearbyClient nearbyClient;
  late ApiNearbyRepository repository;

  const at = GeoPoint(lat: 28.6331, lng: 77.4466);

  setUp(() {
    nearbyClient = _MockNearbyClient();
    repository = ApiNearbyRepository.forTesting(nearbyClient);
  });

  group('list', () {
    test('returns mapped NearbyPerson list on success', () async {
      when(() => nearbyClient.listNearby()).thenAnswer(
        (_) async => api.NearbyResponse(
          myIntent: _myApiIntent(),
          items: [_apiNearbyPerson()],
          pendingOutgoing: 0,
        ),
      );

      final result = await repository.list(radiusM: 100, at: at);

      expect(result, isA<Ok<List<NearbyPerson>, AppFailure>>());
      final people = (result as Ok<List<NearbyPerson>, AppFailure>).value;
      expect(people, hasLength(1));
      expect(people.first.firstName, 'Aarav');
      expect(people.first.distanceM, 45);
      expect(people.first.platform, DeliveryPlatform.blinkit);
    });

    test('returns empty list when no one is nearby', () async {
      when(() => nearbyClient.listNearby()).thenAnswer(
        (_) async => api.NearbyResponse(
          myIntent: _myApiIntent(),
          items: const [],
          pendingOutgoing: 0,
        ),
      );

      final result = await repository.list(radiusM: 100, at: at);
      expect(result, isA<Ok<List<NearbyPerson>, AppFailure>>());
      expect((result as Ok<List<NearbyPerson>, AppFailure>).value, isEmpty);
    });

    test('maps 409 INTENT_REQUIRED to distinguishable ApiFailure', () async {
      when(() => nearbyClient.listNearby())
          .thenThrow(_apiError(409, 'INTENT_REQUIRED'));

      final result = await repository.list(radiusM: 100, at: at);
      expect(
        result,
        const Err<List<NearbyPerson>, AppFailure>(
          ApiFailure(statusCode: 409, code: 'INTENT_REQUIRED'),
        ),
      );
      final failure = (result as Err<List<NearbyPerson>, AppFailure>).error;
      expect(failure, isA<ApiFailure>());
      expect((failure as ApiFailure).code, 'INTENT_REQUIRED');
    });

    test('preserves 429 THROTTLED', () async {
      when(() => nearbyClient.listNearby())
          .thenThrow(_apiError(429, 'THROTTLED'));

      final result = await repository.list(radiusM: 100, at: at);
      expect(
        result,
        const Err<List<NearbyPerson>, AppFailure>(
          ApiFailure(statusCode: 429, code: 'THROTTLED'),
        ),
      );
    });

    test('maps network failure', () async {
      when(() => nearbyClient.listNearby()).thenThrow(_networkError());

      final result = await repository.list(radiusM: 100, at: at);
      expect(
        result,
        const Err<List<NearbyPerson>, AppFailure>(NetworkFailure()),
      );
    });

    test('maps UnknownFailure when server sends unknown platform', () async {
      when(() => nearbyClient.listNearby()).thenAnswer(
        (_) async => api.NearbyResponse(
          myIntent: _myApiIntent(),
          items: [
            _apiNearbyPerson(platform: const api.PlatformUnknown('future')),
          ],
          pendingOutgoing: 0,
        ),
      );

      final result = await repository.list(radiusM: 100, at: at);
      expect(result, isA<Err<List<NearbyPerson>, AppFailure>>());
      expect(
        (result as Err<List<NearbyPerson>, AppFailure>).error,
        isA<UnknownFailure>(),
      );
    });
  });
}
