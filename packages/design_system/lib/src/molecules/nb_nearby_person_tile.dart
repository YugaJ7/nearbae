import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_avatar.dart';
import 'package:nearbae_design_system/src/atoms/nb_badge.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Tappable flat row representing a nearby neighbour or open group.
class NbNearbyPersonTile extends StatelessWidget {
  const new({
    required this.name,
    required this.initial,
    required this.distanceLabel,
    required this.platformLabel,
    required this.onTap,
    super.key,
    this.itemLabel = '',
    this.amountLabel = '',
    this.freeDeliveryLabel,
    this.badgeLabel,
    this.semanticLabel,
    this.isVerified = false,
    this.isGroup = false,
  });

  final String name;
  final String initial;
  final String distanceLabel;
  final String itemLabel;
  final String amountLabel;
  final String platformLabel;
  final String? freeDeliveryLabel;
  final String? badgeLabel;
  final String? semanticLabel;
  final bool isVerified;
  final bool isGroup;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final deliveryGap = freeDeliveryLabel;
    final badge = badgeLabel;
    final defaultSemanticParts = <String>[
      name,
      distanceLabel,
      if (itemLabel.isNotEmpty) itemLabel,
      if (amountLabel.isNotEmpty) amountLabel,
      platformLabel,
      ?deliveryGap,
      ?badge,
    ];

    return Semantics(
      button: true,
      label: semanticLabel ?? defaultSemanticParts.join(', '),
      excludeSemantics: true,
      child: NbPressable(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: NbSizes.minTapTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: NbSpacing.lg),
            child: Row(
              children: [
                if (isGroup)
                  CircleAvatar(
                    radius: NbSizes.avatarMd / 2,
                    backgroundColor: c.bgSelected,
                    child: NbIcon(NbIcons.users, color: c.textAccent),
                  )
                else
                  NbAvatar(name: initial.isNotEmpty ? initial : name),
                const SizedBox(width: NbSpacing.md),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.bodyStrong.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                          if (isVerified) ...[
                            const SizedBox(width: NbSpacing.xs),
                            NbIcon(
                              NbIcons.shieldCheck,
                              size: NbSizes.iconSm,
                              color: c.iconPrimary,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: NbSpacing.xxs),
                      Text(
                        platformLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.captionDefault.copyWith(color: c.textMuted),
                      ),
                      if (badge != null) ...[
                        const SizedBox(height: NbSpacing.xs),
                        NbBadge(label: badge, tone: NbBadgeTone.success),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: NbSpacing.sm),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      distanceLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodyStrong.copyWith(color: c.textPrimary),
                    ),
                    if (deliveryGap != null) ...[
                      const SizedBox(height: NbSpacing.xxs),
                      Text(
                        deliveryGap,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.captionDefault.copyWith(color: c.textMuted),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
