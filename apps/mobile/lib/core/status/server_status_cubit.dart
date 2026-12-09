import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/network/server_status_listener.dart';

/// Whether the API is answering (SPEC §3 cold start, ADR 0009).
enum ServerStatus {
  /// Requests complete normally.
  online,

  /// A request is slow or being retried: show "Connecting to Nearbae…".
  waking,

  /// Retries ran out: show the server-unavailable state.
  unreachable,
}

/// Global cubit driven by the network layer; pages show a non-blocking
/// banner while [ServerStatus.waking].
@lazySingleton
class ServerStatusCubit extends Cubit<ServerStatus>
    implements ServerStatusListener {
  new() : super(ServerStatus.online);

  @override
  void serverSlow() => _emitIfOpen(ServerStatus.waking);

  @override
  void serverHealthy() => _emitIfOpen(ServerStatus.online);

  @override
  void serverUnreachable() => _emitIfOpen(ServerStatus.unreachable);

  void _emitIfOpen(ServerStatus status) {
    if (!isClosed) emit(status);
  }
}
