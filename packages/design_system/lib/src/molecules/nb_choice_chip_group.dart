import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_chip.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Wrapping single-select group of [NbChip] options.
///
/// Tapping any chip invokes [onSelected] with its value — including the
/// already-selected chip, so the caller decides whether tapping again is a
/// no-op or clears the selection. `onSelected == null` disables all chips.
///
/// Exposes a semantics container with explicit child nodes so each chip
/// retains its own selected state within the group.
class NbChoiceChipGroup<T> extends StatelessWidget {
  const new({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// `(value, label)` pairs rendered in order.
  final List<(T, String)> options;

  /// Currently selected value, or `null` if none is selected.
  final T? selected;

  /// Called with the tapped option's value; `null` disables all chips.
  final ValueChanged<T>? onSelected;

  @override
  Widget build(BuildContext context) {
    final onSelected = this.onSelected;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Wrap(
        spacing: NbSpacing.sm,
        runSpacing: NbSpacing.sm,
        children: [
          for (final (value, label) in options)
            NbChip(
              label: label,
              isSelected: value == selected,
              onSelected: onSelected == null ? null : () => onSelected(value),
            ),
        ],
      ),
    );
  }
}
