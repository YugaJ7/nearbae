import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';

/// Square 48 px icon button with an outline (back, close, bell, send).
class NbIconButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
    this.isOutlined = true,
    this.hasDot = false,
  });

  final NbIcons icon;

  /// Read by screen readers; required because the button has no text.
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool isOutlined;

  /// Shows a dot in the corner (unread items). Say so in [semanticLabel] too.
  final bool hasDot;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      excludeSemantics: true,
      // excludeSemantics also hides the pressable's own tap action.
      onTap: onPressed,
      child: NbPressable(
        onTap: onPressed,
        child: Container(
          width: NbSizes.minTapTarget,
          height: NbSizes.minTapTarget,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.bgCanvas,
            borderRadius: NbRadius.all(NbRadius.control),
            border: isOutlined ? Border.all(color: c.borderDefault) : null,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              NbIcon(
                icon,
                color: onPressed == null ? c.iconMuted : c.iconPrimary,
              ),
              if (hasDot)
                const Positioned(top: 0, right: 0, child: NbUnreadDot()),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small accent dot that marks something unread. Decorative: the parent
/// announces the unread state.
class NbUnreadDot extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: NbSizes.pageDotSize,
      height: NbSizes.pageDotSize,
      decoration: BoxDecoration(
        color: context.nbColors.bgAccent,
        shape: BoxShape.circle,
      ),
    );
  }
}
