import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/match/data/api_match_repository.dart';
import 'package:nearbae/features/match/domain/match_group.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockGroupsClient extends Mock implements api.GroupsClient;

api.PublicUser _apiUser(String id, String name) => api.PublicUser(
  id: api.ObjectId(id),
  name: name,
  avatar: const api.Avatar(type: api.AvatarType.initial, value: 'teal'),
  ratingUp: 4,
  ratingDown: 0,
  verifiedCircleName: null,
);

void main() {
  late _MockGroupsClient client;
  late ApiMatchRepository repo;

  setUp(() {
    client = _MockGroupsClient();
    repo = ApiMatchRepository.forTesting(client);
  });

  test('getGroup maps API group and members to MatchGroup', () async {
    when(
      () => client.getGroup(groupId: const api.ObjectId('grp-1')),
    ).thenAnswer(
      (_) async => api.Group(
        id: const api.ObjectId('grp-1'),
        version: 1,
        origin: api.GroupOrigin.match,
        platform: api.Platform.zepto,
        status: api.GroupStatus.open,
        closeReason: null,
        hostId: const api.ObjectId('u1'),
        hostUpiId: 'riya@okaxis',
        members: [
          api.GroupMember(
            user: _apiUser('u1', 'Riya'),
            role: api.MemberRole.host,
            state: api.MemberState.active,
            items: const [],
            cartValueInr: const api.Inr(120),
            gapInr: const api.Inr(79),
            shareInr: const api.Inr(120),
            payment: const api.MemberPayment(
              status: api.PaymentStatus.notApplicable,
            ),
            itemUnavailable: false,
            receivedAt: null,
          ),
          api.GroupMember(
            user: _apiUser('u2', 'Aman'),
            role: api.MemberRole.joiner,
            state: api.MemberState.active,
            items: const [
              api.GroupItem(
                name: 'Coffee',
                quantity: 1,
                amountInr: api.Inr(58),
              ),
            ],
            cartValueInr: const api.Inr(58),
            gapInr: const api.Inr(141),
            shareInr: const api.Inr(58),
            payment: const api.MemberPayment(status: api.PaymentStatus.pending),
            itemUnavailable: false,
            receivedAt: null,
          ),
        ],
        meetingPoint: null,
        cartValueInr: const api.Inr(178),
        remainingGapInr: const api.Inr(21),
        hostNeededSince: null,
        orderPlacedAt: null,
        closedAt: null,
      ),
    );

    final result = await repo.getGroup('grp-1');
    expect(result, isA<Ok<MatchGroup, AppFailure>>());
    final group = (result as Ok<MatchGroup, AppFailure>).value;
    expect(group.id, 'grp-1');
    expect(group.platform, DeliveryPlatform.zepto);
    expect(group.members, hasLength(2));
    expect(group.members[0].firstName, 'Riya');
    expect(group.members[1].shareInr, 58);
  });

  test('getGroup maps DioException to AppFailure', () async {
    when(() => client.getGroup(groupId: const api.ObjectId('grp-1'))).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/v1/groups/grp-1'),
        type: DioExceptionType.connectionError,
      ),
    );

    final result = await repo.getGroup('grp-1');
    expect(result, isA<Err<MatchGroup, AppFailure>>());
    expect(
      (result as Err<MatchGroup, AppFailure>).error,
      isA<NetworkFailure>(),
    );
  });
}
