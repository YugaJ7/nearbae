import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';

/// On / Off switch (SPEC §9.5). The track is 52×32 inside a 48 px tall
/// tap target.
class NbToggle extends StatelessWidget {
  const new({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    super.key,
  });

  static const double _trackWidth = 52;
  static const double _trackHeight = 32;
  static const double _thumb = 26;
  static const double _inset = 3;

  final bool value;

  /// `null` disables the toggle.
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final onChanged = this.onChanged;
    final duration = NbMotion.durationOf(context, NbMotion.fast);
    final onTap = onChanged == null
        ? null
        : () {
            unawaited(HapticFeedback.selectionClick());
            onChanged(!value);
          };
    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: semanticLabel,
      excludeSemantics: true,
      // excludeSemantics also hides the detector's own tap action.
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Opacity(
          opacity: onChanged == null ? 0.4 : 1,
          child: SizedBox(
            height: NbSizes.minTapTarget,
            width: _trackWidth,
            child: Center(
              child: AnimatedContainer(
                duration: duration,
                curve: NbMotion.fastCurve,
                width: _trackWidth,
                height: _trackHeight,
                padding: const EdgeInsets.all(_inset - 1),
                decoration: BoxDecoration(
                  color: value ? c.bgAccent : c.bgRaised,
                  borderRadius: NbRadius.all(NbRadius.full),
                  border: Border.all(
                    color: value ? c.borderAccent : c.borderDefault,
                  ),
                ),
                child: AnimatedAlign(
                  duration: duration,
                  curve: NbMotion.fastCurve,
                  alignment: value
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    width: _thumb,
                    height: _thumb,
                    decoration: BoxDecoration(
                      color: value ? c.textOnInverse : c.iconMuted,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
