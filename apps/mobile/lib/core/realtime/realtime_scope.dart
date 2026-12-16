import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/config/app_contact.dart';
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
/// Also handles [RealtimeLifecycleController.sessionStopped] by signing out via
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
  bool _attached = false;

  @override
  void initState() {
    super.initState();
    _stoppedSub = widget.lifecycleController.sessionStopped.listen(
      _onSessionStopped,
    );
    _syncForSession(context.read<SessionBloc>().state);
  }

  @override
  void dispose() {
    unawaited(_stoppedSub?.cancel());
    _stoppedSub = null;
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
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger != null) {
      final l10n = context.l10n;
      final message = switch (reason) {
        RtSessionRevokedReasonValue.suspended => l10n.error_account_suspended(
          AppContact.supportEmail,
        ),
        RtSessionRevokedReasonValue.deleted => l10n.error_account_deleted,
        RtSessionRevokedReasonValue.replaced ||
        RtSessionRevokedReasonValue.tokenExpired => l10n.error_unauthenticated,
      };
      NbSnackBar.show(context, message);
    }
    context.read<SessionBloc>().add(const SessionSignOutRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SessionBloc, SessionState>(
      listener: (_, state) => _syncForSession(state),
      child: widget.child,
    );
  }
}
