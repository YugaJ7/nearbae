import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart' hide IntentStatus;
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockIntentRepository extends Mock implements IntentRepository;

class _MockRealtimeClient extends Mock implements RealtimeClient;

const _intentId = '507f1f77bcf86cd799439011';
const _otherIntentId = '507f1f77bcf86cd799439099';
const _groupId = '507f1f77bcf86cd799439022';

final _baseNow = DateTime.utc(2026, 12, 14, 10);

LiveIntent _makeIntent({
  DateTime? expiresAt,
  IntentStatus status = IntentStatus.active,
  int renewCount = 0,
}) => LiveIntent(
  id: _intentId,
  mode: IntentMode.needItem,
  platform: DeliveryPlatform.blinkit,
  itemName: 'Amul milk 500 ml',
  amountInr: 34,
  radiusM: RadiusM.m50,
  status: status,
  renewCount: renewCount,
  expiresAt: expiresAt ?? _baseNow.add(const Duration(seconds: 5)),
  createdAt: _baseNow,
);

IntentUpdatedEvent _intentUpdatedEvent({
  required api.RtIntentUpdatedOp op,
  String intentId = _intentId,
  api.IntentStatus status = api.IntentStatus.active,
  DateTime? expiresAt,
  int? minutesLeft,
  String? groupId,
}) => IntentUpdatedEvent(
  eventId: 'evt-1',
  v: api.RtEnvelopeV.field1,
  sentAt: _baseNow,
  data: api.RtIntentUpdated(
    op: op,
    intentId: api.ObjectId(intentId),
    status: status,
    expiresAt: expiresAt ?? _baseNow.add(const Duration(minutes: 30)),
    minutesLeft: minutesLeft,
    groupId: groupId != null ? api.ObjectId(groupId) : null,
  ),
);

void main() {
  late _MockIntentRepository intentRepo;
  late _MockRealtimeClient realtimeClient;
  late StreamController<IntentUpdatedEvent> intentUpdatedController;

  setUp(() {
    intentRepo = _MockIntentRepository();
    realtimeClient = _MockRealtimeClient();
    intentUpdatedController = StreamController<IntentUpdatedEvent>.broadcast();

    when(() => realtimeClient.intentUpdated)
        .thenAnswer((_) => intentUpdatedController.stream);
  });

  tearDown(() async {
    await intentUpdatedController.close();
  });

  LiveIntentCubit buildCubit({DateTime Function()? now}) =>
      LiveIntentCubit.forTesting(
        intentRepo,
        realtimeClient,
        now: now ?? () => _baseNow,
      );

  group('LiveIntentCubit', () {
    test('initial state is initial', () {
      final cubit = buildCubit();
      addTearDown(cubit.close);
      expect(cubit.state, const LiveIntentState.initial());
    });

    blocTest<LiveIntentCubit, LiveIntentState>(
      'load emits none when current() returns null',
      setUp: () {
        when(() => intentRepo.current())
            .thenAnswer((_) async => const Ok(null));
      },
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        const LiveIntentState.loading(),
        const LiveIntentState.none(),
      ],
    );

    test(
      'ticks every 1 s from expiresAt and transitions to ended(expired)',
      () {
        fakeAsync((async) {
          var currentNow = _baseNow;
          final intent = _makeIntent(
            expiresAt: _baseNow.add(const Duration(seconds: 3)),
          );
          when(() => intentRepo.current()).thenAnswer((_) async => Ok(intent));

          final cubit = buildCubit(now: () => currentNow);
          unawaited(cubit.load());
          async.flushMicrotasks();

          expect(
            cubit.state,
            LiveIntentState.active(
              intent: intent,
              timeLeft: const Duration(seconds: 3),
            ),
          );

          currentNow = currentNow.add(const Duration(seconds: 1));
          async.elapse(const Duration(seconds: 1));
          expect(
            cubit.state,
            LiveIntentState.active(
              intent: intent,
              timeLeft: const Duration(seconds: 2),
            ),
          );

          currentNow = currentNow.add(const Duration(seconds: 1));
          async.elapse(const Duration(seconds: 1));
          expect(
            cubit.state,
            LiveIntentState.active(
              intent: intent,
              timeLeft: const Duration(seconds: 1),
            ),
          );

          currentNow = currentNow.add(const Duration(seconds: 1));
          async.elapse(const Duration(seconds: 1));
          expect(
            cubit.state,
            LiveIntentState.ended(
              reason: LiveIntentEndReason.expired,
              intent: intent,
            ),
          );

          unawaited(cubit.close());
        });
      },
    );

    test('reacts to intentUpdated events (expiring, renewed, matched)', () {
      fakeAsync((async) {
        final intent = _makeIntent(
          expiresAt: _baseNow.add(const Duration(minutes: 10)),
        );
        when(() => intentRepo.current()).thenAnswer((_) async => Ok(intent));

        final cubit = buildCubit();
        unawaited(cubit.load());
        async.flushMicrotasks();

        // Ignores unrelated intentId
        intentUpdatedController.add(
          _intentUpdatedEvent(
            op: api.RtIntentUpdatedOp.cancelled,
            intentId: _otherIntentId,
            status: api.IntentStatus.cancelled,
          ),
        );
        async.flushMicrotasks();
        expect(cubit.state, isA<LiveIntentActive>());

        // Expiring warning
        intentUpdatedController.add(
          _intentUpdatedEvent(
            op: api.RtIntentUpdatedOp.expiring,
            expiresAt: intent.expiresAt,
            minutesLeft: 5,
          ),
        );
        async.flushMicrotasks();
        expect((cubit.state as LiveIntentActive).expiringMinutesLeft, 5);

        // Renewed
        final renewedExpiry = _baseNow.add(const Duration(minutes: 40));
        intentUpdatedController.add(
          _intentUpdatedEvent(
            op: api.RtIntentUpdatedOp.renewed,
            expiresAt: renewedExpiry,
          ),
        );
        async.flushMicrotasks();
        final afterRenew = cubit.state as LiveIntentActive;
        expect(afterRenew.expiringMinutesLeft, isNull);
        expect(afterRenew.intent.expiresAt, renewedExpiry);
        expect(afterRenew.timeLeft, const Duration(minutes: 40));

        // Matched
        intentUpdatedController.add(
          _intentUpdatedEvent(
            op: api.RtIntentUpdatedOp.matched,
            status: api.IntentStatus.matched,
            groupId: _groupId,
          ),
        );
        async.flushMicrotasks();
        expect(
          cubit.state,
          LiveIntentState.ended(
            reason: LiveIntentEndReason.matched,
            intent: afterRenew.intent,
            groupId: _groupId,
          ),
        );

        unawaited(cubit.close());
      });
    });

    test('reacts to intentUpdated expired and cancelled', () async {
      final intent = _makeIntent(
        expiresAt: _baseNow.add(const Duration(minutes: 10)),
      );
      final cubit1 = buildCubit()..setIntent(intent);
      intentUpdatedController.add(
        _intentUpdatedEvent(
          op: api.RtIntentUpdatedOp.expired,
          status: api.IntentStatus.expired,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(
        cubit1.state,
        LiveIntentState.ended(
          reason: LiveIntentEndReason.expired,
          intent: intent,
        ),
      );
      await cubit1.close();

      final cubit2 = buildCubit()..setIntent(intent);
      intentUpdatedController.add(
        _intentUpdatedEvent(
          op: api.RtIntentUpdatedOp.cancelled,
          status: api.IntentStatus.cancelled,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(
        cubit2.state,
        LiveIntentState.ended(
          reason: LiveIntentEndReason.cancelled,
          intent: intent,
        ),
      );
      await cubit2.close();
    });

    test('stop() cancels intent and drops concurrent calls', () async {
      final intent = _makeIntent();
      final stopCompleter = Completer<Result<void, AppFailure>>();
      when(() => intentRepo.stop(_intentId))
          .thenAnswer((_) => stopCompleter.future);

      final cubit = buildCubit()..setIntent(intent);
      addTearDown(cubit.close);

      final first = cubit.stop();
      final second = cubit.stop();
      stopCompleter.complete(const Ok(null));
      await Future.wait([first, second]);

      verify(() => intentRepo.stop(_intentId)).called(1);
      expect(
        cubit.state,
        LiveIntentState.ended(
          reason: LiveIntentEndReason.cancelled,
          intent: intent,
        ),
      );
    });

    test('renew() extends expiry and drops concurrent calls', () async {
      final intent = _makeIntent();
      final renewed = _makeIntent(
        expiresAt: _baseNow.add(const Duration(minutes: 30)),
        renewCount: 1,
      );
      final renewCompleter = Completer<Result<LiveIntent, AppFailure>>();
      when(() => intentRepo.renew(_intentId))
          .thenAnswer((_) => renewCompleter.future);

      final cubit = buildCubit()..setIntent(intent);
      addTearDown(cubit.close);

      final first = cubit.renew();
      final second = cubit.renew();
      renewCompleter.complete(Ok(renewed));
      await Future.wait([first, second]);

      verify(() => intentRepo.renew(_intentId)).called(1);
      expect(
        cubit.state,
        LiveIntentState.active(
          intent: renewed,
          timeLeft: const Duration(minutes: 30),
        ),
      );
    });

    test('maps failures to distinct states', () async {
      Future<LiveIntentState> loadWithError(AppFailure failure) async {
        when(() => intentRepo.current()).thenAnswer((_) async => Err(failure));
        final cubit = buildCubit();
        addTearDown(cubit.close);
        await cubit.load();
        return cubit.state;
      }

      expect(
        await loadWithError(const NetworkFailure()),
        const LiveIntentState.offline(),
      );
      expect(
        await loadWithError(const ServerUnavailableFailure()),
        const LiveIntentState.serverWaking(),
      );
      expect(
        await loadWithError(
          const ApiFailure(statusCode: 409, code: 'INTENT_NOT_ACTIVE'),
        ),
        const LiveIntentState.blocked(LiveIntentBlockedReason.intentNotActive),
      );
      expect(
        await loadWithError(
          const ApiFailure(statusCode: 409, code: 'ALREADY_IN_GROUP'),
        ),
        const LiveIntentState.blocked(LiveIntentBlockedReason.alreadyInGroup),
      );
      expect(
        await loadWithError(
          const ApiFailure(statusCode: 403, code: 'LEGAL_ACCEPTANCE_REQUIRED'),
        ),
        const LiveIntentState.blocked(
          LiveIntentBlockedReason.legalAcceptanceRequired,
        ),
      );
      expect(
        await loadWithError(
          const ApiFailure(statusCode: 403, code: 'ONBOARDING_INCOMPLETE'),
        ),
        const LiveIntentState.blocked(
          LiveIntentBlockedReason.onboardingIncomplete,
        ),
      );
    });

    test('close() cancels timer and realtime subscription', () {
      fakeAsync((async) {
        var timerCancelled = false;
        final intent = _makeIntent(
          expiresAt: _baseNow.add(const Duration(minutes: 5)),
        );
        when(() => intentRepo.current()).thenAnswer((_) async => Ok(intent));

        final cubit = LiveIntentCubit.forTesting(
          intentRepo,
          realtimeClient,
          now: () => _baseNow,
          periodicTimer: (period, callback) {
            final real = Timer.periodic(period, callback);
            return _TrackingTimer(real, () => timerCancelled = true);
          },
        );

        unawaited(cubit.load());
        async.flushMicrotasks();
        expect(intentUpdatedController.hasListener, isTrue);

        unawaited(cubit.close());
        async.flushMicrotasks();

        expect(timerCancelled, isTrue);
        expect(intentUpdatedController.hasListener, isFalse);
      });
    });

    test('load handles already-ended intents and action failures', () async {
      for (final entry in <(IntentStatus, LiveIntentEndReason)>[
        (IntentStatus.expired, LiveIntentEndReason.expired),
        (IntentStatus.cancelled, LiveIntentEndReason.cancelled),
        (IntentStatus.matched, LiveIntentEndReason.matched),
      ]) {
        final intent = _makeIntent(status: entry.$1);
        when(() => intentRepo.current()).thenAnswer((_) async => Ok(intent));
        final cubit = LiveIntentCubit(intentRepo, realtimeClient);
        await cubit.load();
        expect(
          cubit.state,
          LiveIntentState.ended(reason: entry.$2, intent: intent),
        );
        await cubit.close();
      }

      // Active intent whose expiresAt is already in the past
      final pastIntent = _makeIntent(
        expiresAt: _baseNow.subtract(const Duration(seconds: 1)),
      );
      when(() => intentRepo.current()).thenAnswer((_) async => Ok(pastIntent));
      final cubitPast = buildCubit();
      await cubitPast.load();
      expect(
        cubitPast.state,
        LiveIntentState.ended(
          reason: LiveIntentEndReason.expired,
          intent: pastIntent,
        ),
      );
      await cubitPast.close();

      // stop() and renew() failures + generic ApiFailure
      final active = _makeIntent();
      when(() => intentRepo.stop(_intentId)).thenAnswer(
        (_) async =>
            const Err(ApiFailure(statusCode: 409, code: 'INTENT_NOT_ACTIVE')),
      );
      final cubitStopErr = buildCubit()..setIntent(active);
      await cubitStopErr.stop();
      expect(
        cubitStopErr.state,
        const LiveIntentState.blocked(LiveIntentBlockedReason.intentNotActive),
      );
      await cubitStopErr.close();

      when(() => intentRepo.renew(_intentId)).thenAnswer(
        (_) async => const Err(ApiFailure(statusCode: 500, code: 'INTERNAL')),
      );
      final cubitRenewErr = buildCubit()..setIntent(active);
      await cubitRenewErr.renew();
      final afterRenewErr = cubitRenewErr.state as LiveIntentActive;
      expect(afterRenewErr.intent, active);
      expect(afterRenewErr.isActing, isFalse);
      expect(
        afterRenewErr.actionFailure,
        const ApiFailure(statusCode: 500, code: 'INTERNAL'),
      );
      await cubitRenewErr.close();

      // A transient stop() failure keeps the strip and countdown.
      when(() => intentRepo.stop(_intentId))
          .thenAnswer((_) async => const Err(NetworkFailure()));
      final cubitStopOffline = buildCubit()..setIntent(active);
      await cubitStopOffline.stop();
      final afterStopOffline = cubitStopOffline.state as LiveIntentActive;
      expect(afterStopOffline.intent, active);
      expect(afterStopOffline.actionFailure, const NetworkFailure());
      await cubitStopOffline.close();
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
