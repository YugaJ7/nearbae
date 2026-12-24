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
import 'package:nearbae/features/requests/presentation/cubit/incoming_request_cubit.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockRequestsRepository extends Mock implements RequestsRepository;

class _MockRealtimeClient extends Mock implements RealtimeClient;

JoinRequest _makeIncoming({
  RequestStatus status = RequestStatus.pending,
  DateTime? expiresAt,
  Duration clockSkew = Duration.zero,
  String? groupId,
}) => JoinRequest(
  id: 'req-1',
  from: const RequestUser(
    id: 'u1',
    name: 'Aman',
    ratingUp: 4,
    ratingDown: 0,
    verifiedCircleName: 'Hostel C',
  ),
  to: const RequestUser(id: 'me', name: 'Riya', ratingUp: 8, ratingDown: 0),
  platform: DeliveryPlatform.blinkit,
  fromCartValueInr: 140,
  fromGapInr: 59,
  distanceM: 28,
  status: status,
  expiresAt: expiresAt ?? DateTime.utc(2026, 12, 16, 18, 1),
  createdAt: DateTime.utc(2026, 12, 16, 18),
  clockSkew: clockSkew,
  groupId: groupId,
);

void main() {
  late _MockRequestsRepository repo;
  late _MockRealtimeClient realtime;
  late StreamController<RequestUpdatedEvent> updatedController;
  late DateTime now;
  late void Function(Timer)? timerCallback;

  setUp(() {
    repo = _MockRequestsRepository();
    realtime = _MockRealtimeClient();
    updatedController = StreamController<RequestUpdatedEvent>.broadcast();
    now = DateTime.utc(2026, 12, 16, 18);
    timerCallback = null;

    when(() => realtime.requestUpdated)
        .thenAnswer((_) => updatedController.stream);
  });

  tearDown(() async {
    await updatedController.close();
  });

  IncomingRequestCubit buildCubit() => IncomingRequestCubit.forTesting(
    repo,
    realtime,
    now: () => now,
    periodicTimer: (_, cb) {
      timerCallback = cb;
      return _FakeTimer();
    },
  );

  test('load emits loaded with countdown and expires at 0', () async {
    final cubit = buildCubit();
    when(() => repo.getRequest('req-1')).thenAnswer(
      (_) async =>
          Ok(_makeIncoming(expiresAt: now.add(const Duration(seconds: 30)))),
    );

    await cubit.load('req-1');
    expect(cubit.state, isA<IncomingRequestLoaded>());
    expect(
      (cubit.state as IncomingRequestLoaded).remaining,
      const Duration(seconds: 30),
    );

    now = now.add(const Duration(seconds: 30));
    timerCallback?.call(_FakeTimer());
    expect(cubit.state, const IncomingRequestState.expired());

    await cubit.close();
  });

  test('accept transitions to accepted(groupId)', () async {
    final cubit = buildCubit();
    final req = _makeIncoming(expiresAt: now.add(const Duration(seconds: 40)));
    when(() => repo.getRequest('req-1')).thenAnswer((_) async => Ok(req));
    when(() => repo.acceptRequest('req-1')).thenAnswer(
      (_) async => Ok(RequestAcceptance(request: req, groupId: 'grp-99')),
    );

    await cubit.load('req-1');
    await cubit.accept();

    expect(cubit.state, const IncomingRequestState.accepted(groupId: 'grp-99'));
    await cubit.close();
  });

  test('a request accepted earlier is not a new match', () async {
    final cubit = buildCubit();
    when(() => repo.getRequest('req-1')).thenAnswer(
      (_) async =>
          Ok(_makeIncoming(status: RequestStatus.accepted, groupId: 'grp-99')),
    );

    await cubit.load('req-1');

    expect(
      cubit.state,
      const IncomingRequestState.accepted(groupId: 'grp-99', isNew: false),
    );
    await cubit.close();
  });

  test('a deleted request opens as expired()', () async {
    final cubit = buildCubit();
    when(() => repo.getRequest('req-1')).thenAnswer(
      (_) async => const Err(ApiFailure(statusCode: 404, code: 'NOT_FOUND')),
    );

    await cubit.load('req-1');

    expect(cubit.state, const IncomingRequestState.expired());
    await cubit.close();
  });

  test('decline transitions to declined()', () async {
    final cubit = buildCubit();
    final req = _makeIncoming(expiresAt: now.add(const Duration(seconds: 40)));
    when(() => repo.getRequest('req-1')).thenAnswer((_) async => Ok(req));
    when(() => repo.declineRequest('req-1')).thenAnswer((_) async => Ok(req));

    await cubit.load('req-1');
    await cubit.decline();

    expect(cubit.state, const IncomingRequestState.declined());
    await cubit.close();
  });

  test('accept maps REQUEST_EXPIRED to expired()', () async {
    final cubit = buildCubit();
    final req = _makeIncoming(expiresAt: now.add(const Duration(seconds: 40)));
    when(() => repo.getRequest('req-1')).thenAnswer((_) async => Ok(req));
    when(() => repo.acceptRequest('req-1')).thenAnswer(
      (_) async =>
          const Err(ApiFailure(statusCode: 409, code: 'REQUEST_EXPIRED')),
    );

    await cubit.load('req-1');
    await cubit.accept();

    expect(cubit.state, const IncomingRequestState.expired());
    await cubit.close();
  });

  test('requestUpdated cancelled closes incoming request as expired', () async {
    final cubit = buildCubit();
    final req = _makeIncoming(expiresAt: now.add(const Duration(seconds: 40)));
    when(() => repo.getRequest('req-1')).thenAnswer((_) async => Ok(req));

    await cubit.load('req-1');
    updatedController.add(
      RequestUpdatedEvent(
        eventId: 'e1',
        v: api.RtEnvelopeV.field1,
        sentAt: now,
        data: const api.RtRequestUpdated(
          requestId: api.ObjectId('req-1'),
          status: api.RtRequestUpdatedStatus.cancelled,
          counterpart: api.RtCounterpart(id: api.ObjectId('u1'), name: 'Aman'),
        ),
      ),
    );
    await pumpEventQueue();

    expect(cubit.state, const IncomingRequestState.expired());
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
