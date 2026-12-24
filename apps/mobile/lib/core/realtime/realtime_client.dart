import 'package:injectable/injectable.dart';
import 'package:nearbae/core/network/auth_interceptor.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';

/// Supplies Firebase ID and App Check tokens for the Socket.IO handshake.
///
/// Implementations must never log the tokens they return.
abstract interface class RealtimeAuthProvider {
  /// Returns the signed-in user's Firebase ID token, or `null` if signed out.
  Future<String?> idToken({bool forceRefresh = false});

  /// Returns a Firebase App Check token, or `null` if unavailable.
  Future<String?> appCheckToken();
}

/// Bridges the existing core [RequestCredentials] to [RealtimeAuthProvider].
@LazySingleton(as: RealtimeAuthProvider)
class CredentialsRealtimeAuthProvider implements RealtimeAuthProvider {
  /// Creates a [CredentialsRealtimeAuthProvider].
  const new(this._credentials);

  final RequestCredentials _credentials;

  @override
  Future<String?> idToken({bool forceRefresh = false}) =>
      _credentials.idToken(forceRefresh: forceRefresh);

  @override
  Future<String?> appCheckToken() => _credentials.appCheckToken();
}

/// Abstract interface for the app's realtime (Socket.IO) client.
abstract interface class RealtimeClient {
  /// Connects to the `/v1` Socket.IO namespace with current auth credentials.
  Future<void> connect();

  /// Disconnects from the Socket.IO server.
  void disconnect();

  /// Current connection state.
  RealtimeConnectionState get currentState;

  /// Stream of connection state transitions.
  Stream<RealtimeConnectionState> get connectionState;

  /// Stream of deduplicated `nearby.changed` events.
  Stream<NearbyChangedEvent> get nearbyChanged;

  /// Stream of deduplicated `intent.updated` events.
  Stream<IntentUpdatedEvent> get intentUpdated;

  /// Stream of deduplicated `request.incoming` events.
  Stream<RequestIncomingEvent> get requestIncoming;

  /// Stream of deduplicated `request.updated` events.
  Stream<RequestUpdatedEvent> get requestUpdated;

  /// Stream of deduplicated `group.updated` events.
  Stream<GroupUpdatedEvent> get groupUpdated;

  /// Stream of deduplicated `message.created` events.
  Stream<MessageCreatedEvent> get messageCreated;

  /// Stream of deduplicated `notification.created` events.
  Stream<NotificationCreatedEvent> get notificationCreated;

  /// Stream of deduplicated `session.revoked` events.
  Stream<SessionRevokedEvent> get sessionRevoked;

  /// Emits once on every successful connect so listeners can resync snapshots.
  Stream<void> get onConnected;

  /// Emits when authentication fails unrecoverably (e.g. `UNAUTHENTICATED`
  /// persists after a forced token refresh) so the app can route to sign-in.
  Stream<void> get unauthenticated;

  /// Emits when App Check fails repeatedly (`APP_CHECK_FAILED` 3 times) and
  /// reconnection is stopped.
  Stream<void> get appCheckFailed;

  /// Releases streams and underlying socket resources.
  Future<void> dispose();
}
