import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/tokens/nb_colors.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Colour treatment of an [NbBadge].
enum NbBadgeTone {
  /// Count tags such as "2 OF 4".
  neutral,

  /// Host, platform tags.
  info,

  /// Paid.
  success,

  /// Unpaid, timers ("IN 18 MIN").
  warning,

  /// Errors and blocked states.
  danger,
}

/// Small uppercase mono tag (SPEC §9.5 Badge: Host / Paid / Unpaid).
///
/// For the Verified badge use [NbVerifiedBadge].
class NbBadge extends StatelessWidget {
  const new({required this.label, super.key, this.tone = NbBadgeTone.info});

  final String label;
  final NbBadgeTone tone;

  (Color, Color) _colors(NbColors c) => switch (tone) {
    NbBadgeTone.neutral => (c.bgRaised, c.textMuted),
    NbBadgeTone.info => (c.bgSelected, c.textSecondary),
    NbBadgeTone.success => (c.bgSelected, c.textSuccess),
    NbBadgeTone.warning => (c.bgWarning, c.textWarning),
    NbBadgeTone.danger => (c.bgRaised, c.textDanger),
  };

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = _colors(context.nbColors);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: NbSpacing.sm,
        vertical: NbSpacing.xs + NbSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: NbRadius.all(NbRadius.xs),
      ),
      child: Text(
        label.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.nbText.monoOverline.copyWith(color: foreground),
      ),
    );
  }
}

/// Shield-check icon shown after a verified member's name.
class NbVerifiedBadge extends StatelessWidget {
  const new({required this.semanticLabel, super.key});

  /// For example "Verified circle member" (from ARB).
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return NbIcon(
      NbIcons.shieldCheck,
      size: NbSizes.iconSm,
      color: context.nbColors.iconPrimary,
      semanticLabel: semanticLabel,
    );
  }
}
