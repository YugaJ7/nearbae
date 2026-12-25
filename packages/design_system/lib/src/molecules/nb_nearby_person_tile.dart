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
      onTap: onTap,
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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Row(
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
                          ),
                          const SizedBox(width: NbSpacing.sm),
                          Text(
                            distanceLabel,
                            style: t.bodyStrong.copyWith(color: c.textPrimary),
                          ),
                        ],
                      ),
                      const SizedBox(height: NbSpacing.xxs),
                      // Side by side when both fit, below each other when not.
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: NbSpacing.sm,
                        runSpacing: NbSpacing.xxs,
                        children: [
                          for (final line in [platformLabel, ?deliveryGap])
                            Text(
                              line,
                              style: t.captionDefault.copyWith(
                                color: c.textMuted,
                              ),
                            ),
                        ],
                      ),
                      if (badge != null) ...[
                        const SizedBox(height: NbSpacing.xs),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: NbBadge(
                            label: badge,
                            tone: NbBadgeTone.success,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
