import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';

/// 56-px tinted rounded square with an outlined border and centered icon
/// (used at the top of circle verification and women-only screens).
class NbIconBadge extends StatelessWidget {
  /// Creates an [NbIconBadge].
  const new({
    required this.icon,
    this.iconColor,
    this.semanticLabel,
    super.key,
  });

  /// Square dimension matching the design frame.
  static const double size = NbSizes.iconBadge;

  /// Icon displayed inside the badge.
  final NbIcons icon;

  /// Optional override for the icon colour; defaults to `icon/primary`.
  final Color? iconColor;

  /// Optional accessibility label when the badge conveys meaning on its own.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.bgSelected,
        borderRadius: NbRadius.all(NbRadius.lg),
        border: Border.all(color: c.borderStrong),
      ),
      child: NbIcon(
        icon,
        color: iconColor ?? c.iconPrimary,
        semanticLabel: semanticLabel,
      ),
    );
  }
}
