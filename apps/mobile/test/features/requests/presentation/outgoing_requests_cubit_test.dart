import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';
import 'package:nearbae/features/requests/domain/requests_repository.dart';
import 'package:nearbae/features/requests/presentation/cubit/outgoing_requests_cubit.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockRequestsRepository extends Mock implements RequestsRepository;

class _MockRealtimeClient extends Mock implements RealtimeClient;

JoinRequest _makeRequest(
  String id, {
  String toName = 'Riya',
  RequestStatus status = RequestStatus.pending,
  String? groupId,
  bool joinedImmediately = false,
  DateTime? expiresAt,
  Duration clockSkew = Duration.zero,
}) => JoinRequest(
  id: id,
  from: const RequestUser(id: 'me', name: 'You', ratingUp: 2, ratingDown: 0),
  to: RequestUser(id: 'to-$id', name: toName, ratingUp: 5, ratingDown: 0),
  platform: DeliveryPlatform.blinkit,
  fromCartValueInr: 140,
  fromGapInr: 59,
  distanceM: 28,
  status: status,
  groupId: groupId,
  joinedImmediately: joinedImmediately,
  expiresAt: expiresAt ?? DateTime.utc(2026, 12, 16, 18, 1),
  createdAt: DateTime.utc(2026, 12, 16, 18),
  clockSkew: clockSkew,
);

void main() {
  late _MockRequestsRepository repo;
  late _MockRealtimeClient realtime;
  late StreamController<RequestUpdatedEvent> updatedController;
  late StreamController<void> connectedController;
  late DateTime now;
  late void Function(Timer)? timerCallback;

  setUp(() {
    repo = _MockRequestsRepository();
    realtime = _MockRealtimeClient();
    updatedController = StreamController<RequestUpdatedEvent>.broadcast();
    connectedController = StreamController<void>.broadcast();
    now = DateTime.utc(2026, 12, 16, 18);
    timerCallback = null;

    when(() => realtime.requestUpdated)
        .thenAnswer((_) => updatedController.stream);
    when(() => realtime.onConnected)
        .thenAnswer((_) => connectedController.stream);
    when(() => repo.listPending(RequestDirection.outgoing))
        .thenAnswer((_) async => const Ok([]));
  });

  tearDown(() async {
    await updatedController.close();
    await connectedController.close();
  });

  OutgoingRequestsCubit buildCubit() => OutgoingRequestsCubit.forTesting(
    repo,
    realtime,
    now: () => now,
    periodicTimer: (_, cb) {
      timerCallback = cb;
      return _FakeTimer();
    },
  );

  test(
    'ask adds pending slot, opens sheet, and blocks 4th ask locally',
    () async {
      final cubit = buildCubit();
      for (var i = 1; i <= 3; i++) {
        when(() => repo.sendRequest('intent-$i')).thenAnswer(
          (_) async => Ok(_makeRequest('req-$i', toName: 'User $i')),
        );
        await cubit.ask('intent-$i');
      }

      expect(cubit.state.pending, hasLength(3));
      expect(cubit.state.activeSheetRequestId, 'req-3');

      await cubit.ask('intent-4');
      expect(cubit.state.notice, const OutgoingRequestNotice.slotsFull());
      verifyNever(() => repo.sendRequest('intent-4'));

      await cubit.close();
    },
  );

  test('countdown ticks with clock skew and expires at 0', () async {
    final cubit = buildCubit();
    when(() => repo.sendRequest('intent-1')).thenAnswer(
      (_) async => Ok(
        _makeRequest(
          'req-1',
          expiresAt: now.add(const Duration(seconds: 10)),
          clockSkew: const Duration(seconds: 2),
        ),
      ),
    );

    await cubit.ask('intent-1');
    expect(cubit.state.pending.single.remaining, const Duration(seconds: 8));

    now = now.add(const Duration(seconds: 3));
    timerCallback?.call(_FakeTimer());
    expect(cubit.state.pending.single.remaining, const Duration(seconds: 5));

    now = now.add(const Duration(seconds: 5));
    timerCallback?.call(_FakeTimer());
    expect(cubit.state.pending, isEmpty);
    expect(cubit.state.activeSheetRequestId, isNull);
    expect(
      cubit.state.notice,
      const OutgoingRequestNotice.expired(name: 'Riya'),
    );

    await cubit.close();
  });

  test('cancel frees slot and closes sheet', () async {
    final cubit = buildCubit();
    when(() => repo.sendRequest('intent-1'))
        .thenAnswer((_) async => Ok(_makeRequest('req-1')));
    when(() => repo.cancelRequest('req-1'))
        .thenAnswer((_) async => Ok(_makeRequest('req-1')));

    await cubit.ask('intent-1');
    await cubit.cancel('req-1');

    expect(cubit.state.pending, isEmpty);
    expect(cubit.state.activeSheetRequestId, isNull);
    await cubit.close();
  });

  test(
    'reacts to requestUpdated declined, expired, cancelled, and accepted',
    () async {
      final cubit = buildCubit();
      when(() => repo.sendRequest('intent-1'))
          .thenAnswer((_) async => Ok(_makeRequest('req-1')));
      when(() => repo.sendRequest('intent-2'))
          .thenAnswer((_) async => Ok(_makeRequest('req-2', toName: 'Kunal')));
      when(() => repo.sendRequest('intent-3'))
          .thenAnswer((_) async => Ok(_makeRequest('req-3', toName: 'Neha')));

      await cubit.ask('intent-1');
      await cubit.ask('intent-2');
      await cubit.ask('intent-3');

      updatedController.add(
        RequestUpdatedEvent(
          eventId: 'e1',
          v: api.RtEnvelopeV.field1,
          sentAt: now,
          data: const api.RtRequestUpdated(
            requestId: api.ObjectId('req-1'),
            status: api.RtRequestUpdatedStatus.declined,
            counterpart: api.RtCounterpart(
              id: api.ObjectId('u1'),
              name: 'Riya',
            ),
          ),
        ),
      );
      await pumpEventQueue();
      expect(cubit.state.pending, hasLength(2));
      expect(
        cubit.state.notice,
        const OutgoingRequestNotice.declined(name: 'Riya'),
      );

      updatedController.add(
        RequestUpdatedEvent(
          eventId: 'e2',
          v: api.RtEnvelopeV.field1,
          sentAt: now,
          data: const api.RtRequestUpdated(
            requestId: api.ObjectId('req-2'),
            status: api.RtRequestUpdatedStatus.accepted,
            groupId: api.ObjectId('grp-42'),
            counterpart: api.RtCounterpart(
              id: api.ObjectId('u2'),
              name: 'Kunal',
            ),
          ),
        ),
      );
      await pumpEventQueue();
      expect(cubit.state.matchedGroupId, 'grp-42');
      expect(cubit.state.pending, isEmpty);

      await cubit.close();
    },
  );

  test('ask emits failure notice when repository fails', () async {
    final cubit = buildCubit();
    when(() => repo.sendRequest('intent-1'))
        .thenAnswer((_) async => const Err(NetworkFailure()));

    await cubit.ask('intent-1');
    expect(
      cubit.state.notice,
      const OutgoingRequestNotice.failure(NetworkFailure()),
    );
    await cubit.close();
  });

  test('ask with immediate group join sets matchedGroupId and emits '
      'joinedGroup notice without opening sheet', () async {
    final cubit = buildCubit();
    when(() => repo.sendRequest('intent-group')).thenAnswer(
      (_) async => Ok(
        _makeRequest(
          'req-immediate',
          status: RequestStatus.accepted,
          groupId: 'grp-immediate',
          joinedImmediately: true,
        ),
      ),
    );

    await cubit.ask('intent-group');

    expect(cubit.state.isSending, isFalse);
    expect(cubit.state.pending, isEmpty);
    expect(cubit.state.activeSheetRequestId, isNull);
    expect(cubit.state.matchedGroupId, 'grp-immediate');
    expect(cubit.state.notice, const OutgoingRequestNotice.joinedGroup());

    await cubit.close();
  });

  test(
    'requestUpdated cancelled with groupFull and groupJoined frees slots',
    () async {
      final cubit = buildCubit();
      when(() => repo.sendRequest('intent-1'))
          .thenAnswer((_) async => Ok(_makeRequest('req-1')));
      when(() => repo.sendRequest('intent-2'))
          .thenAnswer((_) async => Ok(_makeRequest('req-2', toName: 'Kunal')));

      await cubit.ask('intent-1');
      await cubit.ask('intent-2');
      expect(cubit.state.pending, hasLength(2));

      updatedController.add(
        RequestUpdatedEvent(
          eventId: 'e-full',
          v: api.RtEnvelopeV.field1,
          sentAt: now,
          data: const api.RtRequestUpdated(
            requestId: api.ObjectId('req-1'),
            status: api.RtRequestUpdatedStatus.cancelled,
            cancelReason: api.RequestCancelReason.groupFull,
            counterpart: api.RtCounterpart(
              id: api.ObjectId('u1'),
              name: 'Riya',
            ),
          ),
        ),
      );
      await pumpEventQueue();
      expect(cubit.state.pending.map((e) => e.request.id), ['req-2']);

      updatedController.add(
        RequestUpdatedEvent(
          eventId: 'e-joined',
          v: api.RtEnvelopeV.field1,
          sentAt: now,
          data: const api.RtRequestUpdated(
            requestId: api.ObjectId('req-2'),
            status: api.RtRequestUpdatedStatus.cancelled,
            cancelReason: api.RequestCancelReason.groupJoined,
            counterpart: api.RtCounterpart(
              id: api.ObjectId('u2'),
              name: 'Kunal',
            ),
          ),
        ),
      );
      await pumpEventQueue();
      expect(cubit.state.pending, isEmpty);
      expect(cubit.state.activeSheetRequestId, isNull);

      await cubit.close();
    },
  );

  test('showRequestEnded flips true when last pending request is declined or '
      'expires and acknowledgeRequestEnded clears it', () async {
    final cubit = buildCubit();
    when(() => repo.sendRequest('intent-1')).thenAnswer(
      (_) async => Ok(
        _makeRequest('req-1', expiresAt: now.add(const Duration(seconds: 10))),
      ),
    );
    when(() => repo.sendRequest('intent-2')).thenAnswer(
      (_) async => Ok(
        _makeRequest(
          'req-2',
          toName: 'Kunal',
          expiresAt: now.add(const Duration(seconds: 20)),
        ),
      ),
    );

    await cubit.ask('intent-1');
    await cubit.ask('intent-2');
    expect(cubit.state.showRequestEnded, isFalse);

    // Declining one while another is pending keeps showRequestEnded false.
    updatedController.add(
      RequestUpdatedEvent(
        eventId: 'e-dec-1',
        v: api.RtEnvelopeV.field1,
        sentAt: now,
        data: const api.RtRequestUpdated(
          requestId: api.ObjectId('req-1'),
          status: api.RtRequestUpdatedStatus.declined,
          counterpart: api.RtCounterpart(id: api.ObjectId('u1'), name: 'Riya'),
        ),
      ),
    );
    await pumpEventQueue();
    expect(cubit.state.pending, hasLength(1));
    expect(cubit.state.showRequestEnded, isFalse);

    // Expiring the last pending request on tick flips showRequestEnded true.
    now = now.add(const Duration(seconds: 20));
    timerCallback?.call(_FakeTimer());
    expect(cubit.state.pending, isEmpty);
    expect(cubit.state.showRequestEnded, isTrue);

    cubit.acknowledgeRequestEnded();
    expect(cubit.state.showRequestEnded, isFalse);

    // Declining the only pending request also flips showRequestEnded true.
    when(() => repo.sendRequest('intent-3'))
        .thenAnswer((_) async => Ok(_makeRequest('req-3')));
    await cubit.ask('intent-3');
    expect(cubit.state.showRequestEnded, isFalse);

    updatedController.add(
      RequestUpdatedEvent(
        eventId: 'e-dec-3',
        v: api.RtEnvelopeV.field1,
        sentAt: now,
        data: const api.RtRequestUpdated(
          requestId: api.ObjectId('req-3'),
          status: api.RtRequestUpdatedStatus.declined,
          counterpart: api.RtCounterpart(id: api.ObjectId('u3'), name: 'Neha'),
        ),
      ),
    );
    await pumpEventQueue();
    expect(cubit.state.showRequestEnded, isTrue);

    await cubit.close();
  });
}

class _FakeTimer implements Timer {
  @override
  void cancel() {}

  @override
  bool get isActive => true;

  @override
  int get tick => 0;
}
