import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart'
    hide IntentStatus, NearbyPerson;
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae/features/nearby/domain/nearby_repository.dart';
import 'package:nearbae/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockNearbyRepository extends Mock implements NearbyRepository;

class _MockIntentRepository extends Mock implements IntentRepository;

class _MockRealtimeClient extends Mock implements RealtimeClient;

const _myIntentId = '507f1f77bcf86cd799439011';
const _p1IntentId = '507f1f77bcf86cd799439021';
const _p2IntentId = '507f1f77bcf86cd799439022';
const _p3IntentId = '507f1f77bcf86cd799439023';

final _t1 = DateTime.utc(2026, 12, 14, 10);
final _t2 = DateTime.utc(2026, 12, 14, 10, 5);
final _expires = DateTime.utc(2026, 12, 14, 10, 30);

NearbyPerson _person({
  required String intentId,
  bool closesMyGap = true,
  int distanceM = 50,
  DateTime? createdAt,
  int cartValueInr = 120,
}) => NearbyPerson(
  kind: NearbyEntryKind.person,
  intentId: intentId,
  userId: 'user-$intentId',
  firstName: 'User',
  platform: DeliveryPlatform.blinkit,
  cartValueInr: cartValueInr,
  freeDeliveryGapInr: 40,
  closesMyGap: closesMyGap,
  distanceM: distanceM,
  ratingUp: 5,
  createdAt: createdAt ?? _t1,
  expiresAt: _expires,
);

LiveIntent _liveIntent(RadiusM radiusM) => LiveIntent(
  id: _myIntentId,
  platform: DeliveryPlatform.blinkit,
  cartValueInr: 120,
  freeDeliveryGapInr: 79,
  radiusM: radiusM,
  status: IntentStatus.active,
  renewCount: 0,
  expiresAt: _expires,
  createdAt: _t1,
);

api.NearbyPerson _apiPerson({
  required String intentId,
  bool closesMyGap = true,
  int distanceM = 25,
  int cartValueInr = 140,
  DateTime? postedAt,
}) => api.NearbyPerson(
  kind: api.NearbyPersonKind.person,
  intentId: api.ObjectId(intentId),
  user: const api.PublicUser(
    id: api.ObjectId('507f1f77bcf86cd799439088'),
    name: 'Neha',
    avatar: api.Avatar(type: api.AvatarType.initial, value: 'teal'),
    ratingUp: 10,
    ratingDown: 0,
    verifiedCircleName: null,
  ),
  platform: api.Platform.blinkit,
  cartValueInr: cartValueInr,
  freeDeliveryGapInr: 59,
  closesMyGap: closesMyGap,
  distanceM: distanceM,
  landmark: null,
  circleName: null,
  groupId: null,
  memberCount: null,
  memberFirstNames: const [],
  hasHost: false,
  postedAt: postedAt ?? _t2,
  expiresAt: _expires,
);

NearbyChangedEvent _nearbyEvent({
  required api.RtNearbyOp op,
  String? intentId,
  api.NearbyPerson? person,
}) => NearbyChangedEvent(
  eventId: 'evt-1',
  v: api.RtEnvelopeV.field1,
  sentAt: _t1,
  data: api.RtNearbyChanged(
    op: op,
    intentId: intentId != null ? api.ObjectId(intentId) : null,
    person: person,
  ),
);

void main() {
  late _MockNearbyRepository nearbyRepo;
  late _MockIntentRepository intentRepo;
  late _MockRealtimeClient realtimeClient;

  late StreamController<NearbyChangedEvent> nearbyChangedController;
  late StreamController<void> onConnectedController;
  late StreamController<RealtimeConnectionState> connectionStateController;

  setUpAll(() {
    registerFallbackValue(const GeoPoint(lat: 0, lng: 0));
    registerFallbackValue(RadiusM.m50);
  });

  setUp(() {
    nearbyRepo = _MockNearbyRepository();
    intentRepo = _MockIntentRepository();
    realtimeClient = _MockRealtimeClient();

    nearbyChangedController = StreamController<NearbyChangedEvent>.broadcast();
    onConnectedController = StreamController<void>.broadcast();
    connectionStateController =
        StreamController<RealtimeConnectionState>.broadcast();

    when(() => realtimeClient.currentState)
        .thenReturn(RealtimeConnectionState.connected);
    when(() => realtimeClient.nearbyChanged)
        .thenAnswer((_) => nearbyChangedController.stream);
    when(() => realtimeClient.onConnected)
        .thenAnswer((_) => onConnectedController.stream);
    when(() => realtimeClient.connectionState)
        .thenAnswer((_) => connectionStateController.stream);
  });

  tearDown(() async {
    await nearbyChangedController.close();
    await onConnectedController.close();
    await connectionStateController.close();
  });

  NearbyBloc buildBloc() => NearbyBloc(nearbyRepo, intentRepo, realtimeClient);

  group('NearbyBloc', () {
    test('initial state is initial', () {
      final bloc = buildBloc();
      addTearDown(bloc.close);
      expect(bloc.state, const NearbyState.initial());
    });

    test('preserves server order on fetch and sorts realtime by '
        'closesMyGap -> distanceM -> newest', () async {
      final serverFirst = _person(
        intentId: _p1IntentId,
        distanceM: 80,
        createdAt: _t2,
      );
      final serverSecond = _person(
        intentId: _p2IntentId,
        closesMyGap: false,
        distanceM: 10,
        createdAt: _t2,
      );

      when(
        () => nearbyRepo.list(
          radiusM: any(named: 'radiusM'),
          at: any(named: 'at'),
        ),
      ).thenAnswer((_) async => Ok([serverFirst, serverSecond]));

      final bloc = buildBloc();
      addTearDown(bloc.close);
      bloc.add(const NearbyEvent.started(intentId: _myIntentId));
      await Future<void>.delayed(Duration.zero);

      expect(
        bloc.state,
        NearbyState.loaded(
          people: [serverFirst, serverSecond],
          radiusM: RadiusM.m50,
        ),
      );

      // Realtime add inserts according to closesMyGap -> distanceM -> newest.
      nearbyChangedController.add(
        _nearbyEvent(
          op: api.RtNearbyOp.added,
          intentId: _p3IntentId,
          person: _apiPerson(intentId: _p3IntentId, distanceM: 30),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      final loaded = bloc.state as NearbyLoaded;
      expect(loaded.people.map((p) => p.intentId).toList(), [
        _p3IntentId,
        _p1IntentId,
        _p2IntentId,
      ]);
    });

    test(
      'auto-widens 50 -> 100 -> 200 -> 500 m every 20 s then nobodyNearby',
      () {
        fakeAsync((async) {
          when(
            () => nearbyRepo.list(
              radiusM: any(named: 'radiusM'),
              at: any(named: 'at'),
            ),
          ).thenAnswer((_) async => const Ok(<NearbyPerson>[]));
          when(() => intentRepo.setRadius(_myIntentId, RadiusM.m100))
              .thenAnswer((_) async => Ok(_liveIntent(RadiusM.m100)));
          when(() => intentRepo.setRadius(_myIntentId, RadiusM.m200))
              .thenAnswer((_) async => Ok(_liveIntent(RadiusM.m200)));
          when(() => intentRepo.setRadius(_myIntentId, RadiusM.m500))
              .thenAnswer((_) async => Ok(_liveIntent(RadiusM.m500)));

          final bloc = buildBloc()
            ..add(const NearbyEvent.started(intentId: _myIntentId));
          async.flushMicrotasks();
          expect(bloc.state, const NearbyState.scanning(radiusM: RadiusM.m50));

          async.elapse(const Duration(seconds: 20));
          expect(bloc.state, const NearbyState.scanning(radiusM: RadiusM.m100));
          verify(() => intentRepo.setRadius(_myIntentId, RadiusM.m100))
              .called(1);

          async.elapse(const Duration(seconds: 20));
          expect(bloc.state, const NearbyState.scanning(radiusM: RadiusM.m200));
          verify(() => intentRepo.setRadius(_myIntentId, RadiusM.m200))
              .called(1);

          async.elapse(const Duration(seconds: 20));
          expect(bloc.state, const NearbyState.nobodyNearby());
          verify(() => intentRepo.setRadius(_myIntentId, RadiusM.m500))
              .called(1);

          // No further widening after 500 m
          async.elapse(const Duration(seconds: 40));
          verifyNoMoreInteractions(intentRepo);

          unawaited(bloc.close());
        });
      },
    );

    test('publishes each widened intent so the live strip keeps the range', () {
      fakeAsync((async) {
        when(
          () => nearbyRepo.list(
            radiusM: any(named: 'radiusM'),
            at: any(named: 'at'),
          ),
        ).thenAnswer((_) async => const Ok(<NearbyPerson>[]));
        when(() => intentRepo.setRadius(_myIntentId, RadiusM.m100))
            .thenAnswer((_) async => Ok(_liveIntent(RadiusM.m100)));

        final bloc = buildBloc();
        final widened = <LiveIntent>[];
        final sub = bloc.intentWidened.listen(widened.add);
        bloc.add(const NearbyEvent.started(intentId: _myIntentId));
        async
          ..flushMicrotasks()
          ..elapse(const Duration(seconds: 20));

        expect(widened.map((i) => i.radiusM), [RadiusM.m100]);

        unawaited(sub.cancel());
        unawaited(bloc.close());
      });
    });

    test('retries widening on the next tick after a transient failure', () {
      fakeAsync((async) {
        when(
          () => nearbyRepo.list(
            radiusM: any(named: 'radiusM'),
            at: any(named: 'at'),
          ),
        ).thenAnswer((_) async => const Ok(<NearbyPerson>[]));
        var attempts = 0;
        when(() => intentRepo.setRadius(_myIntentId, RadiusM.m100)).thenAnswer(
          (_) async => (attempts++ == 0)
              ? const Err(NetworkFailure())
              : Ok(_liveIntent(RadiusM.m100)),
        );

        final bloc = buildBloc()
          ..add(const NearbyEvent.started(intentId: _myIntentId));
        async
          ..flushMicrotasks()
          ..elapse(const Duration(seconds: 20));
        expect(bloc.state, const NearbyState.offline());

        async.elapse(const Duration(seconds: 20));
        expect(bloc.state, const NearbyState.scanning(radiusM: RadiusM.m100));
        verify(() => intentRepo.setRadius(_myIntentId, RadiusM.m100)).called(2);

        unawaited(bloc.close());
      });
    });

    test('stops widening once someone appears and never shrinks', () {
      fakeAsync((async) {
        var calls = 0;
        when(
          () => nearbyRepo.list(
            radiusM: any(named: 'radiusM'),
            at: any(named: 'at'),
          ),
        ).thenAnswer((_) async {
          calls++;
          if (calls == 1) return const Ok(<NearbyPerson>[]);
          return Ok([_person(intentId: _p1IntentId)]);
        });
        when(() => intentRepo.setRadius(_myIntentId, RadiusM.m100))
            .thenAnswer((_) async => Ok(_liveIntent(RadiusM.m100)));

        final bloc = buildBloc()
          ..add(const NearbyEvent.started(intentId: _myIntentId));
        async.flushMicrotasks();
        expect(bloc.state, const NearbyState.scanning(radiusM: RadiusM.m50));

        async.elapse(const Duration(seconds: 20));
        expect(
          bloc.state,
          NearbyState.loaded(
            people: [_person(intentId: _p1IntentId)],
            radiusM: RadiusM.m100,
          ),
        );

        // No further widening once non-empty
        async.elapse(const Duration(seconds: 60));
        verify(() => intentRepo.setRadius(_myIntentId, RadiusM.m100)).called(1);
        verifyNever(() => intentRepo.setRadius(_myIntentId, RadiusM.m200));

        unawaited(bloc.close());
      });
    });

    test('polls every 15 s while disconnected and stops when connected', () {
      fakeAsync((async) {
        when(() => realtimeClient.currentState)
            .thenReturn(RealtimeConnectionState.disconnected);
        when(
          () => nearbyRepo.list(
            radiusM: any(named: 'radiusM'),
            at: any(named: 'at'),
          ),
        ).thenAnswer((_) async => Ok([_person(intentId: _p1IntentId)]));

        final bloc = buildBloc()
          ..add(const NearbyEvent.started(intentId: _myIntentId));
        async.flushMicrotasks();
        verify(
          () => nearbyRepo.list(
            radiusM: any(named: 'radiusM'),
            at: any(named: 'at'),
          ),
        ).called(1);

        async.elapse(const Duration(seconds: 15));
        verify(
          () => nearbyRepo.list(
            radiusM: any(named: 'radiusM'),
            at: any(named: 'at'),
          ),
        ).called(1);

        // Socket connects -> polling stops
        connectionStateController.add(RealtimeConnectionState.connected);
        async
          ..flushMicrotasks()
          ..elapse(const Duration(seconds: 45));
        verifyNever(
          () => nearbyRepo.list(
            radiusM: any(named: 'radiusM'),
            at: any(named: 'at'),
          ),
        );

        // Socket disconnects -> polling resumes
        connectionStateController.add(RealtimeConnectionState.disconnected);
        async
          ..flushMicrotasks()
          ..elapse(const Duration(seconds: 15));
        verify(
          () => nearbyRepo.list(
            radiusM: any(named: 'radiusM'),
            at: any(named: 'at'),
          ),
        ).called(1);

        unawaited(bloc.close());
      });
    });

    test(
      'handles nearbyChanged added, updated, removed, resync and onConnected',
      () {
        fakeAsync((async) {
          when(
            () => nearbyRepo.list(
              radiusM: any(named: 'radiusM'),
              at: any(named: 'at'),
            ),
          ).thenAnswer((_) async => const Ok(<NearbyPerson>[]));

          final bloc = buildBloc()
            ..add(const NearbyEvent.started(intentId: _myIntentId));
          async.flushMicrotasks();
          expect(bloc.state, const NearbyState.scanning(radiusM: RadiusM.m50));

          // added -> stops widening and emits loaded
          nearbyChangedController.add(
            _nearbyEvent(
              op: api.RtNearbyOp.added,
              intentId: _p1IntentId,
              person: _apiPerson(intentId: _p1IntentId),
            ),
          );
          async.flushMicrotasks();
          final loaded1 = bloc.state as NearbyLoaded;
          expect(loaded1.people.length, 1);
          expect(loaded1.people.first.cartValueInr, 140);

          // updated -> updates item in place
          nearbyChangedController.add(
            _nearbyEvent(
              op: api.RtNearbyOp.updated,
              intentId: _p1IntentId,
              person: _apiPerson(intentId: _p1IntentId, cartValueInr: 200),
            ),
          );
          async.flushMicrotasks();
          final loaded2 = bloc.state as NearbyLoaded;
          expect(loaded2.people.length, 1);
          expect(loaded2.people.first.cartValueInr, 200);

          // removed -> back to scanning at current radius (never shrinks)
          nearbyChangedController.add(
            _nearbyEvent(op: api.RtNearbyOp.removed, intentId: _p1IntentId),
          );
          async.flushMicrotasks();
          expect(bloc.state, const NearbyState.scanning(radiusM: RadiusM.m50));

          // resync -> refetches
          nearbyChangedController.add(_nearbyEvent(op: api.RtNearbyOp.resync));
          async.flushMicrotasks();

          // onConnected -> refetches
          onConnectedController.add(null);
          async.flushMicrotasks();

          // 1 initial + 1 resync + 1 onConnected = 3
          verify(
            () => nearbyRepo.list(
              radiusM: any(named: 'radiusM'),
              at: any(named: 'at'),
            ),
          ).called(3);

          unawaited(bloc.close());
        });
      },
    );

    test(
      'maps INTENT_REQUIRED, blocked codes, offline, serverWaking',
      () async {
        Future<NearbyState> startWithError(AppFailure failure) async {
          when(
            () => nearbyRepo.list(
              radiusM: any(named: 'radiusM'),
              at: any(named: 'at'),
            ),
          ).thenAnswer((_) async => Err(failure));
          final bloc = buildBloc();
          addTearDown(bloc.close);
          bloc.add(const NearbyEvent.started(intentId: _myIntentId));
          await Future<void>.delayed(Duration.zero);
          return bloc.state;
        }

        expect(
          await startWithError(
            const ApiFailure(statusCode: 409, code: 'INTENT_REQUIRED'),
          ),
          const NearbyState.intentRequired(),
        );
        expect(
          await startWithError(
            const ApiFailure(statusCode: 409, code: 'INTENT_NOT_ACTIVE'),
          ),
          const NearbyState.blocked(NearbyBlockedReason.intentNotActive),
        );
        expect(
          await startWithError(
            const ApiFailure(statusCode: 409, code: 'ALREADY_IN_GROUP'),
          ),
          const NearbyState.blocked(NearbyBlockedReason.alreadyInGroup),
        );
        expect(
          await startWithError(
            const ApiFailure(
              statusCode: 403,
              code: 'LEGAL_ACCEPTANCE_REQUIRED',
            ),
          ),
          const NearbyState.blocked(
            NearbyBlockedReason.legalAcceptanceRequired,
          ),
        );
        expect(
          await startWithError(
            const ApiFailure(statusCode: 403, code: 'ONBOARDING_INCOMPLETE'),
          ),
          const NearbyState.blocked(NearbyBlockedReason.onboardingIncomplete),
        );
        expect(
          await startWithError(const NetworkFailure()),
          const NearbyState.offline(),
        );
        expect(
          await startWithError(const ServerUnavailableFailure()),
          const NearbyState.serverWaking(),
        );
      },
    );

    test('close() cancels widen timer, poll timer, and subscriptions', () {
      fakeAsync((async) {
        var oneShotCancelled = false;
        var periodicCancelled = false;

        when(() => realtimeClient.currentState)
            .thenReturn(RealtimeConnectionState.disconnected);
        when(
          () => nearbyRepo.list(
            radiusM: any(named: 'radiusM'),
            at: any(named: 'at'),
          ),
        ).thenAnswer((_) async => const Ok(<NearbyPerson>[]));

        final bloc = NearbyBloc.forTesting(
          nearbyRepo,
          intentRepo,
          realtimeClient,
          oneShotTimer: (duration, callback) =>
              _TrackingTimer(Timer(duration, callback), () {
                oneShotCancelled = true;
              }),
          periodicTimer: (period, callback) =>
              _TrackingTimer(Timer.periodic(period, callback), () {
                periodicCancelled = true;
              }),
        )..add(const NearbyEvent.started(intentId: _myIntentId));
        async.flushMicrotasks();

        expect(nearbyChangedController.hasListener, isTrue);
        expect(onConnectedController.hasListener, isTrue);
        expect(connectionStateController.hasListener, isTrue);

        unawaited(bloc.close());
        async.flushMicrotasks();

        expect(oneShotCancelled, isTrue);
        expect(periodicCancelled, isTrue);
        expect(nearbyChangedController.hasListener, isFalse);
        expect(onConnectedController.hasListener, isFalse);
        expect(connectionStateController.hasListener, isFalse);
      });
    });

    test('handles setRadius failure during widen and generic ApiFailure', () {
      fakeAsync((async) {
        when(
          () => nearbyRepo.list(
            radiusM: any(named: 'radiusM'),
            at: any(named: 'at'),
          ),
        ).thenAnswer((_) async => const Ok(<NearbyPerson>[]));
        when(() => intentRepo.setRadius(_myIntentId, RadiusM.m100))
            .thenAnswer((_) async => const Err(NetworkFailure()));

        final bloc = buildBloc()
          ..add(const NearbyEvent.started(intentId: _myIntentId));
        async.flushMicrotasks();
        expect(bloc.state, const NearbyState.scanning(radiusM: RadiusM.m50));

        async.elapse(const Duration(seconds: 20));
        expect(bloc.state, const NearbyState.offline());

        unawaited(bloc.close());
      });
    });

    test('maps generic ApiFailure to failure state', () async {
      when(
        () => nearbyRepo.list(
          radiusM: any(named: 'radiusM'),
          at: any(named: 'at'),
        ),
      ).thenAnswer(
        (_) async => const Err(ApiFailure(statusCode: 500, code: 'INTERNAL')),
      );

      final bloc = buildBloc()
        ..add(const NearbyEvent.started(intentId: _myIntentId));
      addTearDown(bloc.close);
      await Future<void>.delayed(Duration.zero);

      expect(
        bloc.state,
        const NearbyState.failure(
          ApiFailure(statusCode: 500, code: 'INTERNAL'),
        ),
      );
    });
  });
}

final class _TrackingTimer implements Timer {
  new(this._inner, this._onCancel);

  final Timer _inner;
  final void Function() _onCancel;

  @override
  void cancel() {
    _onCancel();
    _inner.cancel();
  }

  @override
  bool get isActive => _inner.isActive;

  @override
  int get tick => _inner.tick;
}
