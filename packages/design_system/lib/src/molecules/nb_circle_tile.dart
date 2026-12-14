import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_badge.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Tappable circle selection card: 48-px tinted icon tile, title, subtitle,
/// optional badge and trailing chevron.
class NbCircleTile extends StatelessWidget {
  /// Creates an [NbCircleTile].
  const new({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.badge,
    this.badgeTone = NbBadgeTone.info,
    this.iconColor,
    this.onTap,
    this.semanticLabel,
    super.key,
  });

  /// Icon displayed inside the 48-px tinted box.
  final NbIcons icon;

  /// Optional colour override for [icon]; defaults to `icon/primary`.
  final Color? iconColor;

  /// Primary circle title (for example "Hostel C").
  final String title;

  /// Supporting line below the title.
  final String subtitle;

  /// Optional short badge label shown next to [title] (for example "Member").
  final String? badge;

  /// Colour tone of [badge]; defaults to [NbBadgeTone.info].
  final NbBadgeTone badgeTone;

  /// Called when the tile is tapped.
  final VoidCallback? onTap;

  /// Optional override for the accessibility label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final badgeText = badge;

    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgCanvas,
        borderRadius: NbRadius.all(NbRadius.xl),
        border: Border.all(color: c.borderDefault),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: NbSizes.minTapTarget),
        child: Padding(
          padding: const EdgeInsets.all(NbSpacing.lg),
          child: Row(
            children: [
              Container(
                width: NbSizes.avatarLg,
                height: NbSizes.avatarLg,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.bgSelected,
                  borderRadius: NbRadius.all(NbRadius.lg),
                ),
                child: NbIcon(icon, color: iconColor ?? c.iconPrimary),
              ),
              const SizedBox(width: NbSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Wrap(
                      spacing: NbSpacing.sm,
                      runSpacing: NbSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          title,
                          style: t.headingList.copyWith(color: c.textPrimary),
                        ),
                        if (badgeText != null)
                          NbBadge(label: badgeText, tone: badgeTone),
                      ],
                    ),
                    const SizedBox(height: NbSpacing.xs),
                    Text(
                      subtitle,
                      style: t.bodyDefault.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: NbSpacing.sm),
              NbIcon(
                NbIcons.chevronRight,
                size: NbSizes.iconSm,
                color: c.iconPrimary,
              ),
            ],
          ),
        ),
      ),
    );

    final interactive = onTap != null
        ? NbPressable(onTap: onTap, child: card)
        : card;

    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      label: semanticLabel,
      child: interactive,
    );
  }
}
