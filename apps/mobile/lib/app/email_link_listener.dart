import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/pending_invite_cubit.dart';

/// Listens to the initial and incoming deep links on a single shared stream,
/// storing valid `/join/<CODE>` invite links in [pendingInviteCubit] and
/// forwarding all other links to [emailLinkCubit].
///
/// Cancels the stream subscription on dispose. Never logs link URIs.
class EmailLinkListener extends StatefulWidget {
  /// Creates an [EmailLinkListener].
  const new({
    required this.appLinks,
    required this.emailLinkCubit,
    required this.child,
    this.pendingInviteCubit,
    super.key,
  });

  /// Deep-link source (injectable for tests).
  final AppLinks appLinks;

  /// Cubit receiving incoming email sign-in URIs.
  final EmailLinkCubit emailLinkCubit;

  /// Optional cubit receiving valid `/join/<CODE>` invite links.
  final PendingInviteCubit? pendingInviteCubit;

  /// Child widget rendered below this listener.
  final Widget child;

  @override
  State<EmailLinkListener> createState() => _EmailLinkListenerState();
}

class _EmailLinkListenerState extends State<EmailLinkListener> {
  StreamSubscription<Uri>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = widget.appLinks.uriLinkStream.listen(_handleUri);
    unawaited(_handleInitialLink());
  }

  Future<void> _handleInitialLink() async {
    final Uri? uri;
    try {
      uri = await widget.appLinks.getInitialLink();
    } on Object {
      return; // No launch link available; the stream still delivers later ones.
    }
    if (!mounted || uri == null) return;
    _handleUri(uri);
  }

  void _handleUri(Uri uri) {
    if (!mounted) return;
    if (widget.pendingInviteCubit?.handleUri(uri) ?? false) return;
    unawaited(widget.emailLinkCubit.handle(uri));
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
