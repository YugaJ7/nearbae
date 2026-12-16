import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/network/server_status_listener.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';

/// Whether the API is answering (SPEC §3 cold start, ADR 0009).
enum ServerStatus {
  /// Requests complete normally.
  online,

  /// A request is slow or being retried: show "Connecting to Nearbae…".
  waking,

  /// Retries ran out: show the server-unavailable state.
  unreachable,
}

/// Global cubit driven by the network and realtime layers; pages show a
/// non-blocking banner while [ServerStatus.waking].
@lazySingleton
class ServerStatusCubit extends Cubit<ServerStatus>
    implements ServerStatusListener {
  /// Creates a [ServerStatusCubit].
  new() : super(ServerStatus.online);

  /// Delay before showing the connecting banner while the socket is offline.
  static const Duration socketConnectingDelay = Duration(seconds: 5);

  Timer? _socketDisconnectTimer;

  /// Updates the cubit from the realtime socket's [RealtimeConnectionState].
  ///
  /// After [socketConnectingDelay] without a connection, transitions from
  /// [ServerStatus.online] to [ServerStatus.waking]. Cancels the timer and
  /// returns to [ServerStatus.online] once connected.
  void onSocketStateChanged(RealtimeConnectionState socketState) {
    if (isClosed) return;
    if (socketState == RealtimeConnectionState.connected) {
      _cancelSocketTimer();
      serverHealthy();
      return;
    }

    _socketDisconnectTimer ??= Timer(socketConnectingDelay, () {
      _socketDisconnectTimer = null;
      if (!isClosed && state == ServerStatus.online) {
        serverSlow();
      }
    });
  }

  @override
  void serverSlow() => _emitIfOpen(ServerStatus.waking);

  @override
  void serverHealthy() {
    _cancelSocketTimer();
    _emitIfOpen(ServerStatus.online);
  }

  @override
  void serverUnreachable() => _emitIfOpen(ServerStatus.unreachable);

  void _cancelSocketTimer() {
    _socketDisconnectTimer?.cancel();
    _socketDisconnectTimer = null;
  }

  void _emitIfOpen(ServerStatus status) {
    if (!isClosed) emit(status);
  }

  @override
  Future<void> close() {
    _cancelSocketTimer();
    return super.close();
  }
}
