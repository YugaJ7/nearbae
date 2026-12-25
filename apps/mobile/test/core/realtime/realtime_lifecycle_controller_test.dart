import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';
import 'package:nearbae/core/realtime/realtime_lifecycle_controller.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';

class _FakeRealtimeClient implements RealtimeClient {
  int connectCalls = 0;
  int disconnectCalls = 0;
  final List<String> callOrder = [];

  final StreamController<RealtimeConnectionState> _connectionController =
      StreamController<RealtimeConnectionState>.broadcast();
  final StreamController<NearbyChangedEvent> _nearbyController =
      StreamController<NearbyChangedEvent>.broadcast();
  final StreamController<IntentUpdatedEvent> _intentController =
      StreamController<IntentUpdatedEvent>.broadcast();
  final StreamController<RequestIncomingEvent> _requestIncomingController =
      StreamController<RequestIncomingEvent>.broadcast();
  final StreamController<RequestUpdatedEvent> _requestUpdatedController =
      StreamController<RequestUpdatedEvent>.broadcast();
  final StreamController<SessionRevokedEvent> _revokedController =
      StreamController<SessionRevokedEvent>.broadcast();
  final StreamController<void> _onConnectedController =
      StreamController<void>.broadcast();
  final StreamController<void> _unauthenticatedController =
      StreamController<void>.broadcast();
  final StreamController<void> _appCheckFailedController =
      StreamController<void>.broadcast();

  RealtimeConnectionState _state = RealtimeConnectionState.disconnected;

  @override
  RealtimeConnectionState get currentState => _state;

  @override
  Stream<RealtimeConnectionState> get connectionState =>
      _connectionController.stream;

  @override
  Stream<NearbyChangedEvent> get nearbyChanged => _nearbyController.stream;

  @override
  Stream<IntentUpdatedEvent> get intentUpdated => _intentController.stream;

  @override
  Stream<RequestIncomingEvent> get requestIncoming =>
      _requestIncomingController.stream;

  @override
  Stream<RequestUpdatedEvent> get requestUpdated =>
      _requestUpdatedController.stream;

  @override
  Stream<GroupUpdatedEvent> get groupUpdated => const Stream.empty();

  @override
  Stream<MessageCreatedEvent> get messageCreated => const Stream.empty();

  @override
  Stream<NotificationCreatedEvent> get notificationCreated =>
      const Stream.empty();

  @override
  Stream<SessionRevokedEvent> get sessionRevoked => _revokedController.stream;

  @override
  Stream<void> get onConnected => _onConnectedController.stream;

  @override
  Stream<void> get unauthenticated => _unauthenticatedController.stream;

  @override
  Stream<void> get appCheckFailed => _appCheckFailedController.stream;

  @override
  Future<void> connect() async {
    connectCalls++;
    callOrder.add('connect');
  }

  @override
  void disconnect() {
    disconnectCalls++;
    callOrder.add('disconnect');
    _state = RealtimeConnectionState.disconnected;
  }

  void emitConnectionState(RealtimeConnectionState state) {
    _state = state;
    _connectionController.add(state);
  }

  void emitSessionRevoked(RtSessionRevokedReason reason) {
    _revokedController.add(
      SessionRevokedEvent(
        eventId: 'evt-revoked',
        v: RtEnvelopeV.field1,
        sentAt: DateTime.utc(2026, 12, 14),
        data: RtSessionRevoked(reason: reason),
      ),
    );
  }

  @override
  Future<void> dispose() async {
    await Future.wait([
      _connectionController.close(),
      _nearbyController.close(),
      _intentController.close(),
      _revokedController.close(),
      _onConnectedController.close(),
      _unauthenticatedController.close(),
      _appCheckFailedController.close(),
    ]);
  }
}

class _FakeAuthProvider implements RealtimeAuthProvider {
  final List<bool> idTokenRefreshCalls = [];

  @override
  Future<String?> idToken({bool forceRefresh = false}) async {
    idTokenRefreshCalls.add(forceRefresh);
    return 'fresh-token';
  }

  @override
  Future<String?> appCheckToken() async => 'app-check';
}

class _FakeSessionGate implements RealtimeSessionGate {
  bool allow = true;

  @override
  Future<bool> canConnect() async => allow;
}

void main() {
  group('RealtimeLifecycleController', () {
    late _FakeRealtimeClient client;
    late _FakeAuthProvider auth;
    late _FakeSessionGate gate;
    late ServerStatusCubit statusCubit;
    late RealtimeLifecycleController controller;

    setUp(() {
      client = _FakeRealtimeClient();
      auth = _FakeAuthProvider();
      gate = _FakeSessionGate();
      statusCubit = ServerStatusCubit();
      controller = RealtimeLifecycleController(
        client: client,
        authProvider: auth,
        sessionGate: gate,
        serverStatusCubit: statusCubit,
      );
    });

    tearDown(() async {
      await controller.dispose();
      await statusCubit.close();
      await client.dispose();
    });

    test('connects on resumed only when session gate allows', () async {
      gate.allow = false;
      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await pumpEventQueue();
      expect(client.connectCalls, 0);

      gate.allow = true;
      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await pumpEventQueue();
      expect(client.connectCalls, 1);
    });

    test('disconnects after 10s paused, cancels if resumed earlier', () {
      fakeAsync((async) {
        controller.didChangeAppLifecycleState(AppLifecycleState.paused);
        async.elapse(const Duration(seconds: 9));
        expect(client.disconnectCalls, 0);

        // Resuming before 10s cancels disconnect and reconnects if eligible.
        controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
        async.elapse(const Duration(seconds: 5));
        expect(client.disconnectCalls, 0);

        // Pausing for full 10s triggers disconnect.
        controller.didChangeAppLifecycleState(AppLifecycleState.paused);
        async.elapse(const Duration(seconds: 10));
        expect(client.disconnectCalls, 1);
      });
    });

    test(
      'token_expired while connected disconnects first, refreshes, reconnects',
      () async {
        client.emitConnectionState(RealtimeConnectionState.connected);
        await pumpEventQueue();

        client.emitSessionRevoked(RtSessionRevokedReason.tokenExpired);
        await pumpEventQueue();

        expect(auth.idTokenRefreshCalls, [true]);
        expect(client.disconnectCalls, 1);
        expect(client.connectCalls, 1);
        expect(client.callOrder, ['disconnect', 'connect']);
        expect(controller.isPermanentlyStopped, isFalse);
      },
    );

    for (final reason in [
      (RtSessionRevokedReason.suspended, RtSessionRevokedReasonValue.suspended),
      (RtSessionRevokedReason.deleted, RtSessionRevokedReasonValue.deleted),
    ]) {
      test(
        '${reason.$2.value} disconnects, emits stop, and blocks resume',
        () async {
          final stopped = <RtSessionRevokedReasonValue>[];
          final sub = controller.sessionStopped.listen(stopped.add);

          client.emitSessionRevoked(reason.$1);
          await pumpEventQueue();

          expect(client.disconnectCalls, 1);
          expect(stopped, [reason.$2]);
          expect(controller.isPermanentlyStopped, isTrue);

          controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
          await pumpEventQueue();
          expect(client.connectCalls, 0);

          await sub.cancel();
        },
      );
    }

    test(
      'replaced disconnects and emits stop without permanent lock',
      () async {
        final stopped = <RtSessionRevokedReasonValue>[];
        final sub = controller.sessionStopped.listen(stopped.add);

        client.emitSessionRevoked(RtSessionRevokedReason.replaced);
        await pumpEventQueue();

        expect(client.disconnectCalls, 1);
        expect(stopped, [RtSessionRevokedReasonValue.replaced]);
        expect(controller.isPermanentlyStopped, isFalse);

        // Next resume can reconnect.
        controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
        await pumpEventQueue();
        expect(client.connectCalls, 1);

        await sub.cancel();
      },
    );

    test(
      'unknown session.revoked reason disconnects without stopping',
      () async {
        client.emitSessionRevoked(
          const RtSessionRevokedReasonUnknown('custom'),
        );
        await pumpEventQueue();

        expect(client.disconnectCalls, 1);
        expect(controller.isPermanentlyStopped, isFalse);
      },
    );

    test('inactive lifecycle state does not connect or disconnect', () async {
      controller.didChangeAppLifecycleState(AppLifecycleState.inactive);
      await pumpEventQueue();

      expect(client.connectCalls, 0);
      expect(client.disconnectCalls, 0);
    });

    test('forwards socket connection state to ServerStatusCubit', () {
      fakeAsync((async) {
        final localClient = _FakeRealtimeClient();
        final localStatusCubit = ServerStatusCubit();
        final localController = RealtimeLifecycleController(
          client: localClient,
          authProvider: auth,
          sessionGate: gate,
          serverStatusCubit: localStatusCubit,
        );

        localClient.emitConnectionState(RealtimeConnectionState.disconnected);
        async.flushMicrotasks();
        expect(localStatusCubit.state, ServerStatus.online);

        async.elapse(const Duration(seconds: 5));
        expect(localStatusCubit.state, ServerStatus.waking);

        localClient.emitConnectionState(RealtimeConnectionState.connected);
        async.flushMicrotasks();
        expect(localStatusCubit.state, ServerStatus.online);

        unawaited(localController.dispose());
        unawaited(localStatusCubit.close());
        unawaited(localClient.dispose());
        async.flushMicrotasks();
      });
    });
  });

  test(
    'a new session reconnects on resume after an earlier deletion',
    () async {
      final client = _FakeRealtimeClient();
      final status = ServerStatusCubit();
      final controller = RealtimeLifecycleController(
        client: client,
        authProvider: _FakeAuthProvider(),
        sessionGate: const DefaultRealtimeSessionGate(),
        serverStatusCubit: status,
      );
      client.emitSessionRevoked(RtSessionRevokedReason.deleted);
      await pumpEventQueue();
      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await pumpEventQueue();
      expect(client.connectCalls, 0);

      controller
        ..sessionStarted()
        ..didChangeAppLifecycleState(AppLifecycleState.resumed);
      await pumpEventQueue();
      expect(client.connectCalls, 1);

      await controller.dispose();
      await status.close();
      await client.dispose();
    },
  );

  test('DefaultRealtimeSessionGate allows reconnect on resume', () async {
    const gate = DefaultRealtimeSessionGate();
    expect(await gate.canConnect(), isTrue);
  });
}
