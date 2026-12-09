import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_divider.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Settings list row: icon, title, subtitle and a trailing arrow or control
/// (SPEC §9.5). Destructive rows use `text/danger`.
class SettingsRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    super.key,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.isDestructive = false,
    this.showDivider = true,
  });

  final NbIcons icon;
  final String title;
  final String? subtitle;

  /// Tapping the row; ignored when [trailing] handles input itself.
  final VoidCallback? onTap;

  /// Replaces the arrow, for example an `NbToggle`.
  final Widget? trailing;
  final bool isDestructive;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final sub = subtitle;
    final tint = isDestructive ? c.textDanger : c.iconPrimary;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: NbSpacing.lg),
      child: Row(
        children: [
          NbIcon(icon, color: tint),
          const SizedBox(width: NbSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: t.bodyStrong.copyWith(
                    color: isDestructive ? c.textDanger : c.textPrimary,
                  ),
                ),
                if (sub != null) ...[
                  const SizedBox(height: NbSpacing.xxs),
                  Text(sub, style: t.bodyDefault.copyWith(color: c.textMuted)),
                ],
              ],
            ),
          ),
          const SizedBox(width: NbSpacing.md),
          trailing ?? NbIcon(NbIcons.arrowRight, color: c.iconPrimary),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (trailing == null && onTap != null)
          Semantics(
            button: true,
            child: NbPressable(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: NbSizes.minTapTarget,
                ),
                child: row,
              ),
            ),
          )
        else
          row,
        if (showDivider) const NbDivider(),
      ],
    );
  }
}
