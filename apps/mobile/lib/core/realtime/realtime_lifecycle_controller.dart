import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';

/// Reports whether the user is signed in and has completed onboarding, so the
/// realtime client may open a socket on app resume.
abstract interface class RealtimeSessionGate {
  /// Returns `true` when the app is ready to maintain a realtime connection.
  Future<bool> canConnect();
}

/// Default [RealtimeSessionGate]: always allows a reconnect on resume.
///
/// `RealtimeScope` registers the lifecycle observer only while the session is
/// `SessionReady` and removes it on sign-out, so a resume can only reach
/// this gate for a signed-in user. The server handshake re-checks the token,
/// revocation and account status on every connect.
@LazySingleton(as: RealtimeSessionGate)
class DefaultRealtimeSessionGate implements RealtimeSessionGate {
  /// Creates a [DefaultRealtimeSessionGate].
  const new();

  @override
  Future<bool> canConnect() async => true;
}

/// Coordinates [RealtimeClient] with app foreground/background transitions,
/// token revocation, and [ServerStatusCubit].
@lazySingleton
class RealtimeLifecycleController with WidgetsBindingObserver {
  /// Creates a [RealtimeLifecycleController].
  new({
    required this._client,
    required this._authProvider,
    required this._sessionGate,
    required this._serverStatusCubit,
  }) {
    _connectionSub = _client.connectionState.listen(
      _serverStatusCubit.onSocketStateChanged,
    );
    _revokedSub = _client.sessionRevoked.listen(_onSessionRevoked);
  }

  /// Grace period before disconnecting after the app enters the background.
  static const Duration pauseDisconnectDelay = Duration(seconds: 10);

  final RealtimeClient _client;
  final RealtimeAuthProvider _authProvider;
  final RealtimeSessionGate _sessionGate;
  final ServerStatusCubit _serverStatusCubit;

  final StreamController<RtSessionRevokedReasonValue>
  _sessionStoppedController =
      StreamController<RtSessionRevokedReasonValue>.broadcast();

  StreamSubscription<RealtimeConnectionState>? _connectionSub;
  StreamSubscription<SessionRevokedEvent>? _revokedSub;
  Timer? _pauseTimer;
  bool _permanentlyStopped = false;
  bool _disposed = false;

  /// Emits when `session.revoked` stops the connection for `suspended`,
  /// `deleted`, or `replaced`.
  Stream<RtSessionRevokedReasonValue> get sessionStopped =>
      _sessionStoppedController.stream;

  /// Whether a terminal revocation (`suspended` or `deleted`) has disabled
  /// future reconnects.
  bool get isPermanentlyStopped => _permanentlyStopped;

  /// Allows reconnects again. Called when a session starts: the stop of an
  /// earlier account must not outlive it (e.g. sign-up after a deletion).
  void sessionStarted() => _permanentlyStopped = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_disposed) return;
    switch (state) {
      case AppLifecycleState.resumed:
        _cancelPauseTimer();
        unawaited(_connectIfEligible());
      case AppLifecycleState.paused:
        _pauseTimer ??= Timer(pauseDisconnectDelay, _client.disconnect);
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        break;
    }
  }

  /// Releases timers, subscriptions, and streams.
  @disposeMethod
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _cancelPauseTimer();
    await _connectionSub?.cancel();
    await _revokedSub?.cancel();
    await _sessionStoppedController.close();
  }

  Future<void> _connectIfEligible() async {
    if (_disposed || _permanentlyStopped) return;
    if (!await _sessionGate.canConnect()) return;
    if (_disposed || _permanentlyStopped) return;
    await _client.connect();
  }

  void _onSessionRevoked(SessionRevokedEvent event) {
    if (_disposed) return;
    switch (event.data.reason) {
      case RtSessionRevokedReasonKnown(:final value):
        switch (value) {
          case RtSessionRevokedReasonValue.tokenExpired:
            unawaited(_refreshAndReconnect());
          case RtSessionRevokedReasonValue.suspended:
          case RtSessionRevokedReasonValue.deleted:
            _permanentlyStopped = true;
            _cancelPauseTimer();
            _client.disconnect();
            _sessionStoppedController.add(value);
          case RtSessionRevokedReasonValue.replaced:
            _cancelPauseTimer();
            _client.disconnect();
            _sessionStoppedController.add(value);
        }
      case RtSessionRevokedReasonUnknown():
        _cancelPauseTimer();
        _client.disconnect();
    }
  }

  Future<void> _refreshAndReconnect() async {
    _client.disconnect();
    try {
      await _authProvider.idToken(forceRefresh: true);
    } on Object {
      // If refresh fails, connect() will observe the missing/stale token.
    }
    if (_disposed || _permanentlyStopped) return;
    await _client.connect();
  }

  void _cancelPauseTimer() {
    _pauseTimer?.cancel();
    _pauseTimer = null;
  }
}
