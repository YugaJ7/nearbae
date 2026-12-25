import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_elevation.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Tone of an [NbToast].
enum NbToastTone { info, success, error }

/// Short floating message with an optional action (SPEC §9.5 Toast).
///
/// Announced to screen readers as a live region.
class NbToast extends StatelessWidget {
  const new({
    required this.message,
    super.key,
    this.tone = NbToastTone.info,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final NbToastTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final icon = switch (tone) {
      NbToastTone.info => NbIcons.info,
      NbToastTone.success => NbIcons.circleCheck,
      NbToastTone.error => NbIcons.triangleAlert,
    };
    final action = actionLabel;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: NbSizes.toastMinHeight),
        padding: const EdgeInsets.symmetric(
          horizontal: NbSpacing.lg,
          vertical: NbSpacing.md,
        ),
        decoration: BoxDecoration(
          color: c.bgInverse,
          borderRadius: NbRadius.all(NbRadius.lg),
          boxShadow: NbElevation.floating(
            c.textPrimary.withValues(alpha: 0.12),
          ),
        ),
        child: Row(
          children: [
            NbIcon(icon, size: NbSizes.iconSm, color: c.textOnInverse),
            const SizedBox(width: NbSpacing.md),
            Expanded(
              child: Text(
                message,
                style: t.bodyDefault.copyWith(color: c.textOnInverse),
              ),
            ),
            if (action != null) ...[
              const SizedBox(width: NbSpacing.md),
              Semantics(
                container: true,
                button: true,
                excludeSemantics: true,
                label: action,
                onTap: onAction,
                child: NbPressable(
                  onTap: onAction,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: NbSizes.minTapTarget,
                      minWidth: NbSizes.minTapTarget,
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        action,
                        style: t.bodyStrong.copyWith(color: c.textOnInverse),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
