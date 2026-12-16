import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_chip.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Horizontally wrapping group of text-only platform chips.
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
      child: Wrap(
        spacing: NbSpacing.sm,
        runSpacing: NbSpacing.sm,
        children: [
          for (final platform in platforms)
            NbChip(
              label: platform,
              isSelected: platform == selected,
              onSelected: () => onSelected(platform),
            ),
        ],
      ),
    );
  }
}
