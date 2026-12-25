import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';
import 'package:nearbae/core/realtime/realtime_lifecycle_controller.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Connects [RealtimeClient] and registers [RealtimeLifecycleController] as a
/// [WidgetsBindingObserver] once [SessionBloc] is [SessionReady], disconnecting
/// and removing the observer on sign-out or disposal.
///
/// Also handles [RealtimeLifecycleController.sessionStopped]: a suspended
/// account gets [SessionSuspended], everything else signs out via
/// [SessionSignOutRequested].
class RealtimeScope extends StatefulWidget {
  /// Creates a [RealtimeScope].
  const new({
    required this.realtimeClient,
    required this.lifecycleController,
    required this.child,
    super.key,
  });

  /// Socket.IO client managed for the active session.
  final RealtimeClient realtimeClient;

  /// Lifecycle observer coordinating background disconnect and revocation.
  final RealtimeLifecycleController lifecycleController;

  /// Descendant subtree.
  final Widget child;

  @override
  State<RealtimeScope> createState() => _RealtimeScopeState();
}

class _RealtimeScopeState extends State<RealtimeScope> {
  StreamSubscription<RtSessionRevokedReasonValue>? _stoppedSub;
  StreamSubscription<void>? _unauthenticatedSub;
  bool _attached = false;

  @override
  void initState() {
    super.initState();
    _stoppedSub = widget.lifecycleController.sessionStopped.listen(
      _onSessionStopped,
    );
    // Could also be a failed token refresh while offline, so ask the API
    // instead of signing out right away.
    _unauthenticatedSub = widget.realtimeClient.unauthenticated.listen((_) {
      if (!mounted) return;
      context.read<SessionBloc>().add(const SessionRefreshRequested());
    });
    _syncForSession(context.read<SessionBloc>().state);
  }

  @override
  void dispose() {
    unawaited(_stoppedSub?.cancel());
    _stoppedSub = null;
    unawaited(_unauthenticatedSub?.cancel());
    _unauthenticatedSub = null;
    _detach();
    super.dispose();
  }

  void _syncForSession(SessionState sessionState) {
    if (sessionState is SessionReady) {
      _attach();
    } else {
      _detach();
    }
  }

  void _attach() {
    if (_attached) return;
    _attached = true;
    widget.lifecycleController.sessionStarted();
    WidgetsBinding.instance.addObserver(widget.lifecycleController);
    unawaited(widget.realtimeClient.connect());
  }

  void _detach() {
    if (!_attached) return;
    _attached = false;
    WidgetsBinding.instance.removeObserver(widget.lifecycleController);
    widget.realtimeClient.disconnect();
  }

  void _onSessionStopped(RtSessionRevokedReasonValue reason) {
    if (!mounted) return;
    final session = context.read<SessionBloc>();
    if (reason == RtSessionRevokedReasonValue.suspended) {
      // Stays signed in to Firebase: the suspended screen explains it and
      // still offers account deletion.
      session.add(const SessionSuspended());
      return;
    }
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger != null) {
      final l10n = context.l10n;
      final message = switch (reason) {
        RtSessionRevokedReasonValue.deleted => l10n.error_account_deleted,
        RtSessionRevokedReasonValue.suspended ||
        RtSessionRevokedReasonValue.replaced ||
        RtSessionRevokedReasonValue.tokenExpired => l10n.error_unauthenticated,
      };
      NbSnackBar.show(context, message);
    }
    session.add(const SessionSignOutRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SessionBloc, SessionState>(
      listener: (_, state) => _syncForSession(state),
      child: widget.child,
    );
  }
}
