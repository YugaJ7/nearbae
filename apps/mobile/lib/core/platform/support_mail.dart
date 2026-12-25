import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/platform/link_launcher.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Starts an email to support, or shows the address when no app can send it.
Future<void> emailSupportOrExplain(
  BuildContext context,
  LinkLauncher launcher, {
  required String subject,
}) async {
  if (await launcher.emailSupport(subject: subject) || !context.mounted) {
    return;
  }
  NbSnackBar.show(
    context,
    context.l10n.help_no_mail_app(AppContact.supportEmail),
  );
}
