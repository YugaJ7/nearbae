import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/platform/link_launcher.dart';
import 'package:nearbae/core/widgets/sub_page_header.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Links to the public repository and the licences of bundled packages.
class OpenSourcePage extends StatelessWidget {
  /// Creates an [OpenSourcePage].
  const new({required this.launcher, super.key});

  /// Opens the repository.
  final LinkLauncher launcher;

  Future<void> _openRepository(BuildContext context) async {
    if (await launcher.openWeb(AppContact.repositoryUrl) || !context.mounted) {
      return;
    }
    NbSnackBar.show(context, context.l10n.common_open_failed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ScreenScaffold(
      header: SubPageHeader(
        title: l10n.open_source_title,
        fallbackRoute: AppRoutes.profile,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SubPageIntro(
            title: l10n.open_source_heading,
            body: l10n.open_source_body,
          ),
          const SizedBox(height: NbSpacing.sm),
          SettingsRow(
            icon: NbIcons.code,
            title: l10n.open_source_github,
            subtitle: l10n.open_source_github_subtitle,
            onTap: () => unawaited(_openRepository(context)),
          ),
          SettingsRow(
            icon: NbIcons.fileText,
            title: l10n.open_source_licences,
            subtitle: l10n.open_source_licences_subtitle,
            showDivider: false,
            onTap: () => showLicensePage(
              context: context,
              applicationName: l10n.app_title,
            ),
          ),
        ],
      ),
    );
  }
}
