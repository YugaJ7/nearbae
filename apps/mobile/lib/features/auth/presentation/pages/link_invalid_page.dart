import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Presentation-only screen shown when an email sign-in link is expired or
/// invalid.
class LinkInvalidPage extends StatelessWidget {
  /// Creates a [LinkInvalidPage] that calls [onSendNewLink] when the user
  /// requests a fresh sign-in link.
  const new({
    required this.onSendNewLink,
    super.key,
  });

  /// Called when the user taps Send a new link.
  final VoidCallback onSendNewLink;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return PopScope(
      child: ScreenScaffold(
        isScrollable: false,
        body: StateScreen(
          title: l10n.auth_link_invalid_title,
          body: l10n.auth_link_invalid_body,
        ),
        bottomActions: NbButton(
          label: l10n.auth_link_invalid_resend,
          onPressed: onSendNewLink,
        ),
      ),
    );
  }
}
