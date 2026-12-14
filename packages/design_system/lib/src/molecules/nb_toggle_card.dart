import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/molecules/nb_privacy_note.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Card pairing a label with an On/Off pill toggle and an optional privacy
/// footnote row (used on the women-only circle screen).
class NbToggleCard extends StatelessWidget {
  /// Creates an [NbToggleCard].
  const new({
    required this.label,
    required this.value,
    required this.onChanged,
    this.onLabel = 'On',
    this.offLabel = 'Off',
    this.footnote,
    this.footnoteIcon = NbIcons.lock,
    super.key,
  });

  /// Minimum width of the On/Off pill button.
  static const double _pillMinWidth = 64;

  /// Primary setting label shown on the left.
  final String label;

  /// Current toggle state.
  final bool value;

  /// Called when toggled; `null` disables interaction.
  final ValueChanged<bool>? onChanged;

  /// Text shown inside the pill when [value] is `true`.
  final String onLabel;

  /// Text shown inside the pill when [value] is `false`.
  final String offLabel;

  /// Optional privacy footnote shown beneath the label row.
  final String? footnote;

  /// Icon shown before [footnote]; defaults to [NbIcons.lock].
  final NbIcons footnoteIcon;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final callback = onChanged;
    final enabled = callback != null;
    final footnoteText = footnote;
    final duration = NbMotion.durationOf(context, NbMotion.fast);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgCanvas,
        borderRadius: NbRadius.all(NbRadius.xl),
        border: Border.all(color: c.borderDefault),
      ),
      child: Padding(
        padding: const EdgeInsets.all(NbSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: t.bodyStrong.copyWith(color: c.textPrimary),
                  ),
                ),
                const SizedBox(width: NbSpacing.md),
                Semantics(
                  button: true,
                  toggled: value,
                  enabled: enabled,
                  label: label,
                  value: value ? onLabel : offLabel,
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: !enabled
                        ? null
                        : () {
                            unawaited(HapticFeedback.selectionClick());
                            callback(!value);
                          },
                    child: Opacity(
                      opacity: enabled ? 1 : 0.4,
                      child: AnimatedContainer(
                        duration: duration,
                        curve: NbMotion.fastCurve,
                        constraints: const BoxConstraints(
                          minWidth: _pillMinWidth,
                          minHeight: NbSizes.minTapTarget,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: NbSpacing.lg,
                          vertical: NbSpacing.sm,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: value ? c.bgSelected : c.bgRaised,
                          borderRadius: NbRadius.all(NbRadius.md),
                          border: Border.all(
                            color: value ? c.borderStrong : c.borderDefault,
                          ),
                        ),
                        child: Text(
                          value ? onLabel : offLabel,
                          style: t.labelDefault.copyWith(
                            color: value ? c.textPrimary : c.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (footnoteText != null) ...[
              const SizedBox(height: NbSpacing.md),
              NbPrivacyNote(text: footnoteText, icon: footnoteIcon),
            ],
          ],
        ),
      ),
    );
  }
}
