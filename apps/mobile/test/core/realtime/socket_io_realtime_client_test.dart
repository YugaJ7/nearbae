import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/config/app_env.dart';
import 'package:nearbae/core/network/auth_interceptor.dart';
import 'package:nearbae/core/realtime/event_dedupe.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';
import 'package:nearbae/core/realtime/realtime_lifecycle_controller.dart';
import 'package:nearbae/core/realtime/socket_io_realtime_client.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';

class _FakeSocket implements RealtimeSocket {
  Map<String, Object?>? lastAuth;
  void Function(void Function(Map<String, Object?> auth) callback)? _authFn;
  int connectCalls = 0;
  int disconnectCalls = 0;
  int disposeCalls = 0;
  final List<String> ops = [];

  void Function(Object? data)? _onConnect;
  void Function(Object? data)? _onDisconnect;
  void Function(Object? data)? _onConnectError;
  final Map<String, void Function(Object? data)> _listeners = {};

  @override
  void setAuthFn(
    void Function(void Function(Map<String, Object?> auth) callback) authFn,
  ) {
    _authFn = authFn;
  }

  @override
  void connect() {
    connectCalls++;
    ops.add('connect');
    _authFn?.call((auth) {
      lastAuth = auth;
    });
  }

  Future<void> triggerAutoReconnect() async {
    final completer = Completer<Map<String, Object?>>();
    _authFn?.call(completer.complete);
    lastAuth = await completer.future;
  }

  @override
  void disconnect() {
    disconnectCalls++;
    ops.add('disconnect');
  }

  @override
  void dispose() {
    disposeCalls++;
  }

  @override
  void onConnect(void Function(Object? data) handler) {
    _onConnect = handler;
  }

  @override
  void onDisconnect(void Function(Object? data) handler) {
    _onDisconnect = handler;
  }

  @override
  void onConnectError(void Function(Object? data) handler) {
    _onConnectError = handler;
  }

  @override
  void on(String event, void Function(Object? data) handler) {
    _listeners[event] = handler;
  }

  void triggerConnect() => _onConnect?.call(null);
  void triggerDisconnect([Object? reason]) => _onDisconnect?.call(reason);
  void triggerConnectError([Object? err]) => _onConnectError?.call(err);
  void triggerEvent(String event, Object? payload) =>
      _listeners[event]?.call(payload);
}

class _FakeSocketFactory implements SocketFactory {
  String? createdUrl;
  final _FakeSocket socket = _FakeSocket();

  @override
  RealtimeSocket create(String url) {
    createdUrl = url;
    return socket;
  }
}

class _FakeAuthProvider implements RealtimeAuthProvider {
  String? idTokenValue = 'id-tok';
  String? refreshedIdTokenValue = 'id-tok-refreshed';
  String? appCheckValue = 'ac';
  bool throwOnRead = false;
  final List<bool> idTokenCalls = [];
  int appCheckCalls = 0;

  @override
  Future<String?> idToken({bool forceRefresh = false}) async {
    idTokenCalls.add(forceRefresh);
    if (throwOnRead) throw Exception('token error');
    if (forceRefresh) {
      idTokenValue = refreshedIdTokenValue;
    }
    return idTokenValue;
  }

  @override
  Future<String?> appCheckToken() async {
    appCheckCalls++;
    if (throwOnRead) throw Exception('app check error');
    return appCheckValue;
  }
}

class _FakeCredentials implements RequestCredentials {
  bool? lastForceRefresh;

  @override
  Future<String?> idToken({bool forceRefresh = false}) async {
    lastForceRefresh = forceRefresh;
    return 'cred-id';
  }

  @override
  Future<String?> appCheckToken() async => 'cred-ac';
}

AppEnv _testEnv([String socketUrl = 'https://api.nearbae.in/']) =>
    AppEnv.validated(
      apiBaseUrl: 'https://api.nearbae.in',
      socketUrl: socketUrl,
      webBaseUrl: 'https://nearbae-in.web.app',
      firebaseAuthDomain: 'nearbae-in.firebaseapp.com',
      googleServerClientId: 'client-id',
      enableDevTools: false,
    );

void main() {
  group('SocketIoRealtimeClient', () {
    late _FakeSocketFactory factory;
    late _FakeAuthProvider auth;
    late SocketIoRealtimeClient client;

    setUp(() {
      factory = _FakeSocketFactory();
      auth = _FakeAuthProvider();
      client = SocketIoRealtimeClient(
        env: _testEnv(),
        authProvider: auth,
        socketFactory: factory,
        dedupe: EventDedupe(),
      );
    });

    tearDown(() async {
      await client.dispose();
    });

    test(
      'builds /v1 namespace URL and sends auth payload on connect',
      () async {
        final states = <RealtimeConnectionState>[];
        final connectedSignals = <void>[];
        final stateSub = client.connectionState.listen(states.add);
        final resyncSub = client.onConnected.listen(connectedSignals.add);

        await client.connect();

        expect(factory.createdUrl, 'https://api.nearbae.in/v1');
        expect(factory.socket.lastAuth, {'token': 'id-tok', 'appCheck': 'ac'});
        expect(factory.socket.connectCalls, 1);
        expect(client.currentState, RealtimeConnectionState.connecting);

        factory.socket.triggerConnect();
        await pumpEventQueue();
        expect(client.currentState, RealtimeConnectionState.connected);
        expect(connectedSignals, hasLength(1));

        factory.socket.triggerDisconnect();
        await pumpEventQueue();
        expect(client.currentState, RealtimeConnectionState.disconnected);

        await client.connect();
        factory.socket.triggerConnect();
        await pumpEventQueue();
        expect(connectedSignals, hasLength(2));

        expect(states, [
          RealtimeConnectionState.connecting,
          RealtimeConnectionState.connected,
          RealtimeConnectionState.disconnected,
          RealtimeConnectionState.connecting,
          RealtimeConnectionState.connected,
        ]);

        await stateSub.cancel();
        await resyncSub.cancel();
      },
    );

    test('stays disconnected when idToken is missing or throws', () async {
      final states = <RealtimeConnectionState>[];
      final sub = client.connectionState.listen(states.add);

      auth.idTokenValue = null;
      await client.connect();
      expect(factory.socket.connectCalls, 0);
      expect(client.currentState, RealtimeConnectionState.disconnected);

      auth.throwOnRead = true;
      await client.connect();
      await pumpEventQueue();
      expect(factory.socket.connectCalls, 0);
      expect(client.currentState, RealtimeConnectionState.disconnected);

      expect(states, [
        RealtimeConnectionState.connecting,
        RealtimeConnectionState.disconnected,
        RealtimeConnectionState.connecting,
        RealtimeConnectionState.disconnected,
      ]);
      await sub.cancel();
    });

    test('emits disconnected on connect_error and manual disconnect', () async {
      await client.connect();
      factory.socket.triggerConnectError('THROTTLED');
      await pumpEventQueue();
      expect(client.currentState, RealtimeConnectionState.disconnected);

      await client.connect();
      factory.socket.triggerConnect();
      await pumpEventQueue();
      expect(client.currentState, RealtimeConnectionState.connected);

      client.disconnect();
      expect(factory.socket.disconnectCalls, 1);
      expect(client.currentState, RealtimeConnectionState.disconnected);
    });

    test(
      'connect() while connected emits nothing and does not touch socket',
      () async {
        final states = <RealtimeConnectionState>[];
        final sub = client.connectionState.listen(states.add);

        await client.connect();
        factory.socket.triggerConnect();
        await pumpEventQueue();
        states.clear();

        await client.connect();
        await pumpEventQueue();

        expect(states, isEmpty);
        expect(factory.socket.connectCalls, 1);
        expect(client.currentState, RealtimeConnectionState.connected);
        await sub.cancel();
      },
    );

    test('auto-reconnect invokes auth callback to read fresh tokens', () async {
      await client.connect();
      expect(factory.socket.lastAuth, {'token': 'id-tok', 'appCheck': 'ac'});

      auth
        ..idTokenValue = 'id-tok-2'
        ..appCheckValue = 'ac-2';
      await factory.socket.triggerAutoReconnect();

      expect(factory.socket.lastAuth, {
        'token': 'id-tok-2',
        'appCheck': 'ac-2',
      });
    });

    test('connect_error UNAUTHENTICATED refreshes once then stops', () async {
      final unauthSignals = <void>[];
      final sub = client.unauthenticated.listen(unauthSignals.add);

      await client.connect();
      factory.socket.triggerConnectError(<String, Object?>{
        'message': 'UNAUTHENTICATED',
        'data': <String, Object?>{'code': 'UNAUTHENTICATED'},
      });
      await pumpEventQueue();

      expect(auth.idTokenCalls, [false, true]);
      expect(factory.socket.connectCalls, 2);
      expect(factory.socket.lastAuth, {
        'token': 'id-tok-refreshed',
        'appCheck': 'ac',
      });
      expect(unauthSignals, isEmpty);

      // Second UNAUTHENTICATED stops reconnecting and emits signal.
      factory.socket.triggerConnectError(<String, Object?>{
        'data': <String, Object?>{'code': 'UNAUTHENTICATED'},
      });
      await pumpEventQueue();

      expect(factory.socket.disconnectCalls, 2);
      expect(factory.socket.connectCalls, 2);
      expect(client.currentState, RealtimeConnectionState.disconnected);
      expect(unauthSignals, hasLength(1));
      await sub.cancel();
    });

    test(
      'connect_error TOKEN_EXPIRED refreshes ID token and reconnects',
      () async {
        await client.connect();
        factory.socket.triggerConnectError(<String, Object?>{
          'message': 'TOKEN_EXPIRED',
          'data': <String, Object?>{'code': 'TOKEN_EXPIRED'},
        });
        await pumpEventQueue();

        expect(auth.idTokenCalls, [false, true]);
        expect(factory.socket.disconnectCalls, 1);
        expect(factory.socket.connectCalls, 2);
        expect(factory.socket.lastAuth, {
          'token': 'id-tok-refreshed',
          'appCheck': 'ac',
        });
      },
    );

    test(
      'connect_error APP_CHECK_FAILED retries and stops after 3 failures',
      () async {
        final failedSignals = <void>[];
        final sub = client.appCheckFailed.listen(failedSignals.add);

        await client.connect();
        auth.appCheckValue = 'ac-fresh-1';
        factory.socket.triggerConnectError(<String, Object?>{
          'data': <String, Object?>{'code': 'APP_CHECK_FAILED'},
        });
        await pumpEventQueue();
        expect(factory.socket.connectCalls, 2);
        expect(factory.socket.lastAuth?['appCheck'], 'ac-fresh-1');
        expect(failedSignals, isEmpty);

        auth.appCheckValue = 'ac-fresh-2';
        factory.socket.triggerConnectError(<String, Object?>{
          'data': <String, Object?>{'code': 'APP_CHECK_FAILED'},
        });
        await pumpEventQueue();
        expect(factory.socket.connectCalls, 3);
        expect(failedSignals, isEmpty);

        // 3rd failure stops reconnecting.
        factory.socket.triggerConnectError(<String, Object?>{
          'data': <String, Object?>{'code': 'APP_CHECK_FAILED'},
        });
        await pumpEventQueue();
        expect(factory.socket.connectCalls, 3);
        expect(factory.socket.disconnectCalls, 3);
        expect(client.currentState, RealtimeConnectionState.disconnected);
        expect(failedSignals, hasLength(1));
        await sub.cancel();
      },
    );

    for (final entry in [
      ('ACCOUNT_SUSPENDED', RtSessionRevokedReason.suspended),
      ('ACCOUNT_DELETED', RtSessionRevokedReason.deleted),
    ]) {
      test(
        'connect_error ${entry.$1} stops reconnecting and emits sessionRevoked',
        () async {
          final revoked = <SessionRevokedEvent>[];
          final sub = client.sessionRevoked.listen(revoked.add);

          await client.connect();
          factory.socket.triggerConnectError(<String, Object?>{
            'data': <String, Object?>{'code': entry.$1},
          });
          await pumpEventQueue();

          expect(factory.socket.disconnectCalls, 1);
          expect(client.currentState, RealtimeConnectionState.disconnected);
          expect(revoked, hasLength(1));
          expect(revoked.single.data.reason, entry.$2);
          await sub.cancel();
        },
      );
    }

    for (final code in ['TOO_MANY_CONNECTIONS', 'THROTTLED']) {
      test('connect_error $code leaves Socket.IO backoff active', () async {
        await client.connect();
        factory.socket.triggerConnectError(<String, Object?>{
          'message': code,
          'data': <String, Object?>{'code': code},
        });
        await pumpEventQueue();

        expect(factory.socket.disconnectCalls, 0);
        expect(client.currentState, RealtimeConnectionState.disconnected);
      });
    }

    test(
      'token_expired while connected does one disconnect then one connect',
      () async {
        final gate = _AllowGate();
        final statusCubit = ServerStatusCubit();
        final controller = RealtimeLifecycleController(
          client: client,
          authProvider: auth,
          sessionGate: gate,
          serverStatusCubit: statusCubit,
        );

        await client.connect();
        factory.socket.triggerConnect();
        await pumpEventQueue();
        expect(client.currentState, RealtimeConnectionState.connected);
        factory.socket.ops.clear();

        factory.socket.triggerEvent('session.revoked', <String, Object?>{
          'eventId': '0193b7c2-0000-7000-8000-000000000099',
          'v': 1,
          'sentAt': '2026-12-08T22:00:00.000Z',
          'data': <String, Object?>{'reason': 'token_expired'},
        });
        await pumpEventQueue();

        expect(factory.socket.ops, ['disconnect', 'connect']);
        expect(factory.socket.lastAuth, {
          'token': 'id-tok-refreshed',
          'appCheck': 'ac',
        });

        await controller.dispose();
        await statusCubit.close();
      },
    );

    test('parses and dedupes nearby.changed events', () async {
      final events = <NearbyChangedEvent>[];
      final sub = client.nearbyChanged.listen(events.add);

      await client.connect();
      final payload = <String, Object?>{
        'eventId': '0193b7c2-0000-7000-8000-000000000001',
        'v': 1,
        'sentAt': '2026-12-08T21:14:03.120Z',
        'data': <String, Object?>{
          'op': 'added',
          'intentId': '675f000000000000000000a1',
          'person': <String, Object?>{
            'kind': 'person',
            'intentId': '675f000000000000000000a1',
            'platform': 'blinkit',
            'cartValueInr': 120,
            'freeDeliveryGapInr': 79,
            'closesMyGap': true,
            'distanceM': 25,
            'user': <String, Object?>{
              'id': '675e00000000000000000019',
              'name': 'Neha',
              'avatar': <String, Object?>{'type': 'initial', 'value': 'teal'},
              'ratingUp': 12,
              'ratingDown': 0,
              'verifiedCircleName': null,
            },
            'landmark': 'Gate 2',
            'circleName': null,
            'groupId': null,
            'memberCount': null,
            'memberFirstNames': <String>[],
            'hasHost': false,
            'postedAt': '2026-12-08T21:14:02Z',
            'expiresAt': '2026-12-08T21:44:02Z',
          },
        },
      };

      factory.socket.triggerEvent('nearby.changed', payload);
      factory.socket.triggerEvent('nearby.changed', payload);
      factory.socket.triggerEvent('nearby.changed', 'invalid');
      factory.socket.triggerEvent('nearby.changed', <String, Object?>{
        'bad': true,
      });
      await pumpEventQueue();

      expect(events, hasLength(1));
      expect(events.single.eventId, '0193b7c2-0000-7000-8000-000000000001');
      expect(events.single.data.op, RtNearbyOp.added);
      expect(events.single.data.person?.user?.name, 'Neha');

      await sub.cancel();
    });

    test('parses and dedupes intent.updated events', () async {
      final events = <IntentUpdatedEvent>[];
      final sub = client.intentUpdated.listen(events.add);

      await client.connect();
      final payload = <String, Object?>{
        'eventId': '0193b7c2-0000-7000-8000-000000000002',
        'v': 1,
        'sentAt': '2026-12-08T21:39:00.000Z',
        'data': <String, Object?>{
          'op': 'expiring',
          'intentId': '675f000000000000000000a1',
          'status': 'active',
          'expiresAt': '2026-12-08T21:44:02Z',
          'minutesLeft': 5,
        },
      };

      factory.socket.triggerEvent('intent.updated', payload);
      factory.socket.triggerEvent('intent.updated', payload);
      await pumpEventQueue();

      expect(events, hasLength(1));
      expect(events.single.data.op, RtIntentUpdatedOp.expiring);
      expect(events.single.data.minutesLeft, 5);

      await sub.cancel();
    });

    test('parses session.revoked events', () async {
      final events = <SessionRevokedEvent>[];
      final sub = client.sessionRevoked.listen(events.add);

      await client.connect();
      factory.socket.triggerEvent('session.revoked', <String, Object?>{
        'eventId': '0193b7c2-0000-7000-8000-000000000003',
        'v': 1,
        'sentAt': '2026-12-08T22:00:00.000Z',
        'data': <String, Object?>{'reason': 'token_expired'},
      });
      await pumpEventQueue();

      expect(events, hasLength(1));
      expect(events.single.data.reason, RtSessionRevokedReason.tokenExpired);

      await sub.cancel();
    });

    test('parses and dedupes request.incoming events', () async {
      final events = <RequestIncomingEvent>[];
      final sub = client.requestIncoming.listen(events.add);

      await client.connect();
      final payload = <String, Object?>{
        'eventId': '0193b7c2-0000-7000-8000-000000000004',
        'v': 1,
        'sentAt': '2026-12-08T21:15:00.000Z',
        'data': <String, Object?>{
          'requestId': '676000000000000000000007',
          'expiresAt': '2026-12-08T21:16:00.000Z',
          'from': <String, Object?>{
            'id': '675e00000000000000000088',
            'name': 'Kunal',
            'avatar': <String, Object?>{'type': 'preset', 'value': 'p07'},
            'ratingUp': 4,
            'ratingDown': 0,
            'verifiedCircleName': null,
          },
          'distanceM': 30,
          'platform': 'blinkit',
          'fromCartValueInr': 140,
          'fromGapInr': 59,
          'groupId': null,
        },
      };

      factory.socket.triggerEvent('request.incoming', payload);
      factory.socket.triggerEvent('request.incoming', payload);
      await pumpEventQueue();

      expect(events, hasLength(1));
      expect(events.single.data.requestId.value, '676000000000000000000007');
      expect(events.single.data.from.name, 'Kunal');
      expect(events.single.data.fromCartValueInr, 140);
      expect(events.single.data.fromGapInr, 59);

      await sub.cancel();
    });

    test('parses and dedupes request.updated events', () async {
      final events = <RequestUpdatedEvent>[];
      final sub = client.requestUpdated.listen(events.add);

      await client.connect();
      final payload = <String, Object?>{
        'eventId': '0193b7c2-0000-7000-8000-000000000005',
        'v': 1,
        'sentAt': '2026-12-08T21:15:20.000Z',
        'data': <String, Object?>{
          'requestId': '676000000000000000000007',
          'status': 'accepted',
          'groupId': '6760000000000000000000f2',
          'counterpart': <String, Object?>{
            'id': '675e00000000000000000019',
            'name': 'Neha',
          },
        },
      };

      factory.socket.triggerEvent('request.updated', payload);
      factory.socket.triggerEvent('request.updated', payload);
      await pumpEventQueue();

      expect(events, hasLength(1));
      expect(events.single.data.status, RtRequestUpdatedStatus.accepted);
      expect(events.single.data.groupId?.value, '6760000000000000000000f2');
      expect(events.single.data.counterpart.name, 'Neha');

      await sub.cancel();
    });

    test('parses and dedupes group.updated events', () async {
      final events = <GroupUpdatedEvent>[];
      final sub = client.groupUpdated.listen(events.add);

      await client.connect();
      final payload = <String, Object?>{
        'eventId': '0193b7c2-0000-7000-8000-000000000006',
        'v': 1,
        'sentAt': '2026-12-08T21:20:00.000Z',
        'data': <String, Object?>{
          'groupId': '6760000000000000000000f2',
          'version': 7,
          'change': <String, Object?>{
            'kind': 'closed',
            'actorId': null,
            'subjectUserId': null,
          },
          'deleted': true,
          'ratingPromptId': '676000000000000000000099',
          'group': <String, Object?>{
            'id': '6760000000000000000000f2',
            'origin': 'match',
            'platform': 'blinkit',
            'status': 'closed',
            'closeReason': 'completed',
            'hostId': '675e00000000000000000019',
            'hostUpiId': 'neha@okaxis',
            'meetingPoint': <String, Object?>{
              'label': 'Hostel B gate',
              'note': null,
            },
            'members': <Map<String, Object?>>[
              <String, Object?>{
                'user': <String, Object?>{
                  'id': '675e00000000000000000019',
                  'name': 'Neha',
                  'avatar': <String, Object?>{
                    'type': 'initial',
                    'value': 'teal',
                  },
                  'ratingUp': 12,
                  'ratingDown': 0,
                  'verifiedCircleName': null,
                },
                'role': 'host',
                'state': 'active',
                'items': <Map<String, Object?>>[],
                'cartValueInr': 160,
                'gapInr': 39,
                'shareInr': 0,
                'payment': <String, Object?>{
                  'method': null,
                  'status': 'not_applicable',
                },
                'itemUnavailable': false,
                'receivedAt': '2026-12-08T21:19:50.000Z',
              },
            ],
            'cartValueInr': 160,
            'remainingGapInr': 39,
            'version': 7,
            'orderPlacedAt': null,
            'hostNeededSince': null,
            'closedAt': '2026-12-08T21:20:00.000Z',
          },
        },
      };

      factory.socket.triggerEvent('group.updated', payload);
      factory.socket.triggerEvent('group.updated', payload);
      factory.socket.triggerEvent('group.updated', 'invalid');
      factory.socket.triggerEvent('group.updated', <String, Object?>{
        'eventId': 'bad-group-payload',
      });
      await pumpEventQueue();

      expect(events, hasLength(1));
      expect(events.single.data.groupId.value, '6760000000000000000000f2');
      expect(events.single.data.version, 7);
      expect(events.single.data.change.kind, RtGroupChangeKind.closed);
      expect(events.single.data.deleted, isTrue);
      expect(
        events.single.data.ratingPromptId?.value,
        '676000000000000000000099',
      );
      expect(events.single.data.group.members.single.user.name, 'Neha');

      await sub.cancel();
    });

    test('parses and dedupes message.created events', () async {
      final events = <MessageCreatedEvent>[];
      final sub = client.messageCreated.listen(events.add);

      await client.connect();
      final payload = <String, Object?>{
        'eventId': '0193b7c2-0000-7000-8000-000000000007',
        'v': 1,
        'sentAt': '2026-12-08T21:40:11.000Z',
        'data': <String, Object?>{
          'message': <String, Object?>{
            'id': '6760000000000000000000aa',
            'groupId': '6760000000000000000000f2',
            'clientMessageId': '8f6d0000-0000-4000-8000-000000000001',
            'senderId': '675e00000000000000000088',
            'type': 'text',
            'body': "I'm at the gate",
            'systemCode': null,
            'params': null,
            'createdAt': '2026-12-08T21:40:11.000Z',
          },
        },
      };

      factory.socket.triggerEvent('message.created', payload);
      factory.socket.triggerEvent('message.created', payload);
      factory.socket.triggerEvent('message.created', null);
      factory.socket.triggerEvent('message.created', <String, Object?>{
        'bad': true,
      });
      await pumpEventQueue();

      expect(events, hasLength(1));
      expect(events.single.data.message.id.value, '6760000000000000000000aa');
      expect(
        events.single.data.message.groupId.value,
        '6760000000000000000000f2',
      );
      expect(events.single.data.message.body, "I'm at the gate");

      await sub.cancel();
    });

    test('parses and dedupes notification.created events', () async {
      final events = <NotificationCreatedEvent>[];
      final sub = client.notificationCreated.listen(events.add);

      await client.connect();
      final payload = <String, Object?>{
        'eventId': '0193b7c2-0000-7000-8000-000000000008',
        'v': 1,
        'sentAt': '2026-12-20T21:40:11.000Z',
        'data': <String, Object?>{
          'notification': <String, Object?>{
            'id': '6760000000000000000000b1',
            'type': 'payment_sent',
            'category': 'order_updates',
            'title': 'Nearbae',
            'body': 'Aman paid ₹58',
            'data': <String, Object?>{'route': '/groups/g1'},
            'readAt': null,
            'createdAt': '2026-12-20T21:40:11.000Z',
          },
          'unreadCount': 3,
        },
      };

      factory.socket.triggerEvent('notification.created', payload);
      factory.socket.triggerEvent('notification.created', payload);
      factory.socket.triggerEvent('notification.created', <String, Object?>{
        'bad': true,
      });
      await pumpEventQueue();

      expect(events, hasLength(1));
      expect(events.single.data.unreadCount, 3);
      expect(events.single.data.notification.data.route, '/groups/g1');

      await sub.cancel();
    });

    test('dispose cleans up socket and ignores further calls', () async {
      await client.connect();
      await client.dispose();
      expect(factory.socket.disposeCalls, 1);

      await client.connect();
      client.disconnect();
      expect(factory.socket.connectCalls, 1);
      expect(factory.socket.disconnectCalls, 0);
    });
  });

  test(
    'CredentialsRealtimeAuthProvider delegates to RequestCredentials',
    () async {
      final creds = _FakeCredentials();
      final provider = CredentialsRealtimeAuthProvider(creds);

      expect(await provider.idToken(forceRefresh: true), 'cred-id');
      expect(creds.lastForceRefresh, isTrue);
      expect(await provider.appCheckToken(), 'cred-ac');
    },
  );

  test('SocketIoSocketFactory creates a socket without auto-connecting', () {
    const factory = SocketIoSocketFactory();
    final socket = factory.create('https://api.nearbae.in/v1')
      ..setAuthFn((cb) => cb({'token': 't', 'appCheck': null}))
      ..onConnect((_) {})
      ..onDisconnect((_) {})
      ..onConnectError((_) {})
      ..on('nearby.changed', (_) {})
      ..dispose();
    expect(socket, isNotNull);
  });
}

class _AllowGate implements RealtimeSessionGate {
  @override
  Future<bool> canConnect() async => true;
}
