import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// One destination in an [NbBottomNav] bar.
@immutable
class NbBottomNavItem {
  /// Creates an [NbBottomNavItem].
  const new({required this.icon, required this.label, this.semanticLabel});

  /// Stroked 24 px icon shown above [label].
  final NbIcons icon;

  /// Short single-word tab label.
  final String label;

  /// Optional accessibility label overriding [label].
  final String? semanticLabel;
}

/// Bottom tab bar with a segmented top indicator (SPEC §9.5, `design/Home.png`).
///
/// Renders [items] evenly across the bar width, with a hairline top border
/// whose active segment is highlighted with [activeColor] (defaults to
/// `c.textPrimary`). Respects edge-to-edge bottom view padding.
class NbBottomNav extends StatelessWidget {
  /// Creates an [NbBottomNav].
  const new({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.activeColor,
    super.key,
  });

  /// Tab items to display (typically 3 in v1: Home, Nearby, Profile).
  final List<NbBottomNavItem> items;

  /// Index of the currently selected tab.
  final int currentIndex;

  /// Called with the tapped tab index.
  final ValueChanged<int> onTap;

  /// Colour of the active top segment, icon, and label. Defaults to
  /// `context.nbColors.textPrimary`.
  final Color? activeColor;

  static const double _inactiveStroke = 1;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final selectedColor = activeColor ?? c.textPrimary;
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom;
    final animDuration = NbMotion.durationOf(context, NbMotion.fast);

    return ColoredBox(
      color: c.bgSurface,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: AnimatedContainer(
                        duration: animDuration,
                        curve: NbMotion.fastCurve,
                        height: i == currentIndex
                            ? NbSizes.focusRingWidth
                            : _inactiveStroke,
                        color: i == currentIndex
                            ? selectedColor
                            : c.borderDefault,
                      ),
                    ),
                  ),
              ],
            ),
            Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _NavTab(
                      item: items[i],
                      isSelected: i == currentIndex,
                      selectedColor: selectedColor,
                      unselectedIconColor: c.iconMuted,
                      unselectedTextColor: c.textMuted,
                      labelStyle: t.captionDefault,
                      onTap: () => onTap(i),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const new({
    required this.item,
    required this.isSelected,
    required this.selectedColor,
    required this.unselectedIconColor,
    required this.unselectedTextColor,
    required this.labelStyle,
    required this.onTap,
  });

  final NbBottomNavItem item;
  final bool isSelected;
  final Color selectedColor;
  final Color unselectedIconColor;
  final Color unselectedTextColor;
  final TextStyle labelStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconColor = isSelected ? selectedColor : unselectedIconColor;
    final textColor = isSelected ? selectedColor : unselectedTextColor;

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.semanticLabel ?? item.label,
      excludeSemantics: true,
      onTap: onTap,
      child: NbPressable(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: NbSizes.minTapTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: NbSpacing.xs,
              vertical: NbSpacing.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                NbIcon(item.icon, color: iconColor),
                const SizedBox(height: NbSpacing.xs),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: labelStyle.copyWith(color: textColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
