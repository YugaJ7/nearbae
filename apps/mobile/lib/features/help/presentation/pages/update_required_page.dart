import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/platform/link_launcher.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Shown instead of the app when the server refuses this version (426).
class UpdateRequiredPage extends StatelessWidget {
  /// Creates an [UpdateRequiredPage].
  const new({required this.launcher, super.key});

  /// Opens the store listing.
  final LinkLauncher launcher;

  Future<void> _update(BuildContext context) async {
    if (await launcher.openStoreListing() || !context.mounted) return;
    NbSnackBar.show(context, context.l10n.update_required_failed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ScreenScaffold(
      isScrollable: false,
      body: Padding(
        padding: const EdgeInsets.only(bottom: NbSpacing.lg),
        child: StateScreen(
          icon: NbIcons.refreshCw,
          title: l10n.update_required_title,
          body: l10n.update_required_body,
          primaryLabel: l10n.update_required_action,
          onPrimary: () => unawaited(_update(context)),
        ),
      ),
    );
  }
}
