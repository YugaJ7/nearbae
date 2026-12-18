import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_chip.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Horizontally scrolling row of text-only platform chips.
///
/// Uses [NbChip] so every chip is at least 48 px tall and transitions with
/// `motion/fast` (instant when reduce motion is enabled).
class NbPlatformChipGroup extends StatelessWidget {
  const new({
    required this.platforms,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<String> platforms;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < platforms.length; i++) ...[
              if (i > 0) const SizedBox(width: NbSpacing.sm),
              NbChip(
                label: platforms[i],
                isSelected: platforms[i] == selected,
                onSelected: () => onSelected(platforms[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
