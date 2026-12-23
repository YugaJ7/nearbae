import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/features/group/data/api_group_repository.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/domain/group_change.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

import 'group_api_fixtures.dart';

class _MockGroupsClient extends Mock implements api.GroupsClient;

class _MockRealtimeClient extends Mock implements RealtimeClient;

api.Group _sampleApiGroup({api.GroupStatus status = api.GroupStatus.open}) =>
    apiGroupFixture(status: status);

void main() {
  late _MockGroupsClient client;
  late _MockRealtimeClient realtime;
  late StreamController<api.RtGroupUpdatedEvent> groupUpdated;
  late ApiGroupRepository repo;

  setUpAll(() {
    registerFallbackValue(const api.ObjectId('fallback'));
    registerFallbackValue(const api.MeetingPointRequest(label: 'Gate'));
    registerFallbackValue(const api.MyItemsRequest(items: []));
    registerFallbackValue(
      const api.PaymentMarkRequest(method: api.PaymentMethod.cash),
    );
    registerFallbackValue(
      const api.FindMoreRequest(location: api.GeoPointInput(lat: 0, lng: 0)),
    );
  });

  setUp(() {
    client = _MockGroupsClient();
    realtime = _MockRealtimeClient();
    groupUpdated = StreamController<api.RtGroupUpdatedEvent>.broadcast();
    when(() => realtime.groupUpdated).thenAnswer((_) => groupUpdated.stream);
    repo = ApiGroupRepository.forTesting(client, realtime);
  });

  tearDown(() => groupUpdated.close());

  test('changes emits only this group, mapped to GroupChange', () async {
    final changes = <GroupChange>[];
    final subscription = repo.changes('grp-1').listen(changes.add);
    addTearDown(subscription.cancel);

    groupUpdated
      ..add(rtGroupUpdatedEventFixture(groupId: 'grp-2', version: 9))
      ..add(rtGroupUpdatedEventFixture(groupId: 'grp-1', version: 3))
      ..add(
        rtGroupUpdatedEventFixture(
          groupId: 'grp-1',
          version: 4,
          deleted: true,
          closeReason: api.GroupCloseReason.completed,
          ratingPromptId: 'prompt-1',
        ),
      );
    await pumpEventQueue();

    expect(changes, const [
      GroupChange(groupId: 'grp-1', version: 3),
      GroupChange(
        groupId: 'grp-1',
        version: 4,
        deleted: true,
        closeReason: GroupCloseReason.completed,
        ratingPromptId: 'prompt-1',
      ),
    ]);
  });

  test('getGroup returns Ok(Group) on success', () async {
    when(() => client.getGroup(groupId: const api.ObjectId('grp-1')))
        .thenAnswer((_) async => _sampleApiGroup());

    final result = await repo.getGroup('grp-1');
    expect(result, isA<Ok<Group, AppFailure>>());
    expect((result as Ok<Group, AppFailure>).value.id, 'grp-1');
  });

  test('becomeHost calls client.becomeHost', () async {
    when(() => client.becomeHost(groupId: const api.ObjectId('grp-1')))
        .thenAnswer((_) async => _sampleApiGroup());

    final result = await repo.becomeHost('grp-1');
    expect(result, isA<Ok<Group, AppFailure>>());
    verify(() => client.becomeHost(groupId: const api.ObjectId('grp-1')))
        .called(1);
  });

  test('setMeetingPoint passes MeetingPointRequest', () async {
    when(
      () => client.setMeetingPoint(
        groupId: const api.ObjectId('grp-1'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((_) async => _sampleApiGroup());

    final result = await repo.setMeetingPoint(
      'grp-1',
      label: 'North Gate',
      note: 'Near guard',
    );
    expect(result, isA<Ok<Group, AppFailure>>());
    verify(
      () => client.setMeetingPoint(
        groupId: const api.ObjectId('grp-1'),
        body: const api.MeetingPointRequest(
          label: 'North Gate',
          note: 'Near guard',
        ),
      ),
    ).called(1);
  });

  test('setMyItems passes mapped items and optional shareInr', () async {
    when(
      () => client.setMyItems(
        groupId: const api.ObjectId('grp-1'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((_) async => _sampleApiGroup());

    final result = await repo.setMyItems(
      'grp-1',
      items: const [GroupItem(name: 'Milk', quantity: 2, amountInr: 120)],
      shareInr: 120,
    );
    expect(result, isA<Ok<Group, AppFailure>>());
    verify(
      () => client.setMyItems(
        groupId: const api.ObjectId('grp-1'),
        body: const api.MyItemsRequest(
          items: [
            api.GroupItem(name: 'Milk', quantity: 2, amountInr: api.Inr(120)),
          ],
          shareInr: api.Inr(120),
        ),
      ),
    ).called(1);
  });

  test(
    'markPayment sends status: sent for UPI and omits status for cash',
    () async {
      when(
        () => client.markMyPayment(
          groupId: const api.ObjectId('grp-1'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => _sampleApiGroup());

      await repo.markPayment('grp-1', method: GroupPaymentMethod.upi);
      verify(
        () => client.markMyPayment(
          groupId: const api.ObjectId('grp-1'),
          body: const api.PaymentMarkRequest(
            method: api.PaymentMethod.upi,
            status: api.PaymentMarkRequestStatus.sent,
          ),
        ),
      ).called(1);

      await repo.markPayment('grp-1', method: GroupPaymentMethod.cash);
      verify(
        () => client.markMyPayment(
          groupId: const api.ObjectId('grp-1'),
          body: const api.PaymentMarkRequest(method: api.PaymentMethod.cash),
        ),
      ).called(1);
    },
  );

  test('confirmPayment, rejectPayment, remindPayment, markItemUnavailable '
      'call client', () async {
    when(
      () => client.confirmPayment(
        groupId: const api.ObjectId('grp-1'),
        userId: const api.ObjectId('u2'),
      ),
    ).thenAnswer((_) async => _sampleApiGroup());
    when(
      () => client.rejectPayment(
        groupId: const api.ObjectId('grp-1'),
        userId: const api.ObjectId('u2'),
      ),
    ).thenAnswer((_) async => _sampleApiGroup());
    when(
      () => client.remindPayment(
        groupId: const api.ObjectId('grp-1'),
        userId: const api.ObjectId('u2'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => client.markItemUnavailable(
        groupId: const api.ObjectId('grp-1'),
        userId: const api.ObjectId('u2'),
      ),
    ).thenAnswer((_) async => _sampleApiGroup());

    expect(
      await repo.confirmPayment('grp-1', userId: 'u2'),
      isA<Ok<Group, AppFailure>>(),
    );
    expect(
      await repo.rejectPayment('grp-1', userId: 'u2'),
      isA<Ok<Group, AppFailure>>(),
    );
    expect(
      await repo.remindPayment('grp-1', userId: 'u2'),
      isA<Ok<void, AppFailure>>(),
    );
    expect(
      await repo.markItemUnavailable('grp-1', userId: 'u2'),
      isA<Ok<Group, AppFailure>>(),
    );
  });

  test('markOrderPlaced, markReceived, leave, close call client', () async {
    when(
      () => client.markOrderPlaced(groupId: const api.ObjectId('grp-1')),
    ).thenAnswer((_) async => _sampleApiGroup(status: api.GroupStatus.ordered));
    when(
      () => client.markReceived(groupId: const api.ObjectId('grp-1')),
    ).thenAnswer((_) async => _sampleApiGroup(status: api.GroupStatus.closed));
    when(() => client.leaveGroup(groupId: const api.ObjectId('grp-1')))
        .thenAnswer((_) async => _sampleApiGroup());
    when(() => client.closeGroup(groupId: const api.ObjectId('grp-1')))
        .thenAnswer((_) async {});

    expect(await repo.markOrderPlaced('grp-1'), isA<Ok<Group, AppFailure>>());
    expect(await repo.markReceived('grp-1'), isA<Ok<Group, AppFailure>>());
    expect(await repo.leave('grp-1'), isA<Ok<Group, AppFailure>>());
    expect(await repo.close('grp-1'), isA<Ok<void, AppFailure>>());
  });

  test('findMore rounds coordinates and maps Intent to LiveIntent', () async {
    final now = DateTime.utc(2026, 12, 18, 12);
    when(
      () => client.findMore(
        groupId: const api.ObjectId('grp-1'),
        body: any(named: 'body'),
      ),
    ).thenAnswer(
      (_) async => api.Intent(
        id: const api.ObjectId('int-1'),
        groupId: const api.ObjectId('grp-1'),
        platform: api.Platform.blinkit,
        cartValueInr: 120,
        freeDeliveryGapInr: 79,
        radiusM: api.RadiusM.field100,
        landmark: 'Library',
        status: api.IntentStatus.active,
        renewCount: 0,
        expiresAt: now.add(const Duration(minutes: 30)),
        createdAt: now,
      ),
    );

    final result = await repo.findMore(
      'grp-1',
      lat: 12.9715987,
      lng: 77.5945627,
      landmark: 'Library',
    );
    expect(result, isA<Ok<LiveIntent, AppFailure>>());
    final intent = (result as Ok<LiveIntent, AppFailure>).value;
    expect(intent.id, 'int-1');
    expect(intent.groupId, 'grp-1');
    expect(intent.landmark, 'Library');

    verify(
      () => client.findMore(
        groupId: const api.ObjectId('grp-1'),
        body: const api.FindMoreRequest(
          location: api.GeoPointInput(lat: 12.9716, lng: 77.5946),
          landmark: 'Library',
        ),
      ),
    ).called(1);
  });

  test('maps DioException and FormatException to AppFailure', () async {
    when(() => client.getGroup(groupId: const api.ObjectId('grp-1'))).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/v1/groups/grp-1'),
        type: DioExceptionType.connectionError,
      ),
    );

    final netResult = await repo.getGroup('grp-1');
    expect((netResult as Err<Group, AppFailure>).error, isA<NetworkFailure>());

    when(() => client.becomeHost(groupId: const api.ObjectId('grp-1')))
        .thenThrow(const FormatException('bad payload'));

    final fmtResult = await repo.becomeHost('grp-1');
    expect((fmtResult as Err<Group, AppFailure>).error, isA<UnknownFailure>());
  });
}
