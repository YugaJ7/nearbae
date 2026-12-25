import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/platform/link_launcher.dart';
import 'package:nearbae/core/platform/support_mail.dart';
import 'package:nearbae/core/widgets/sub_page_header.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Tips for safe handovers and the way to reach support.
class HelpSafetyPage extends StatelessWidget {
  /// Creates a [HelpSafetyPage].
  const new({required this.launcher, super.key});

  /// Opens the support email.
  final LinkLauncher launcher;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tips = <(NbIcons, String, String)>[
      (NbIcons.mapPin, l10n.help_tip_meet_title, l10n.help_tip_meet_body),
      (NbIcons.creditCard, l10n.help_tip_pay_title, l10n.help_tip_pay_body),
      (NbIcons.lock, l10n.help_tip_privacy_title, l10n.help_tip_privacy_body),
      (
        NbIcons.shieldCheck,
        l10n.help_tip_report_title,
        l10n.help_tip_report_body,
      ),
    ];

    return ScreenScaffold(
      header: SubPageHeader(
        title: l10n.help_title,
        fallbackRoute: AppRoutes.profile,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SubPageIntro(title: l10n.help_heading),
          const SizedBox(height: NbSpacing.sm),
          for (final (icon, title, body) in tips)
            SettingsRow(
              icon: icon,
              title: title,
              subtitle: body,
              trailing: const SizedBox.shrink(),
            ),
          const SizedBox(height: NbSpacing.lg),
          NbSystemMessage(
            text: l10n.help_emergency,
            icon: NbIcons.triangleAlert,
            tone: NbSystemMessageTone.warning,
          ),
        ],
      ),
      bottomActions: NbButton(
        label: l10n.help_contact,
        onPressed: () => unawaited(
          emailSupportOrExplain(
            context,
            launcher,
            subject: l10n.help_contact_subject,
          ),
        ),
      ),
    );
  }
}
