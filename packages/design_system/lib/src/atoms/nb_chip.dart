import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Selectable chip, Default / Selected, 48 px tall (SPEC §9.5).
class NbChip extends StatelessWidget {
  const new({
    required this.label,
    required this.isSelected,
    required this.onSelected,
    super.key,
  });

  final String label;
  final bool isSelected;

  /// `null` disables the chip.
  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final onSelected = this.onSelected;
    final onTap = onSelected == null
        ? null
        : () {
            unawaited(HapticFeedback.selectionClick());
            onSelected();
          };
    return Semantics(
      button: true,
      selected: isSelected,
      enabled: onTap != null,
      label: label,
      // `excludeSemantics` drops the child's tap action.
      onTap: onTap,
      excludeSemantics: true,
      child: NbPressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: NbMotion.durationOf(context, NbMotion.fast),
          curve: NbMotion.fastCurve,
          constraints: const BoxConstraints(
            minHeight: NbSizes.chipHeight,
            minWidth: NbSizes.minTapTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: NbSpacing.lg),
          decoration: BoxDecoration(
            color: isSelected ? c.bgSelected : c.bgRaised,
            borderRadius: NbRadius.all(NbRadius.sm),
            border: Border.all(
              color: isSelected ? c.borderStrong : c.borderDefault,
            ),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.nbText.bodyDefault.copyWith(
                color: isSelected ? c.textPrimary : c.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
