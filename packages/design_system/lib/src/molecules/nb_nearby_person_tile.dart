import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_avatar.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Tappable card representing a nearby neighbour's active intent or order.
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
  });

  final String name;
  final String initial;
  final String distanceLabel;
  final String itemLabel;
  final String amountLabel;
  final String platformLabel;
  final String? freeDeliveryLabel;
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
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.bgSurface,
              borderRadius: NbRadius.all(NbRadius.md),
              border: Border.all(color: c.borderDefault),
            ),
            child: Padding(
              padding: const EdgeInsets.all(NbSpacing.md),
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
                            Expanded(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.bodyStrong.copyWith(
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: NbSpacing.sm),
                            Text(
                              distanceLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.captionDefault.copyWith(
                                color: c.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: NbSpacing.xxs),
                        Text(
                          '$itemLabel · $amountLabel',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodyDefault.copyWith(color: c.textPrimary),
                        ),
                        const SizedBox(height: NbSpacing.xxs),
                        Text(
                          platformLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.captionSmall.copyWith(color: c.textMuted),
                        ),
                        if (deliveryGap != null) ...[
                          const SizedBox(height: NbSpacing.xxs),
                          Text(
                            deliveryGap,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.captionSmall.copyWith(
                              color: c.textSuccess,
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
      ),
    );
  }
}
