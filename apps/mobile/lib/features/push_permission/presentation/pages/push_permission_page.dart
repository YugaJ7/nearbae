import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Rationale screen shown once after onboarding to request notification
/// permission (ADR 0032 #10).
class PushPermissionPage extends StatelessWidget {
  /// Creates a [PushPermissionPage].
  const new({required this.onAllow, required this.onNotNow, super.key});

  /// Called when the user taps "Allow notifications".
  final VoidCallback onAllow;

  /// Called when the user taps "Not now".
  final VoidCallback onNotNow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.nbColors;
    final text = context.nbText;

    return ScreenScaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: NbSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NbIconBadge(icon: NbIcons.bell, iconColor: colors.brandBlue),
            const SizedBox(height: NbSpacing.xl),
            Semantics(
              header: true,
              child: Text(
                l10n.push_permission_title,
                style: text.displayScreen.copyWith(color: colors.textPrimary),
              ),
            ),
            const SizedBox(height: NbSpacing.sm),
            Text(
              l10n.push_permission_body,
              style: text.bodyDefault.copyWith(color: colors.textMuted),
            ),
          ],
        ),
      ),
      bottomActions: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NbButton(label: l10n.push_permission_allow, onPressed: onAllow),
          const SizedBox(height: NbSpacing.sm),
          NbButton(
            label: l10n.push_permission_not_now,
            variant: NbButtonVariant.text,
            onPressed: onNotNow,
          ),
        ],
      ),
    );
  }
}
