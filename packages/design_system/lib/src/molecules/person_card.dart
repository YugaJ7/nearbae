import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_avatar.dart';
import 'package:nearbae_design_system/src/atoms/nb_badge.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Nearby list row: avatar, name + verified badge, activity line, distance,
/// cart gap and an Ask button (SPEC §9.5). All text comes pre-formatted.
class PersonCard extends StatelessWidget {
  const new({
    required this.name,
    required this.activity,
    required this.distance,
    required this.askLabel,
    required this.onAsk,
    super.key,
    this.cartGap,
    this.verifiedLabel,
  });

  final String name;

  /// For example "Ordering on Blinkit".
  final String activity;

  /// Approximate distance such as "~28 m" (never exact, SPEC privacy rule).
  final String distance;

  /// For example "₹39 to go".
  final String? cartGap;

  /// Semantic label of the verified badge; `null` hides the badge.
  final String? verifiedLabel;
  final String askLabel;

  /// `null` disables the Ask button (for example, request limit reached).
  final VoidCallback? onAsk;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final verified = verifiedLabel;
    final gap = cartGap;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NbSpacing.lg),
      child: Row(
        children: [
          NbAvatar(name: name),
          const SizedBox(width: NbSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyStrong.copyWith(color: c.textPrimary),
                      ),
                    ),
                    if (verified != null) ...[
                      const SizedBox(width: NbSpacing.sm),
                      NbVerifiedBadge(semanticLabel: verified),
                    ],
                  ],
                ),
                const SizedBox(height: NbSpacing.xxs),
                Text(
                  activity,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.captionDefault.copyWith(color: c.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: NbSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                distance,
                style: t.bodyStrong.copyWith(color: c.textPrimary),
              ),
              if (gap != null) ...[
                const SizedBox(height: NbSpacing.xxs),
                Text(gap, style: t.captionDefault.copyWith(color: c.textMuted)),
              ],
            ],
          ),
          const SizedBox(width: NbSpacing.md),
          Semantics(
            button: true,
            enabled: onAsk != null,
            label: '$askLabel $name',
            excludeSemantics: true,
            onTap: onAsk,
            child: NbPressable(
              onTap: onAsk,
              child: Opacity(
                opacity: onAsk == null ? 0.4 : 1,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: NbSizes.minTapTarget + NbSpacing.md,
                    minHeight: NbSizes.minTapTarget,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: NbSpacing.lg),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.bgSelected,
                    borderRadius: NbRadius.all(NbRadius.control),
                    border: Border.all(color: c.borderStrong),
                  ),
                  child: Text(
                    askLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodyDefault.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
