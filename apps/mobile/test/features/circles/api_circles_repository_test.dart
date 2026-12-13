import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/data/api_circles_repository.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockCirclesClient extends Mock implements api.CirclesClient;

const _circleId = '507f1f77bcf86cd799439011';

api.Circle _apiCircle({bool isMember = false}) => api.Circle(
  id: const api.ObjectId(_circleId),
  name: 'Kaveri Hostel',
  type: api.CircleType.hostel,
  city: 'Delhi',
  womenOnly: false,
  memberCount: 12,
  isMember: isMember,
);

api.CircleDetail _apiCircleDetail({
  api.MembershipRole role = api.MembershipRole.member,
  api.VerifiedBy verifiedBy = api.VerifiedBy.code,
  api.InviteCodeValue? inviteCode,
}) => api.CircleDetail(
  id: const api.ObjectId(_circleId),
  name: 'Kaveri Hostel',
  type: api.CircleType.hostel,
  city: 'Delhi',
  womenOnly: false,
  memberCount: 12,
  isMember: true,
  myRole: role,
  verifiedBy: verifiedBy,
  inviteCode: inviteCode,
);

DioException _apiError(int statusCode, String code) => DioException(
  requestOptions: RequestOptions(path: '/v1/circles'),
  type: DioExceptionType.badResponse,
  response: Response<Object?>(
    requestOptions: RequestOptions(path: '/v1/circles'),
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
  requestOptions: RequestOptions(path: '/v1/circles'),
  type: DioExceptionType.connectionError,
);

void main() {
  late _MockCirclesClient circlesClient;
  late ApiCirclesRepository repository;

  setUpAll(() {
    registerFallbackValue(
      const api.CircleCreateRequest(
        name: 'fallback',
        type: api.CircleType.hostel,
        city: 'Delhi',
        location: api.GeoPointInput(lat: 28.6, lng: 77.4),
        womenOnly: false,
      ),
    );
    registerFallbackValue(const api.InviteCodeValue('ABCD2345'));
    registerFallbackValue(const api.ObjectId(_circleId));
    registerFallbackValue(
      const api.JoinCircleRequest(code: api.InviteCodeValue('ABCD2345')),
    );
  });

  setUp(() {
    circlesClient = _MockCirclesClient();
    repository = ApiCirclesRepository.forTesting(circlesClient);
  });

  group('search', () {
    test('returns mapped circles and rounds near to 4 dp', () async {
      when(
        () => circlesClient.searchCircles(
          query2: 'kaveri',
          near: '28.6331,77.4466',
        ),
      ).thenAnswer(
        (_) async => api.SearchCirclesResponse200(items: [_apiCircle()]),
      );

      final result = await repository.search(
        query: 'kaveri',
        near: const GeoPoint(lat: 28.633149, lng: 77.446561),
      );

      expect(result, isA<Ok<List<Circle>, AppFailure>>());
      final list = (result as Ok<List<Circle>, AppFailure>).value;
      expect(list, hasLength(1));
      expect(list.first.name, 'Kaveri Hostel');
    });

    test('passes null near when omitted', () async {
      when(
        () => circlesClient.searchCircles(query2: 'oak'),
      ).thenAnswer((_) async => const api.SearchCirclesResponse200(items: []));

      final result = await repository.search(query: 'oak');
      expect(result, isA<Ok<List<Circle>, AppFailure>>());
      verify(() => circlesClient.searchCircles(query2: 'oak')).called(1);
    });

    test('maps network failure', () async {
      when(
        () => circlesClient.searchCircles(
          query2: any(named: 'query2'),
          near: any(named: 'near'),
        ),
      ).thenThrow(_networkError());

      final result = await repository.search(query: 'x');
      expect(result, const Err<List<Circle>, AppFailure>(NetworkFailure()));
    });
  });

  group('mine', () {
    test('returns mapped MyCircle list', () async {
      when(() => circlesClient.listMyCircles()).thenAnswer(
        (_) async => api.ListMyCirclesResponse200(items: [_apiCircleDetail()]),
      );

      final result = await repository.mine();
      expect(result, isA<Ok<List<MyCircle>, AppFailure>>());
      expect((result as Ok<List<MyCircle>, AppFailure>).value, hasLength(1));
    });

    test('maps ApiFailure', () async {
      when(() => circlesClient.listMyCircles())
          .thenThrow(_apiError(401, 'UNAUTHENTICATED'));

      final result = await repository.mine();
      expect(
        result,
        const Err<List<MyCircle>, AppFailure>(
          ApiFailure(statusCode: 401, code: 'UNAUTHENTICATED'),
        ),
      );
    });
  });

  group('create', () {
    test('creates circle with rounded coordinates', () async {
      api.CircleCreateRequest? captured;
      when(
        () => circlesClient.createCircle(body: any(named: 'body')),
      ).thenAnswer((invocation) async {
        captured = invocation.namedArguments[#body] as api.CircleCreateRequest;
        return _apiCircleDetail(
          role: api.MembershipRole.admin,
          verifiedBy: api.VerifiedBy.admin,
          inviteCode: const api.InviteCodeValue('NEWC2345'),
        );
      });

      final result = await repository.create(
        const NewCircle(
          name: 'Kaveri Hostel',
          type: CircleType.hostel,
          city: 'Delhi',
          womenOnly: false,
          point: GeoPoint(lat: 28.633149, lng: 77.446561),
        ),
      );

      expect(captured?.location.lat, 28.6331);
      expect(captured?.location.lng, 77.4466);
      expect(result, isA<Ok<MyCircle, AppFailure>>());
      final created = (result as Ok<MyCircle, AppFailure>).value;
      expect(created.role, CircleRole.admin);
      expect(created.inviteCode, 'NEWC2345');
    });

    test('preserves THROTTLED ApiFailure', () async {
      when(() => circlesClient.createCircle(body: any(named: 'body')))
          .thenThrow(_apiError(429, 'THROTTLED'));

      final result = await repository.create(
        const NewCircle(
          name: 'X',
          type: CircleType.flat,
          city: 'Delhi',
          womenOnly: false,
          point: GeoPoint(lat: 28.6, lng: 77.4),
        ),
      );
      expect(
        result,
        const Err<MyCircle, AppFailure>(
          ApiFailure(statusCode: 429, code: 'THROTTLED'),
        ),
      );
    });
  });

  group('preview', () {
    test('returns mapped Circle on success', () async {
      when(
        () => circlesClient.previewInvite(
          code: const api.InviteCodeValue('ABCD2345'),
        ),
      ).thenAnswer((_) async => _apiCircle());

      final result = await repository.preview('ABCD2345');
      expect(result, isA<Ok<Circle, AppFailure>>());
    });

    test('preserves INVITE_ATTEMPTS_LOCKED', () async {
      when(() => circlesClient.previewInvite(code: any(named: 'code')))
          .thenThrow(_apiError(429, 'INVITE_ATTEMPTS_LOCKED'));

      final result = await repository.preview('BADCODE1');
      expect(
        result,
        const Err<Circle, AppFailure>(
          ApiFailure(statusCode: 429, code: 'INVITE_ATTEMPTS_LOCKED'),
        ),
      );
    });
  });

  group('join', () {
    test('returns MyCircle on success', () async {
      when(
        () => circlesClient.joinCircle(
          circleId: const api.ObjectId(_circleId),
          body: const api.JoinCircleRequest(
            code: api.InviteCodeValue('ABCD2345'),
          ),
        ),
      ).thenAnswer((_) async => _apiCircleDetail());

      final result = await repository.join(_circleId, 'ABCD2345');
      expect(result, isA<Ok<MyCircle, AppFailure>>());
    });

    test('maps network failure', () async {
      when(
        () => circlesClient.joinCircle(
          circleId: any(named: 'circleId'),
          body: any(named: 'body'),
        ),
      ).thenThrow(_networkError());

      final result = await repository.join(_circleId, 'ABCD2345');
      expect(result, const Err<MyCircle, AppFailure>(NetworkFailure()));
    });
  });

  group('joinByEmail', () {
    test('returns joined circles', () async {
      when(() => circlesClient.joinCirclesByEmail()).thenAnswer(
        (_) async => api.JoinCirclesByEmailResponse200(
          joined: [_apiCircleDetail(verifiedBy: api.VerifiedBy.email)],
        ),
      );

      final result = await repository.joinByEmail();
      expect(result, isA<Ok<List<MyCircle>, AppFailure>>());
      expect(
        (result as Ok<List<MyCircle>, AppFailure>).value.single.verifiedBy,
        CircleVerifiedBy.email,
      );
    });

    test('preserves EMAIL_DOMAIN_NO_MATCH', () async {
      when(() => circlesClient.joinCirclesByEmail())
          .thenThrow(_apiError(404, 'EMAIL_DOMAIN_NO_MATCH'));

      final result = await repository.joinByEmail();
      expect(
        result,
        const Err<List<MyCircle>, AppFailure>(
          ApiFailure(statusCode: 404, code: 'EMAIL_DOMAIN_NO_MATCH'),
        ),
      );
    });
  });

  group('leave', () {
    test('returns Ok(null) on success', () async {
      when(
        () =>
            circlesClient.leaveCircle(circleId: const api.ObjectId(_circleId)),
      ).thenAnswer((_) async {});

      final result = await repository.leave(_circleId);
      expect(result, const Ok<void, AppFailure>(null));
    });

    test('preserves LAST_ADMIN', () async {
      when(() => circlesClient.leaveCircle(circleId: any(named: 'circleId')))
          .thenThrow(_apiError(409, 'LAST_ADMIN'));

      final result = await repository.leave(_circleId);
      expect(
        result,
        const Err<void, AppFailure>(
          ApiFailure(statusCode: 409, code: 'LAST_ADMIN'),
        ),
      );
    });
  });

  group('inviteLink', () {
    test('returns mapped InviteLink on success', () async {
      when(
        () => circlesClient.getInviteLink(
          circleId: const api.ObjectId(_circleId),
        ),
      ).thenAnswer(
        (_) async => const api.InviteLink(
          code: api.InviteCodeValue('ABCD2345'),
          url: 'https://nearbae-in.web.app/join/ABCD2345',
        ),
      );

      final result = await repository.inviteLink(_circleId);
      expect(
        result,
        const Ok<InviteLink, AppFailure>(
          InviteLink(
            code: 'ABCD2345',
            url: 'https://nearbae-in.web.app/join/ABCD2345',
          ),
        ),
      );
    });

    test('maps network failure', () async {
      when(() => circlesClient.getInviteLink(circleId: any(named: 'circleId')))
          .thenThrow(_networkError());

      final result = await repository.inviteLink(_circleId);
      expect(result, const Err<InviteLink, AppFailure>(NetworkFailure()));
    });
  });
}
