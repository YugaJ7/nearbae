import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_avatar.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Tappable flat row representing a nearby neighbour's active intent or order.
class NbNearbyPersonTile extends StatelessWidget {
  const new({
    required this.name,
    required this.initial,
    required this.distanceLabel,
    required this.itemLabel,
    required this.amountLabel,
    required this.platformLabel,
    required this.onTap,
    super.key,
    this.freeDeliveryLabel,
    this.isVerified = false,
  });

  final String name;
  final String initial;
  final String distanceLabel;
  final String itemLabel;
  final String amountLabel;
  final String platformLabel;
  final String? freeDeliveryLabel;
  final bool isVerified;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final deliveryGap = freeDeliveryLabel;

    return Semantics(
      button: true,
      label: '$name, $distanceLabel, $itemLabel, $amountLabel, $platformLabel',
      excludeSemantics: true,
      child: NbPressable(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: NbSizes.minTapTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: NbSpacing.lg),
            child: Row(
              children: [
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
