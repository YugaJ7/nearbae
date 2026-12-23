import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/requests/data/api_requests_repository.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockRequestsClient extends Mock implements api.RequestsClient;

api.PublicUser _apiUser(String id, String name, {String? circle}) =>
    api.PublicUser(
      id: api.ObjectId(id),
      name: name,
      avatar: const api.Avatar(type: api.AvatarType.initial, value: 'teal'),
      ratingUp: 5,
      ratingDown: 0,
      verifiedCircleName: circle,
    );

api.Request _apiRequest({
  String id = 'req-1',
  api.RequestStatus status = api.RequestStatus.pending,
  String? groupId,
  bool joinedImmediately = false,
}) => api.Request(
  id: api.ObjectId(id),
  from: _apiUser('u1', 'Aman', circle: 'Hostel C'),
  to: _apiUser('u2', 'Riya'),
  platform: api.Platform.blinkit,
  fromCartValueInr: 140,
  fromGapInr: 59,
  distanceM: 30,
  groupId: groupId != null ? api.ObjectId(groupId) : null,
  joinedImmediately: joinedImmediately,
  status: status,
  expiresAt: DateTime.utc(2026, 12, 16, 18, 1),
  createdAt: DateTime.utc(2026, 12, 16, 18),
);

api.Group _apiGroup(String id) => api.Group(
  id: api.ObjectId(id),
  version: 1,
  origin: api.GroupOrigin.match,
  platform: api.Platform.blinkit,
  status: api.GroupStatus.open,
  closeReason: null,
  hostId: const api.ObjectId('u2'),
  hostUpiId: 'riya@okaxis',
  cartValueInr: const api.Inr(95),
  remainingGapInr: const api.Inr(0),
  members: [
    api.GroupMember(
      user: _apiUser('u2', 'Riya'),
      role: api.MemberRole.host,
      state: api.MemberState.active,
      items: const [],
      cartValueInr: const api.Inr(95),
      gapInr: const api.Inr(0),
      shareInr: const api.Inr(95),
      payment: const api.MemberPayment(status: api.PaymentStatus.notApplicable),
      itemUnavailable: false,
      receivedAt: null,
    ),
  ],
  meetingPoint: null,
  hostNeededSince: null,
  orderPlacedAt: null,
  closedAt: null,
);

void main() {
  late _MockRequestsClient client;
  late ApiRequestsRepository repo;

  setUpAll(() {
    registerFallbackValue(
      const api.RequestCreateRequest(toIntentId: api.ObjectId('fallback')),
    );
    registerFallbackValue(const api.ObjectId('fallback'));
    registerFallbackValue(api.ListRequestsDirection.out);
    registerFallbackValue(api.RequestStatus.pending);
  });

  setUp(() {
    client = _MockRequestsClient();
    repo = ApiRequestsRepository.forTesting(client);
  });

  test('sendRequest maps response to JoinRequest', () async {
    when(() => client.sendRequest(body: any(named: 'body')))
        .thenAnswer((_) async => _apiRequest());

    final result = await repo.sendRequest('intent-2');
    expect(result, isA<Ok<JoinRequest, AppFailure>>());
    final req = (result as Ok<JoinRequest, AppFailure>).value;
    expect(req.id, 'req-1');
    expect(req.from.name, 'Aman');
    expect(req.from.verifiedCircleName, 'Hostel C');
    expect(req.platform, DeliveryPlatform.blinkit);
    expect(req.fromCartValueInr, 140);
    expect(req.fromGapInr, 59);
    expect(req.joinedImmediately, isFalse);
  });

  test('listPending passes direction and pending status', () async {
    when(
      () => client.listRequests(
        direction: api.ListRequestsDirection.out,
        status: api.RequestStatus.pending,
      ),
    ).thenAnswer(
      (_) async => api.ListRequestsResponse200(items: [_apiRequest()]),
    );

    final result = await repo.listPending(RequestDirection.outgoing);
    expect(result, isA<Ok<List<JoinRequest>, AppFailure>>());
    expect((result as Ok<List<JoinRequest>, AppFailure>).value, hasLength(1));
  });

  test('getRequest returns mapped JoinRequest', () async {
    when(() => client.getRequest(requestId: const api.ObjectId('req-1')))
        .thenAnswer((_) async => _apiRequest());

    final result = await repo.getRequest('req-1');
    expect(result, isA<Ok<JoinRequest, AppFailure>>());
    expect((result as Ok<JoinRequest, AppFailure>).value.id, 'req-1');
  });

  test('acceptRequest returns RequestAcceptance with groupId', () async {
    when(() => client.acceptRequest(requestId: const api.ObjectId('req-1')))
        .thenAnswer(
          (_) async => api.RequestAccepted(
            request: _apiRequest(
              status: api.RequestStatus.accepted,
              groupId: 'grp-1',
            ),
            group: _apiGroup('grp-1'),
          ),
        );

    final result = await repo.acceptRequest('req-1');
    expect(result, isA<Ok<RequestAcceptance, AppFailure>>());
    final accepted = (result as Ok<RequestAcceptance, AppFailure>).value;
    expect(accepted.groupId, 'grp-1');
    expect(accepted.request.status, RequestStatus.accepted);
  });

  test('declineRequest and cancelRequest return mapped JoinRequest', () async {
    when(
      () => client.declineRequest(requestId: const api.ObjectId('req-1')),
    ).thenAnswer((_) async => _apiRequest(status: api.RequestStatus.declined));
    when(
      () => client.cancelRequest(requestId: const api.ObjectId('req-1')),
    ).thenAnswer((_) async => _apiRequest(status: api.RequestStatus.cancelled));

    final declined = await repo.declineRequest('req-1');
    final cancelled = await repo.cancelRequest('req-1');
    expect(
      (declined as Ok<JoinRequest, AppFailure>).value.status,
      RequestStatus.declined,
    );
    expect(
      (cancelled as Ok<JoinRequest, AppFailure>).value.status,
      RequestStatus.cancelled,
    );
  });

  test('maps DioException error envelope to ApiFailure', () async {
    when(() => client.sendRequest(body: any(named: 'body'))).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/v1/requests'),
        type: DioExceptionType.badResponse,
        response: Response<Map<String, Object?>>(
          requestOptions: RequestOptions(path: '/v1/requests'),
          statusCode: 429,
          data: {
            'error': {
              'code': 'REQUEST_RATE_LIMITED',
              'details': {'retryAfterS': 120},
            },
          },
        ),
      ),
    );

    final result = await repo.sendRequest('intent-2');
    expect(result, isA<Err<JoinRequest, AppFailure>>());
    final err = (result as Err<JoinRequest, AppFailure>).error as ApiFailure;
    expect(err.code, 'REQUEST_RATE_LIMITED');
    expect(err.details['retryAfterS'], 120);
  });
}
