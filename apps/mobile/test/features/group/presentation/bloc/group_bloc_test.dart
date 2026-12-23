import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/platform/upi_launcher.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/domain/group_change.dart';
import 'package:nearbae/features/group/domain/group_repository.dart';
import 'package:nearbae/features/group/presentation/bloc/group_bloc.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/ratings/domain/rating_prompt.dart';
import 'package:nearbae/features/ratings/domain/ratings_repository.dart';

class _MockGroupRepository extends Mock implements GroupRepository;

class _MockRealtimeClient extends Mock implements RealtimeClient;

class _MockUpiLauncher extends Mock implements UpiLauncher;

class _MockLocationService extends Mock implements LocationService;

class _MockRatingsRepository extends Mock implements RatingsRepository;

const _groupId = '6760000000000000000000f2';
const _hostId = '675e00000000000000000019';
const _joinerId = '675e00000000000000000088';
const _promptId = '676000000000000000000099';
const _notFound = ApiFailure(statusCode: 404, code: 'NOT_FOUND');

GroupMember _member({
  required String userId,
  required String name,
  required GroupMemberRole role,
  bool active = true,
  int shareInr = 0,
  MemberPayment payment = const MemberPayment(
    status: MemberPaymentStatus.notApplicable,
  ),
  List<GroupItem> items = const [],
}) => GroupMember(
  userId: userId,
  firstName: name,
  ratingUp: 5,
  ratingDown: 0,
  role: role,
  active: active,
  items: items,
  shareInr: shareInr,
  cartValueInr: 100,
  gapInr: 50,
  payment: payment,
  itemUnavailable: false,
);

Group _group({
  int version = 1,
  GroupStatus status = GroupStatus.open,
  String? hostId = _hostId,
  String? hostUpiId = 'neha@okaxis',
  int joinerShareInr = 50,
  bool joinerActive = true,
  MemberPayment joinerPayment = const MemberPayment(
    status: MemberPaymentStatus.pending,
  ),
}) => Group(
  id: _groupId,
  version: version,
  platform: DeliveryPlatform.blinkit,
  status: status,
  hostId: hostId,
  hostUpiId: hostUpiId,
  members: [
    _member(userId: _hostId, name: 'Neha', role: GroupMemberRole.host),
    _member(
      userId: _joinerId,
      name: 'Kunal',
      role: GroupMemberRole.joiner,
      active: joinerActive,
      shareInr: joinerShareInr,
      payment: joinerPayment,
      items: const [GroupItem(name: 'Milk', quantity: 1, amountInr: 50)],
    ),
  ],
  cartValueInr: 150,
  remainingGapInr: 49,
);

GroupReady _ready(
  Group group, {
  String userId = _joinerId,
  GroupBusyAction? busyAction,
  GroupTransientMessage? transientMessage,
}) => GroupState.ready(
  group: group,
  me: group.me(userId),
  busyAction: busyAction,
  transientMessage: transientMessage,
) as GroupReady;

RatingPrompt _prompt({required String id, required String orderRef}) =>
    RatingPrompt(
      id: id,
      orderRef: orderRef,
      platform: DeliveryPlatform.blinkit,
      closedAt: DateTime.utc(2026, 12, 8, 21),
      expiresAt: DateTime.utc(2026, 12, 15, 21),
      targets: const [],
    );

LiveIntent _dummyIntent() => LiveIntent(
  id: 'intent-1',
  status: IntentStatus.active,
  platform: DeliveryPlatform.blinkit,
  cartValueInr: 100,
  freeDeliveryGapInr: 50,
  radiusM: RadiusM.m50,
  createdAt: DateTime.utc(2026, 12, 8),
  expiresAt: DateTime.utc(2026, 12, 8, 0, 30),
  renewCount: 0,
);

void main() {
  late _MockGroupRepository repo;
  late _MockRealtimeClient realtime;
  late _MockUpiLauncher upiLauncher;
  late _MockLocationService locationService;
  late _MockRatingsRepository ratings;
  late StreamController<GroupChange> changesController;
  late StreamController<void> onConnectedController;

  setUpAll(() {
    registerFallbackValue(GroupPaymentMethod.upi);
    registerFallbackValue(const <GroupItem>[]);
  });

  setUp(() {
    repo = _MockGroupRepository();
    realtime = _MockRealtimeClient();
    upiLauncher = _MockUpiLauncher();
    locationService = _MockLocationService();
    ratings = _MockRatingsRepository();
    changesController = StreamController<GroupChange>.broadcast();
    onConnectedController = StreamController<void>.broadcast();

    when(() => repo.changes(_groupId))
        .thenAnswer((_) => changesController.stream);
    when(() => realtime.onConnected)
        .thenAnswer((_) => onConnectedController.stream);
  });

  tearDown(() async {
    await changesController.close();
    await onConnectedController.close();
  });

  GroupBloc buildBloc() =>
      GroupBloc(repo, realtime, upiLauncher, locationService, ratings);

  /// Answers successive `getGroup` calls with [responses], in order; a
  /// pending future holds that call until the test completes it.
  void answerGetGroup(List<FutureOr<Result<Group, AppFailure>>> responses) {
    final queue = [...responses];
    when(() => repo.getGroup(_groupId))
        .thenAnswer((_) => Future.sync(() => queue.removeAt(0)));
  }

  const startAsJoiner = GroupEvent.started(
    groupId: _groupId,
    currentUserId: _joinerId,
  );
  const startAsHost = GroupEvent.started(
    groupId: _groupId,
    currentUserId: _hostId,
  );

  group('GroupBloc initial load', () {
    blocTest<GroupBloc, GroupState>(
      'emits loading then ready when getGroup succeeds',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => Ok(_group()));
        return buildBloc();
      },
      act: (bloc) => bloc.add(startAsJoiner),
      expect: () => [
        const GroupState.loading(),
        GroupState.ready(group: _group(), me: _group().me(_joinerId)),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'maps NetworkFailure to offline on initial load',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => const Err(NetworkFailure()));
        return buildBloc();
      },
      act: (bloc) => bloc.add(startAsJoiner),
      expect: () => [const GroupState.loading(), const GroupState.offline()],
    );

    blocTest<GroupBloc, GroupState>(
      'emits serverWaking on ServerUnavailableFailure',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => const Err(ServerUnavailableFailure()));
        return buildBloc();
      },
      act: (bloc) => bloc.add(startAsJoiner),
      expect: () => [
        const GroupState.loading(),
        const GroupState.serverWaking(),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'emits ended on NOT_FOUND without looking up rating prompts',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => const Err(_notFound));
        return buildBloc();
      },
      act: (bloc) => bloc.add(startAsJoiner),
      expect: () => [const GroupState.loading(), const GroupState.ended()],
      verify: (_) => verifyNever(() => ratings.listPrompts()),
    );

    blocTest<GroupBloc, GroupState>(
      'emits error on UnknownFailure',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => const Err(UnknownFailure()));
        return buildBloc();
      },
      act: (bloc) => bloc.add(startAsJoiner),
      expect: () => [
        const GroupState.loading(),
        const GroupState.error(UnknownFailure()),
      ],
    );
  });

  group('GroupBloc realtime version rule, reconnect, resume, and close', () {
    blocTest<GroupBloc, GroupState>(
      'ignores version <= local, refetches on version > local, reconnect, '
      'and app resume',
      build: () {
        var calls = 0;
        when(() => repo.getGroup(_groupId)).thenAnswer((_) async {
          calls++;
          return Ok(_group(version: calls == 1 ? 2 : 3));
        });
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();

        changesController
          // Another group's change -> ignored.
          ..add(
            const GroupChange(groupId: '6760000000000000000000ff', version: 99),
          )
          // Older or equal version -> ignored.
          ..add(const GroupChange(groupId: _groupId, version: 2))
          ..add(const GroupChange(groupId: _groupId, version: 1));
        await pumpEventQueue();

        // Newer version -> triggers refetch.
        changesController.add(const GroupChange(groupId: _groupId, version: 3));
        await pumpEventQueue();

        // Reconnect & resume -> trigger refetch.
        onConnectedController.add(null);
        await pumpEventQueue();
        bloc.add(const GroupEvent.appResumed());
      },
      verify: (_) {
        // initial (1) + v3 refetch (1) + reconnect (1) + resume (1) = 4
        verify(() => repo.getGroup(_groupId)).called(4);
        verify(() => repo.changes(_groupId)).called(1);
      },
      expect: () => [
        const GroupState.loading(),
        GroupState.ready(
          group: _group(version: 2),
          me: _group(version: 2).me(_joinerId),
        ),
        GroupState.ready(
          group: _group(version: 3),
          me: _group(version: 3).me(_joinerId),
        ),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'transitions to ended with closeReason and ratingPromptId on a deleted '
      'change',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => Ok(_group(version: 2)));
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        changesController.add(
          const GroupChange(
            groupId: _groupId,
            version: 3,
            deleted: true,
            closeReason: GroupCloseReason.completed,
            ratingPromptId: _promptId,
          ),
        );
      },
      expect: () => [
        const GroupState.loading(),
        GroupState.ready(
          group: _group(version: 2),
          me: _group(version: 2).me(_joinerId),
        ),
        const GroupState.ended(
          closeReason: GroupCloseReason.completed,
          ratingPromptId: _promptId,
        ),
      ],
    );

    test('cancels realtime subscriptions on close', () async {
      when(() => repo.getGroup(_groupId)).thenAnswer((_) async => Ok(_group()));
      final bloc = buildBloc()..add(startAsJoiner);
      await pumpEventQueue();
      expect(changesController.hasListener, isTrue);
      expect(onConnectedController.hasListener, isTrue);

      await bloc.close();
      expect(changesController.hasListener, isFalse);
      expect(onConnectedController.hasListener, isFalse);
    });

    test(
      'started for another group replaces the realtime subscription',
      () async {
        const otherGroupId = '6760000000000000000000aa';
        final otherChanges = StreamController<GroupChange>.broadcast();
        addTearDown(otherChanges.close);
        when(() => repo.changes(otherGroupId))
            .thenAnswer((_) => otherChanges.stream);
        when(() => repo.getGroup(any())).thenAnswer((_) async => Ok(_group()));

        final bloc = buildBloc()..add(startAsJoiner);
        await pumpEventQueue();
        expect(changesController.hasListener, isTrue);

        bloc.add(
          const GroupEvent.started(
            groupId: otherGroupId,
            currentUserId: _joinerId,
          ),
        );
        await pumpEventQueue();
        expect(changesController.hasListener, isFalse);
        expect(otherChanges.hasListener, isTrue);

        await bloc.close();
        expect(otherChanges.hasListener, isFalse);
      },
    );
  });

  group('GroupBloc ended is terminal', () {
    late Completer<Result<Group, AppFailure>> pendingGet;

    setUp(() => pendingGet = Completer<Result<Group, AppFailure>>());

    blocTest<GroupBloc, GroupState>(
      'a refresh resolving after a deleted change does not revive the group',
      build: () {
        answerGetGroup([Ok(_group(version: 2)), pendingGet.future]);
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(const GroupEvent.refreshed());
        await pumpEventQueue();
        changesController.add(
          const GroupChange(
            groupId: _groupId,
            version: 3,
            deleted: true,
            closeReason: GroupCloseReason.hostLeft,
          ),
        );
        await pumpEventQueue();
        pendingGet.complete(Ok(_group(version: 3)));
        await pumpEventQueue();
      },
      expect: () => [
        const GroupState.loading(),
        _ready(_group(version: 2)),
        const GroupState.ended(closeReason: GroupCloseReason.hostLeft),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'an app resume failing after the group ended emits nothing',
      build: () {
        answerGetGroup([Ok(_group()), pendingGet.future]);
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(const GroupEvent.appResumed());
        await pumpEventQueue();
        changesController.add(
          const GroupChange(groupId: _groupId, version: 2, deleted: true),
        );
        await pumpEventQueue();
        pendingGet.complete(const Err(NetworkFailure()));
        await pumpEventQueue();
      },
      expect: () => [
        const GroupState.loading(),
        _ready(_group()),
        const GroupState.ended(),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'a late NOT_FOUND after a completed close keeps the rating prompt',
      build: () {
        answerGetGroup([
          Ok(_group(version: 2, status: GroupStatus.ordered)),
          pendingGet.future,
        ]);
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(const GroupEvent.refreshed());
        await pumpEventQueue();
        changesController.add(
          const GroupChange(
            groupId: _groupId,
            version: 3,
            deleted: true,
            closeReason: GroupCloseReason.completed,
            ratingPromptId: _promptId,
          ),
        );
        await pumpEventQueue();
        pendingGet.complete(const Err(_notFound));
        await pumpEventQueue();
      },
      expect: () => [
        const GroupState.loading(),
        _ready(_group(version: 2, status: GroupStatus.ordered)),
        const GroupState.ended(
          closeReason: GroupCloseReason.completed,
          ratingPromptId: _promptId,
        ),
      ],
      verify: (_) => verifyNever(() => ratings.listPrompts()),
    );

    blocTest<GroupBloc, GroupState>(
      'the initial load resolving after a deleted change stays ended',
      build: () {
        answerGetGroup([pendingGet.future]);
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        changesController.add(
          const GroupChange(
            groupId: _groupId,
            version: 2,
            deleted: true,
            closeReason: GroupCloseReason.adminClosed,
          ),
        );
        await pumpEventQueue();
        pendingGet.complete(Ok(_group()));
        await pumpEventQueue();
      },
      expect: () => [
        const GroupState.loading(),
        const GroupState.ended(closeReason: GroupCloseReason.adminClosed),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'a realtime refetch resolving after the host closed the group stays '
      'ended',
      build: () {
        answerGetGroup([
          Ok(_group(status: GroupStatus.hostNeeded)),
          pendingGet.future,
        ]);
        when(() => repo.close(_groupId))
            .thenAnswer((_) async => const Ok(null));
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsHost);
        await pumpEventQueue();
        changesController.add(const GroupChange(groupId: _groupId, version: 2));
        await pumpEventQueue();
        bloc.add(const GroupEvent.close());
        await pumpEventQueue();
        pendingGet.complete(Ok(_group(version: 2)));
        await pumpEventQueue();
      },
      expect: () => [
        const GroupState.loading(),
        _ready(_group(status: GroupStatus.hostNeeded), userId: _hostId),
        _ready(
          _group(status: GroupStatus.hostNeeded),
          userId: _hostId,
          busyAction: GroupBusyAction.close,
        ),
        const GroupState.ended(closeReason: GroupCloseReason.hostLeft),
      ],
    );
  });

  group('GroupBloc leave', () {
    late Completer<Result<Group, AppFailure>> pendingLeave;

    setUp(() => pendingLeave = Completer<Result<Group, AppFailure>>());

    blocTest<GroupBloc, GroupState>(
      'a successful leave ends as left',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => Ok(_group()));
        when(
          () => repo.leave(_groupId),
        ).thenAnswer((_) async => Ok(_group(version: 2, joinerActive: false)));
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(const GroupEvent.leave());
      },
      expect: () => [
        const GroupState.loading(),
        _ready(_group()),
        _ready(_group(), busyAction: GroupBusyAction.leave),
        const GroupState.ended(left: true),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'a leave that closes the group ends as left even when the close event '
      'arrives first',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => Ok(_group()));
        when(() => repo.leave(_groupId)).thenAnswer((_) => pendingLeave.future);
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(const GroupEvent.leave());
        await pumpEventQueue();
        changesController.add(
          const GroupChange(
            groupId: _groupId,
            version: 2,
            deleted: true,
            closeReason: GroupCloseReason.notEnoughMembers,
          ),
        );
        await pumpEventQueue();
        pendingLeave.complete(
          Ok(_group(version: 2, status: GroupStatus.closed)),
        );
        await pumpEventQueue();
      },
      expect: () => [
        const GroupState.loading(),
        _ready(_group()),
        _ready(_group(), busyAction: GroupBusyAction.leave),
        const GroupState.ended(closeReason: GroupCloseReason.notEnoughMembers),
        const GroupState.ended(left: true),
      ],
    );
  });

  group('GroupBloc missed close of an ordered group', () {
    final ordered = _group(version: 2, status: GroupStatus.ordered);

    blocTest<GroupBloc, GroupState>(
      'a refetch NOT_FOUND ends completed with the matching rating prompt',
      build: () {
        answerGetGroup([Ok(ordered), const Err(_notFound)]);
        when(() => ratings.listPrompts()).thenAnswer(
          (_) async => Ok([
            _prompt(id: '676000000000000000000011', orderRef: 'other-group'),
            _prompt(id: _promptId, orderRef: _groupId),
          ]),
        );
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(const GroupEvent.refreshed());
      },
      expect: () => [
        const GroupState.loading(),
        _ready(ordered),
        const GroupState.ended(
          closeReason: GroupCloseReason.completed,
          ratingPromptId: _promptId,
        ),
      ],
      verify: (_) => verify(() => ratings.listPrompts()).called(1),
    );

    blocTest<GroupBloc, GroupState>(
      'a refetch NOT_FOUND still ends completed when listing prompts fails',
      build: () {
        answerGetGroup([Ok(ordered), const Err(_notFound)]);
        when(() => ratings.listPrompts())
            .thenAnswer((_) async => const Err(NetworkFailure()));
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(const GroupEvent.appResumed());
      },
      expect: () => [
        const GroupState.loading(),
        _ready(ordered),
        const GroupState.ended(closeReason: GroupCloseReason.completed),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'a refetch NOT_FOUND ends completed without a prompt when none matches',
      build: () {
        answerGetGroup([Ok(ordered), const Err(_notFound)]);
        when(() => ratings.listPrompts()).thenAnswer(
          (_) async => Ok([
            _prompt(id: '676000000000000000000011', orderRef: 'other-group'),
          ]),
        );
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(const GroupEvent.refreshed());
      },
      expect: () => [
        const GroupState.loading(),
        _ready(ordered),
        const GroupState.ended(closeReason: GroupCloseReason.completed),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'an action NOT_FOUND after ordering also restores the rating prompt',
      build: () {
        answerGetGroup([Ok(ordered), const Err(_notFound)]);
        when(() => repo.markReceived(_groupId))
            .thenAnswer((_) async => const Err(_notFound));
        when(() => ratings.listPrompts()).thenAnswer(
          (_) async => Ok([_prompt(id: _promptId, orderRef: _groupId)]),
        );
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(const GroupEvent.received());
      },
      expect: () => [
        const GroupState.loading(),
        _ready(ordered),
        _ready(ordered, busyAction: GroupBusyAction.received),
        const GroupState.ended(
          closeReason: GroupCloseReason.completed,
          ratingPromptId: _promptId,
        ),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'a refetch NOT_FOUND before ordering ends without a rating lookup',
      build: () {
        answerGetGroup([Ok(_group()), const Err(_notFound)]);
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(const GroupEvent.refreshed());
      },
      expect: () => [
        const GroupState.loading(),
        _ready(_group()),
        const GroupState.ended(),
      ],
      verify: (_) => verifyNever(() => ratings.listPrompts()),
    );
  });

  group('GroupBloc background refresh failures', () {
    late Completer<Result<Group, AppFailure>> pendingOrder;

    setUp(() => pendingOrder = Completer<Result<Group, AppFailure>>());

    blocTest<GroupBloc, GroupState>(
      'a failed refresh keeps the in-flight action and only shows offline',
      build: () {
        answerGetGroup([Ok(_group()), const Err(NetworkFailure())]);
        when(() => repo.markOrderPlaced(_groupId))
            .thenAnswer((_) => pendingOrder.future);
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsHost);
        await pumpEventQueue();
        bloc.add(const GroupEvent.placeOrder());
        await pumpEventQueue();
        // The refresh fails while the order call is still in flight.
        bloc.add(const GroupEvent.refreshed());
        await pumpEventQueue();
        pendingOrder.complete(
          Ok(_group(version: 2, status: GroupStatus.ordered)),
        );
        await pumpEventQueue();
      },
      expect: () => [
        const GroupState.loading(),
        _ready(_group(), userId: _hostId),
        _ready(
          _group(),
          userId: _hostId,
          busyAction: GroupBusyAction.placeOrder,
        ),
        _ready(
          _group(),
          userId: _hostId,
          busyAction: GroupBusyAction.placeOrder,
          transientMessage: const GroupTransientMessage.offline(),
        ),
        _ready(
          _group(version: 2, status: GroupStatus.ordered),
          userId: _hostId,
          transientMessage: const GroupTransientMessage.offline(),
        ),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'a resume against a waking server keeps the snapshot and shows '
      'serverWaking',
      build: () {
        answerGetGroup([Ok(_group()), const Err(ServerUnavailableFailure())]);
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(const GroupEvent.appResumed());
      },
      expect: () => [
        const GroupState.loading(),
        _ready(_group()),
        _ready(
          _group(),
          transientMessage: const GroupTransientMessage.serverWaking(),
        ),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'other background refresh failures keep the snapshot without a message',
      build: () {
        answerGetGroup([Ok(_group()), const Err(UnknownFailure())]);
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(const GroupEvent.refreshed());
      },
      expect: () => [const GroupState.loading(), _ready(_group())],
      verify: (_) => verify(() => repo.getGroup(_groupId)).called(2),
    );
  });

  group('GroupBloc live group protection', () {
    test('an action on a member who just left refreshes the group instead of '
        'ending it', () async {
      final refreshed = _group(version: 5);
      answerGetGroup([Ok(_group()), Ok(refreshed)]);
      when(() => repo.confirmPayment(_groupId, userId: _joinerId))
          .thenAnswer((_) async => const Err(_notFound));
      final bloc = buildBloc()..add(startAsHost);
      await pumpEventQueue();

      bloc.add(const GroupEvent.confirmPayment(_joinerId));
      await pumpEventQueue();

      final state = bloc.state as GroupReady;
      expect(state.group.version, 5);
      expect(state.busyAction, isNull);
      expect(state.transientMessage, const GroupTransientMessage.memberGone());
      await bloc.close();
    });

    test(
      'a late older change does not cancel the refetch of a newer one',
      () async {
        final changes = StreamController<GroupChange>.broadcast();
        addTearDown(changes.close);
        when(() => repo.changes(_groupId)).thenAnswer((_) => changes.stream);
        final pending = Completer<Result<Group, AppFailure>>();
        answerGetGroup([Ok(_group(version: 5)), pending.future]);
        final bloc = buildBloc()..add(startAsJoiner);
        await pumpEventQueue();

        changes.add(const GroupChange(groupId: _groupId, version: 6));
        await pumpEventQueue();
        changes.add(const GroupChange(groupId: _groupId, version: 5));
        await pumpEventQueue();
        pending.complete(Ok(_group(version: 6)));
        await pumpEventQueue();

        expect((bloc.state as GroupReady).group.version, 6);
        await bloc.close();
      },
    );
  });

  group('GroupBloc UPI payment flow', () {
    test('a payment is not marked when the host or share changed since the '
        'question was asked', () async {
      answerGetGroup([Ok(_group())]);
      final bloc = buildBloc()..add(startAsJoiner);
      await pumpEventQueue();

      for (final event in const [
        GroupEvent.confirmPaid(hostId: 'someone-else', amountInr: 50),
        GroupEvent.confirmPaid(hostId: _hostId, amountInr: 49),
      ]) {
        bloc
          ..add(const GroupEvent.clearTransient())
          ..add(event);
        await pumpEventQueue();
        expect(
          (bloc.state as GroupReady).transientMessage,
          const GroupTransientMessage.paymentChanged(),
        );
      }

      verifyNever(
        () => repo.markPayment(_groupId, method: GroupPaymentMethod.upi),
      );
      await bloc.close();
    });

    blocTest<GroupBloc, GroupState>(
      'payUpi emits awaitingPaymentConfirmation when UPI app launches, '
      'then confirmPaid marks UPI',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => Ok(_group()));
        when(
          () => upiLauncher.launch(
            upiId: 'neha@okaxis',
            name: 'Neha',
            amountInr: 50,
            note: 'Nearbae order',
          ),
        ).thenAnswer((_) async => UpiLaunchResult.launched);
        when(() => repo.markPayment(_groupId, method: GroupPaymentMethod.upi))
            .thenAnswer(
              (_) async => Ok(
                _group(
                  version: 2,
                  joinerPayment: const MemberPayment(
                    status: MemberPaymentStatus.sent,
                    method: GroupPaymentMethod.upi,
                  ),
                ),
              ),
            );
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(
          const GroupEvent.payUpi(
            payeeFallbackName: 'Host',
            note: 'Nearbae order',
          ),
        );
        await pumpEventQueue();
        bloc.add(const GroupEvent.confirmPaid());
      },
      expect: () => [
        const GroupState.loading(),
        GroupState.ready(group: _group(), me: _group().me(_joinerId)),
        GroupState.ready(
          group: _group(),
          me: _group().me(_joinerId),
          busyAction: GroupBusyAction.payUpi,
        ),
        GroupState.ready(
          group: _group(),
          me: _group().me(_joinerId),
          paymentPrompt: const GroupPaymentPrompt.awaitingPaymentConfirmation(),
        ),
        GroupState.ready(
          group: _group(),
          me: _group().me(_joinerId),
          busyAction: GroupBusyAction.confirmPaid,
        ),
        GroupState.ready(
          group: _group(
            version: 2,
            joinerPayment: const MemberPayment(
              status: MemberPaymentStatus.sent,
              method: GroupPaymentMethod.upi,
            ),
          ),
          me: _group(
            version: 2,
            joinerPayment: const MemberPayment(
              status: MemberPaymentStatus.sent,
              method: GroupPaymentMethod.upi,
            ),
          ).me(_joinerId),
        ),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'payUpi emits upiFallback when no UPI app is installed',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => Ok(_group()));
        when(
          () => upiLauncher.launch(
            upiId: 'neha@okaxis',
            name: 'Neha',
            amountInr: 50,
            note: 'Nearbae order',
          ),
        ).thenAnswer((_) async => UpiLaunchResult.noApp);
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(
          const GroupEvent.payUpi(
            payeeFallbackName: 'Host',
            note: 'Nearbae order',
          ),
        );
      },
      expect: () => [
        const GroupState.loading(),
        GroupState.ready(group: _group(), me: _group().me(_joinerId)),
        GroupState.ready(
          group: _group(),
          me: _group().me(_joinerId),
          busyAction: GroupBusyAction.payUpi,
        ),
        GroupState.ready(
          group: _group(),
          me: _group().me(_joinerId),
          paymentPrompt: const GroupPaymentPrompt.upiFallback(
            upiId: 'neha@okaxis',
            amountInr: 50,
          ),
        ),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'payUpi emits hostHasNoUpi when host has no UPI ID',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => Ok(_group(hostUpiId: null)));
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(
          const GroupEvent.payUpi(
            payeeFallbackName: 'Host',
            note: 'Nearbae order',
          ),
        );
      },
      expect: () => [
        const GroupState.loading(),
        GroupState.ready(
          group: _group(hostUpiId: null),
          me: _group(hostUpiId: null).me(_joinerId),
        ),
        GroupState.ready(
          group: _group(hostUpiId: null),
          me: _group(hostUpiId: null).me(_joinerId),
          transientMessage: const GroupTransientMessage.hostHasNoUpi(
            hostName: 'Neha',
          ),
        ),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'payUpi emits shareRequired when shareInr < 1',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => Ok(_group(joinerShareInr: 0)));
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsJoiner);
        await pumpEventQueue();
        bloc.add(
          const GroupEvent.payUpi(
            payeeFallbackName: 'Host',
            note: 'Nearbae order',
          ),
        );
      },
      expect: () => [
        const GroupState.loading(),
        GroupState.ready(
          group: _group(joinerShareInr: 0),
          me: _group(joinerShareInr: 0).me(_joinerId),
        ),
        GroupState.ready(
          group: _group(joinerShareInr: 0),
          me: _group(joinerShareInr: 0).me(_joinerId),
          transientMessage: const GroupTransientMessage.shareRequired(),
        ),
      ],
    );
  });

  group('GroupBloc actions and error mapping', () {
    blocTest<GroupBloc, GroupState>(
      'handles host & joiner actions and updates snapshot only if version '
      'is newer',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => Ok(_group()));
        when(() => repo.becomeHost(_groupId))
            .thenAnswer((_) async => Ok(_group(version: 2)));
        when(
          () => repo.setMeetingPoint(
            _groupId,
            label: 'Gate 2',
            note: 'Near guard',
          ),
        ).thenAnswer((_) async => Ok(_group(version: 3)));
        when(
          () => repo.setMyItems(
            _groupId,
            items: any(named: 'items'),
            shareInr: 60,
          ),
        ).thenAnswer((_) async => Ok(_group(version: 4, joinerShareInr: 60)));
        when(() => repo.markPayment(_groupId, method: GroupPaymentMethod.cash))
            .thenAnswer((_) async => Ok(_group(version: 5)));
        when(() => repo.confirmPayment(_groupId, userId: _joinerId))
            .thenAnswer((_) async => Ok(_group(version: 6)));
        when(() => repo.rejectPayment(_groupId, userId: _joinerId))
            .thenAnswer((_) async => Ok(_group(version: 7)));
        when(() => repo.markItemUnavailable(_groupId, userId: _joinerId))
            .thenAnswer((_) async => Ok(_group(version: 8)));
        when(() => repo.markOrderPlaced(_groupId)).thenAnswer(
          (_) async => Ok(_group(version: 9, status: GroupStatus.ordered)),
        );
        when(() => repo.markReceived(_groupId)).thenAnswer(
          (_) async => Ok(_group(version: 10, status: GroupStatus.ordered)),
        );
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsHost);
        await pumpEventQueue();
        bloc.add(const GroupEvent.becomeHost());
        await pumpEventQueue();
        bloc.add(
          const GroupEvent.setMeetingPoint(label: 'Gate 2', note: 'Near guard'),
        );
        await pumpEventQueue();
        bloc.add(
          const GroupEvent.saveItems(
            items: [GroupItem(name: 'Bread', quantity: 1, amountInr: 60)],
            shareInr: 60,
          ),
        );
        await pumpEventQueue();
        bloc.add(const GroupEvent.payCash());
        await pumpEventQueue();
        bloc.add(const GroupEvent.confirmPayment(_joinerId));
        await pumpEventQueue();
        bloc.add(const GroupEvent.rejectPayment(_joinerId));
        await pumpEventQueue();
        bloc.add(const GroupEvent.markItemUnavailable(_joinerId));
        await pumpEventQueue();
        bloc.add(const GroupEvent.placeOrder());
        await pumpEventQueue();
        bloc.add(const GroupEvent.received());
      },
      verify: (bloc) {
        final state = bloc.state;
        expect(state, isA<GroupReady>());
        expect((state as GroupReady).group.version, 10);
      },
    );

    blocTest<GroupBloc, GroupState>(
      'maps domain failure codes to transientMessage and NOT_FOUND to ended',
      build: () {
        answerGetGroup([Ok(_group()), const Err(_notFound)]);
        when(() => repo.markOrderPlaced(_groupId)).thenAnswer(
          (_) async => const Err(
            ApiFailure(statusCode: 409, code: 'PAYMENTS_NOT_SETTLED'),
          ),
        );
        when(() => repo.becomeHost(_groupId)).thenAnswer(
          (_) async => const Err(
            ApiFailure(statusCode: 409, code: 'HOST_CHANGE_LOCKED'),
          ),
        );
        when(() => repo.remindPayment(_groupId, userId: _joinerId)).thenAnswer(
          (_) async =>
              const Err(ApiFailure(statusCode: 429, code: 'REMIND_TOO_SOON')),
        );
        when(() => repo.leave(_groupId)).thenAnswer(
          (_) async =>
              const Err(ApiFailure(statusCode: 409, code: 'LEAVE_NOT_ALLOWED')),
        );
        when(() => repo.close(_groupId))
            .thenAnswer((_) async => const Err(_notFound));
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsHost);
        await pumpEventQueue();
        bloc.add(const GroupEvent.placeOrder());
        await pumpEventQueue();
        bloc.add(const GroupEvent.becomeHost());
        await pumpEventQueue();
        bloc.add(const GroupEvent.remindPayment(_joinerId));
        await pumpEventQueue();
        bloc.add(const GroupEvent.leave());
        await pumpEventQueue();
        bloc.add(const GroupEvent.clearTransient());
        await pumpEventQueue();
        bloc.add(const GroupEvent.close());
      },
      expect: () => [
        const GroupState.loading(),
        GroupState.ready(group: _group(), me: _group().me(_hostId)),
        // placeOrder -> PAYMENTS_NOT_SETTLED
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          busyAction: GroupBusyAction.placeOrder,
        ),
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          transientMessage: const GroupTransientMessage.paymentsNotSettled(),
        ),
        // becomeHost -> HOST_CHANGE_LOCKED
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          busyAction: GroupBusyAction.becomeHost,
        ),
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          transientMessage: const GroupTransientMessage.hostChangeLocked(),
        ),
        // remindPayment -> REMIND_TOO_SOON
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          busyAction: GroupBusyAction.remindPayment,
        ),
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          transientMessage: const GroupTransientMessage.remindTooSoon(),
        ),
        // leave -> LEAVE_NOT_ALLOWED
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          busyAction: GroupBusyAction.leave,
        ),
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          transientMessage: const GroupTransientMessage.leaveNotAllowed(),
        ),
        // clearTransient
        GroupState.ready(group: _group(), me: _group().me(_hostId)),
        // close -> NOT_FOUND -> ended
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          busyAction: GroupBusyAction.close,
        ),
        const GroupState.ended(),
      ],
      verify: (_) => verifyNever(() => ratings.listPrompts()),
    );

    blocTest<GroupBloc, GroupState>(
      'remindPayment success emits reminderSent, and close success emits '
      'ended',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => Ok(_group()));
        when(() => repo.remindPayment(_groupId, userId: _joinerId))
            .thenAnswer((_) async => const Ok(null));
        when(() => repo.close(_groupId))
            .thenAnswer((_) async => const Ok(null));
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsHost);
        await pumpEventQueue();
        bloc.add(const GroupEvent.remindPayment(_joinerId));
        await pumpEventQueue();
        bloc.add(const GroupEvent.close());
      },
      expect: () => [
        const GroupState.loading(),
        GroupState.ready(group: _group(), me: _group().me(_hostId)),
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          busyAction: GroupBusyAction.remindPayment,
        ),
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          transientMessage: const GroupTransientMessage.reminderSent(),
        ),
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          busyAction: GroupBusyAction.close,
        ),
        const GroupState.ended(closeReason: GroupCloseReason.hostLeft),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'findMore gets location from LocationService and posts intent',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => Ok(_group()));
        when(() => locationService.currentFix()).thenAnswer(
          (_) async =>
              const LocationFixed(GeoPoint(lat: 28.6139, lng: 77.2090)),
        );
        when(
          () => repo.findMore(
            _groupId,
            lat: 28.6139,
            lng: 77.2090,
            landmark: 'Gate 2',
          ),
        ).thenAnswer((_) async => Ok(_dummyIntent()));
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsHost);
        await pumpEventQueue();
        bloc.add(const GroupEvent.findMore(landmark: 'Gate 2'));
      },
      expect: () => [
        const GroupState.loading(),
        GroupState.ready(group: _group(), me: _group().me(_hostId)),
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          busyAction: GroupBusyAction.findMore,
        ),
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          transientMessage: const GroupTransientMessage.findMorePosted(),
        ),
      ],
    );

    blocTest<GroupBloc, GroupState>(
      'findMore emits locationRequired when location permission is denied',
      build: () {
        when(() => repo.getGroup(_groupId))
            .thenAnswer((_) async => Ok(_group()));
        when(() => locationService.currentFix())
            .thenAnswer((_) async => const LocationDenied());
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(startAsHost);
        await pumpEventQueue();
        bloc.add(const GroupEvent.findMore());
      },
      expect: () => [
        const GroupState.loading(),
        GroupState.ready(group: _group(), me: _group().me(_hostId)),
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          busyAction: GroupBusyAction.findMore,
        ),
        GroupState.ready(
          group: _group(),
          me: _group().me(_hostId),
          transientMessage: const GroupTransientMessage.locationRequired(),
        ),
      ],
    );
  });
}
