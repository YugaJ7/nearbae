import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';

/// Listens to [RealtimeClient.requestIncoming] while mounted and pushes the
/// incoming request screen (`/requests/incoming/{requestId}`).
class IncomingRequestListener extends StatefulWidget {
  /// Creates an [IncomingRequestListener].
  const new({required this.child, super.key, this.realtimeClient});

  /// Subtree wrapped by this listener.
  final Widget child;

  /// Optional [RealtimeClient] override for tests.
  final RealtimeClient? realtimeClient;

  @override
  State<IncomingRequestListener> createState() =>
      _IncomingRequestListenerState();
}

class _IncomingRequestListenerState extends State<IncomingRequestListener> {
  StreamSubscription<RequestIncomingEvent>? _subscription;
  String? _lastPushedRequestId;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void didUpdateWidget(covariant IncomingRequestListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.realtimeClient != widget.realtimeClient) {
      unawaited(_subscription?.cancel());
      _subscription = null;
      _subscribe();
    }
  }

  void _subscribe() {
    final client =
        widget.realtimeClient ??
        (getIt.isRegistered<RealtimeClient>() ? getIt<RealtimeClient>() : null);
    if (client == null) return;
    _subscription = client.requestIncoming.listen((event) {
      if (!mounted) return;
      final id = event.data.requestId.value;
      if (id.isEmpty || id == _lastPushedRequestId) return;
      _lastPushedRequestId = id;
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        unawaited(router.push('/requests/incoming/${Uri.encodeComponent(id)}'));
      }
    });
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
