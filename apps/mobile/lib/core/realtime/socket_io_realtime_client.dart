import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/config/app_env.dart';
import 'package:nearbae/core/realtime/event_dedupe.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

/// Minimal socket abstraction so [SocketIoRealtimeClient] can be unit-tested
/// with a fake socket without opening real network connections.
abstract interface class RealtimeSocket {
  /// Registers an async auth callback invoked before each handshake
  /// (including Socket.IO auto-reconnects).
  void setAuthFn(
    void Function(void Function(Map<String, Object?> auth) callback) authFn,
  );

  /// Opens the underlying socket connection.
  void connect();

  /// Closes the underlying socket connection.
  void disconnect();

  /// Releases all resources held by the socket.
  void dispose();

  /// Registers a listener for the Socket.IO `connect` event.
  void onConnect(void Function(Object? data) handler);

  /// Registers a listener for the Socket.IO `disconnect` event.
  void onDisconnect(void Function(Object? data) handler);

  /// Registers a listener for the Socket.IO `connect_error` event.
  void onConnectError(void Function(Object? data) handler);

  /// Registers a listener for a named server event.
  void on(String event, void Function(Object? data) handler);
}

/// Factory seam for creating [RealtimeSocket] instances.
abstract interface class SocketFactory {
  /// Creates a configured [RealtimeSocket] for [url].
  RealtimeSocket create(String url);
}

/// Production [SocketFactory] backed by `socket_io_client`.
@LazySingleton(as: SocketFactory)
class SocketIoSocketFactory implements SocketFactory {
  /// Creates a [SocketIoSocketFactory].
  const new();

  @override
  RealtimeSocket create(String url) {
    final socket = io.io(
      url,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setReconnectionDelay(1000)
          .setReconnectionDelayMax(30000)
          .setRandomizationFactor(0.5)
          .build(),
    );
    return _SocketIoSocketAdapter(socket);
  }
}

class _SocketIoSocketAdapter implements RealtimeSocket {
  new(this._socket);

  final io.Socket _socket;

  @override
  void setAuthFn(
    void Function(void Function(Map<String, Object?> auth) callback) authFn,
  ) {
    _socket.auth = authFn;
  }

  @override
  void connect() => _socket.connect();

  @override
  void disconnect() => _socket.disconnect();

  @override
  void dispose() => _socket.dispose();

  @override
  void onConnect(void Function(Object? data) handler) =>
      _socket.onConnect(handler);

  @override
  void onDisconnect(void Function(Object? data) handler) =>
      _socket.onDisconnect(handler);

  @override
  void onConnectError(void Function(Object? data) handler) =>
      _socket.onConnectError(handler);

  @override
  void on(String event, void Function(Object? data) handler) =>
      _socket.on(event, handler);
}

/// [RealtimeClient] implementation backed by Socket.IO (`/v1` namespace).
@LazySingleton(as: RealtimeClient)
class SocketIoRealtimeClient implements RealtimeClient {
  /// Creates a [SocketIoRealtimeClient].
  new({
    required AppEnv env,
    required this._authProvider,
    required this._socketFactory,
    required this._dedupe,
  }) : _namespaceUrl = namespaceUrl(env.socketUrl);

  final String _namespaceUrl;
  final RealtimeAuthProvider _authProvider;
  final SocketFactory _socketFactory;
  final EventDedupe _dedupe;

  final StreamController<RealtimeConnectionState> _connectionStateController =
      StreamController<RealtimeConnectionState>.broadcast();
  final StreamController<NearbyChangedEvent> _nearbyChangedController =
      StreamController<NearbyChangedEvent>.broadcast();
  final StreamController<IntentUpdatedEvent> _intentUpdatedController =
      StreamController<IntentUpdatedEvent>.broadcast();
  final StreamController<RequestIncomingEvent> _requestIncomingController =
      StreamController<RequestIncomingEvent>.broadcast();
  final StreamController<RequestUpdatedEvent> _requestUpdatedController =
      StreamController<RequestUpdatedEvent>.broadcast();
  final StreamController<GroupUpdatedEvent> _groupUpdatedController =
      StreamController<GroupUpdatedEvent>.broadcast();
  final StreamController<MessageCreatedEvent> _messageCreatedController =
      StreamController<MessageCreatedEvent>.broadcast();
  final StreamController<NotificationCreatedEvent>
  _notificationCreatedController =
      StreamController<NotificationCreatedEvent>.broadcast();
  final StreamController<SessionRevokedEvent> _sessionRevokedController =
      StreamController<SessionRevokedEvent>.broadcast();
  final StreamController<void> _onConnectedController =
      StreamController<void>.broadcast();
  final StreamController<void> _unauthenticatedController =
      StreamController<void>.broadcast();
  final StreamController<void> _appCheckFailedController =
      StreamController<void>.broadcast();

  RealtimeSocket? _socket;
  RealtimeConnectionState _currentState = RealtimeConnectionState.disconnected;
  Map<String, Object?>? _pendingAuth;
  int _connectGeneration = 0;
  bool _unauthenticatedRetried = false;
  int _appCheckFailures = 0;
  bool _disposed = false;

  /// Builds the `/v1` namespace URL from [socketUrl].
  static String namespaceUrl(String socketUrl) {
    final trimmed = socketUrl.endsWith('/')
        ? socketUrl.substring(0, socketUrl.length - 1)
        : socketUrl;
    return '$trimmed/v1';
  }

  @override
  RealtimeConnectionState get currentState => _currentState;

  @override
  Stream<RealtimeConnectionState> get connectionState =>
      _connectionStateController.stream;

  @override
  Stream<NearbyChangedEvent> get nearbyChanged =>
      _nearbyChangedController.stream;

  @override
  Stream<IntentUpdatedEvent> get intentUpdated =>
      _intentUpdatedController.stream;

  @override
  Stream<RequestIncomingEvent> get requestIncoming =>
      _requestIncomingController.stream;

  @override
  Stream<RequestUpdatedEvent> get requestUpdated =>
      _requestUpdatedController.stream;

  @override
  Stream<GroupUpdatedEvent> get groupUpdated => _groupUpdatedController.stream;

  @override
  Stream<MessageCreatedEvent> get messageCreated =>
      _messageCreatedController.stream;

  @override
  Stream<NotificationCreatedEvent> get notificationCreated =>
      _notificationCreatedController.stream;

  @override
  Stream<SessionRevokedEvent> get sessionRevoked =>
      _sessionRevokedController.stream;

  @override
  Stream<void> get onConnected => _onConnectedController.stream;

  @override
  Stream<void> get unauthenticated => _unauthenticatedController.stream;

  @override
  Stream<void> get appCheckFailed => _appCheckFailedController.stream;

  @override
  Future<void> connect() async {
    if (_disposed || _currentState == RealtimeConnectionState.connected) return;

    final generation = ++_connectGeneration;
    _setState(RealtimeConnectionState.connecting);

    final (idToken, appCheck) = await _readAuthTokens();

    if (_disposed || generation != _connectGeneration) return;
    if (idToken == null || idToken.isEmpty) {
      _setState(RealtimeConnectionState.disconnected);
      return;
    }

    _pendingAuth = <String, Object?>{'token': idToken, 'appCheck': appCheck};
    _ensureSocket().connect();
  }

  @override
  void disconnect() {
    if (_disposed) return;
    _connectGeneration++;
    _pendingAuth = null;
    _unauthenticatedRetried = false;
    _appCheckFailures = 0;
    _socket?.disconnect();
    _setState(RealtimeConnectionState.disconnected);
  }

  /// Releases streams and disposes the underlying socket.
  @override
  @disposeMethod
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _connectGeneration++;
    _pendingAuth = null;
    _socket?.dispose();
    _socket = null;
    await Future.wait(<Future<void>>[
      _connectionStateController.close(),
      _nearbyChangedController.close(),
      _intentUpdatedController.close(),
      _requestIncomingController.close(),
      _requestUpdatedController.close(),
      _groupUpdatedController.close(),
      _messageCreatedController.close(),
      _notificationCreatedController.close(),
      _sessionRevokedController.close(),
      _onConnectedController.close(),
      _unauthenticatedController.close(),
      _appCheckFailedController.close(),
    ]);
  }

  RealtimeSocket _ensureSocket() {
    final existing = _socket;
    if (existing != null) return existing;

    final socket = _socketFactory.create(_namespaceUrl)
      ..setAuthFn(_handleAuthRequest)
      ..onConnect((_) {
        if (_disposed) return;
        _unauthenticatedRetried = false;
        _appCheckFailures = 0;
        _setState(RealtimeConnectionState.connected);
        _onConnectedController.add(null);
      })
      ..onDisconnect((_) {
        if (_disposed) return;
        _setState(RealtimeConnectionState.disconnected);
      })
      ..onConnectError((err) {
        if (_disposed) return;
        _handleConnectError(err);
      })
      ..on(RtEventNameValue.nearbyChanged.value, (raw) {
        _dispatchEvent(
          raw,
          NearbyChangedEvent.fromJson,
          (e) => e.eventId,
          _nearbyChangedController,
        );
      })
      ..on(RtEventNameValue.intentUpdated.value, (raw) {
        _dispatchEvent(
          raw,
          IntentUpdatedEvent.fromJson,
          (e) => e.eventId,
          _intentUpdatedController,
        );
      })
      ..on(RtEventNameValue.requestIncoming.value, (raw) {
        _dispatchEvent(
          raw,
          RequestIncomingEvent.fromJson,
          (e) => e.eventId,
          _requestIncomingController,
        );
      })
      ..on(RtEventNameValue.requestUpdated.value, (raw) {
        _dispatchEvent(
          raw,
          RequestUpdatedEvent.fromJson,
          (e) => e.eventId,
          _requestUpdatedController,
        );
      })
      ..on(RtEventNameValue.groupUpdated.value, (raw) {
        _dispatchEvent(
          raw,
          GroupUpdatedEvent.fromJson,
          (e) => e.eventId,
          _groupUpdatedController,
        );
      })
      ..on(RtEventNameValue.messageCreated.value, (raw) {
        _dispatchEvent(
          raw,
          MessageCreatedEvent.fromJson,
          (e) => e.eventId,
          _messageCreatedController,
        );
      })
      ..on(RtEventNameValue.notificationCreated.value, (raw) {
        _dispatchEvent(
          raw,
          NotificationCreatedEvent.fromJson,
          (e) => e.eventId,
          _notificationCreatedController,
        );
      })
      ..on(RtEventNameValue.sessionRevoked.value, (raw) {
        _dispatchEvent(
          raw,
          SessionRevokedEvent.fromJson,
          (e) => e.eventId,
          _sessionRevokedController,
        );
      });

    return _socket = socket;
  }

  void _dispatchEvent<T>(
    Object? raw,
    T Function(Map<String, Object?> json) fromJson,
    String Function(T event) eventIdOf,
    StreamController<T> controller,
  ) {
    if (_disposed || raw is! Map) return;
    try {
      final event = fromJson(Map<String, Object?>.from(raw));
      if (!_dedupe.checkAndAdd(eventIdOf(event))) return;
      controller.add(event);
    } on Object catch (error) {
      // Drop malformed payloads without logging payload contents.
      if (kDebugMode) {
        debugPrint(
          'Dropped malformed realtime event ($T): ${error.runtimeType}',
        );
      }
    }
  }

  void _setState(RealtimeConnectionState next) {
    if (_disposed || _currentState == next) return;
    _currentState = next;
    _connectionStateController.add(next);
  }

  void _handleAuthRequest(void Function(Map<String, Object?> auth) callback) {
    final pending = _pendingAuth;
    if (pending != null) {
      _pendingAuth = null;
      callback(pending);
      return;
    }
    unawaited(_supplyFreshAuth(callback));
  }

  Future<void> _supplyFreshAuth(
    void Function(Map<String, Object?> auth) callback,
  ) async {
    final (idToken, appCheck) = await _readAuthTokens();
    if (_disposed) return;
    callback(<String, Object?>{'token': idToken, 'appCheck': appCheck});
  }

  void _handleConnectError(Object? err) {
    final code = _extractConnectErrorCode(err);
    switch (code) {
      case 'UNAUTHENTICATED':
        if (_unauthenticatedRetried) {
          _stopReconnecting();
          _unauthenticatedController.add(null);
        } else {
          _unauthenticatedRetried = true;
          unawaited(
            _retryWithFreshTokens(
              forceRefreshIdToken: true,
              emitUnauthenticatedOnFail: true,
            ),
          );
        }
      case 'TOKEN_EXPIRED':
        unawaited(_retryWithFreshTokens(forceRefreshIdToken: true));
      case 'APP_CHECK_FAILED':
        _appCheckFailures++;
        if (_appCheckFailures >= 3) {
          _stopReconnecting();
          _appCheckFailedController.add(null);
        } else {
          unawaited(_retryWithFreshTokens(forceRefreshIdToken: false));
        }
      case 'ACCOUNT_SUSPENDED':
        _stopReconnecting();
        _emitSyntheticRevoked(RtSessionRevokedReason.suspended, 'suspended');
      case 'ACCOUNT_DELETED':
        _stopReconnecting();
        _emitSyntheticRevoked(RtSessionRevokedReason.deleted, 'deleted');
      case 'TOO_MANY_CONNECTIONS':
      case 'THROTTLED':
      default:
        // Normal Socket.IO backoff continues; surface disconnected state.
        _setState(RealtimeConnectionState.disconnected);
    }
  }

  void _stopReconnecting() {
    _connectGeneration++;
    _pendingAuth = null;
    _socket?.disconnect();
    _setState(RealtimeConnectionState.disconnected);
  }

  Future<void> _retryWithFreshTokens({
    required bool forceRefreshIdToken,
    bool emitUnauthenticatedOnFail = false,
  }) async {
    final generation = ++_connectGeneration;
    _pendingAuth = null;
    _socket?.disconnect();
    _setState(RealtimeConnectionState.connecting);

    final (idToken, appCheck) = await _readAuthTokens(
      forceRefreshIdToken: forceRefreshIdToken,
    );
    if (_disposed || generation != _connectGeneration) return;
    if (idToken == null || idToken.isEmpty) {
      _setState(RealtimeConnectionState.disconnected);
      if (emitUnauthenticatedOnFail) {
        _unauthenticatedController.add(null);
      }
      return;
    }

    _pendingAuth = <String, Object?>{'token': idToken, 'appCheck': appCheck};
    _ensureSocket().connect();
  }

  void _emitSyntheticRevoked(RtSessionRevokedReason reason, String tag) {
    _sessionRevokedController.add(
      SessionRevokedEvent(
        eventId: 'connect_error:$tag:${DateTime.now().microsecondsSinceEpoch}',
        v: RtEnvelopeV.field1,
        sentAt: DateTime.now().toUtc(),
        data: RtSessionRevoked(reason: reason),
      ),
    );
  }

  Future<(String?, String?)> _readAuthTokens({
    bool forceRefreshIdToken = false,
  }) => (
    _safeRead(() => _authProvider.idToken(forceRefresh: forceRefreshIdToken)),
    _safeRead(_authProvider.appCheckToken),
  ).wait;

  static String? _extractConnectErrorCode(Object? err) {
    if (err is Map) {
      final data = err['data'];
      if (data is Map) {
        final code = data['code'];
        if (code is String && code.isNotEmpty) return code;
      }
      final code = err['code'];
      if (code is String && code.isNotEmpty) return code;
      final message = err['message'];
      if (message is String && message.isNotEmpty) return message;
    }
    if (err is String && err.isNotEmpty) return err;
    return null;
  }

  static Future<String?> _safeRead(Future<String?> Function() reader) async {
    try {
      return await reader();
    } on Object {
      return null;
    }
  }
}
