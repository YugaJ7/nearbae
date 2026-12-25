import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/platform/link_launcher.dart';
import 'package:nearbae/core/platform/support_mail.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Shown instead of the app while the account is suspended. The user can
/// contact support, delete the account or log out. Coming back to the app
/// checks whether support has lifted the suspension.
class AccountSuspendedPage extends StatefulWidget {
  /// Creates an [AccountSuspendedPage].
  const new({required this.launcher, super.key});

  /// Opens the support email.
  final LinkLauncher launcher;

  @override
  State<AccountSuspendedPage> createState() => _AccountSuspendedPageState();
}

class _AccountSuspendedPageState extends State<AccountSuspendedPage> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _checkAgain);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _checkAgain() {
    // Not while the delete page is open on top.
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    context.read<SessionBloc>().add(const SessionRetryRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ScreenScaffold(
      isScrollable: false,
      body: StateScreen(
        icon: NbIcons.lock,
        title: l10n.suspended_title,
        body: l10n.suspended_body(AppContact.supportEmail),
      ),
      bottomActions: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NbButton(
            label: l10n.help_contact,
            onPressed: () => unawaited(
              emailSupportOrExplain(
                context,
                widget.launcher,
                subject: l10n.suspended_subject,
              ),
            ),
          ),
          const SizedBox(height: NbSpacing.md),
          NbButton(
            label: l10n.profile_logout,
            variant: NbButtonVariant.secondary,
            onPressed: () => context.read<SessionBloc>().add(
              const SessionSignOutRequested(),
            ),
          ),
          const SizedBox(height: NbSpacing.sm),
          NbButton(
            label: l10n.delete_account_confirm,
            variant: NbButtonVariant.text,
            isDestructive: true,
            onPressed: () => unawaited(context.push(AppRoutes.deleteAccount)),
          ),
        ],
      ),
    );
  }
}
