import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';

/// Checkbox control with a 48×48 tap target and a 24×24 visual box.
///
/// `onChanged` `null` disables the checkbox (0.4 opacity, taps ignored).
class NbCheckbox extends StatelessWidget {
  const new({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    super.key,
  });

  /// Whether the checkbox is checked.
  final bool value;

  /// Called with the negated [value] on tap; `null` disables the control.
  final ValueChanged<bool>? onChanged;

  /// Accessibility label announced for the checkbox.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final onChanged = this.onChanged;
    final duration = NbMotion.durationOf(context, NbMotion.fast);
    final toggle = onChanged == null
        ? null
        : () {
            unawaited(HapticFeedback.selectionClick());
            onChanged(!value);
          };

    return Semantics(
      checked: value,
      enabled: onChanged != null,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: toggle,
      child: NbPressable(
        onTap: toggle,
        child: AnimatedOpacity(
          duration: duration,
          opacity: onChanged == null ? 0.4 : 1,
          child: SizedBox.square(
            dimension: NbSizes.minTapTarget,
            child: Center(
              child: AnimatedContainer(
                duration: duration,
                curve: NbMotion.fastCurve,
                width: NbSizes.checkbox,
                height: NbSizes.checkbox,
                decoration: BoxDecoration(
                  color: value ? c.bgInverse : c.bgCanvas,
                  borderRadius: NbRadius.all(NbRadius.xs),
                  border: Border.all(
                    color: value ? c.bgInverse : c.borderStrong,
                    width: 1.5,
                  ),
                ),
                child: value
                    ? Center(
                        child: NbIcon(
                          NbIcons.check,
                          size: NbSizes.iconSm,
                          color: c.textOnInverse,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
