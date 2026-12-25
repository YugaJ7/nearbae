import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';
import 'package:nearbae_design_system/src/tokens/nb_typography.dart';

// Google sign-in branding guidelines mandate exact fill, stroke, and text
// colours for light and dark themes; these must not be altered or reused
// outside this component.
const Color _googleLightFill = Color(0xFFFFFFFF);
const Color _googleLightStroke = Color(0xFF747775);
const Color _googleLightText = Color(0xFF1F1F1F);

const Color _googleDarkFill = Color(0xFF131314);
const Color _googleDarkStroke = Color(0xFF8E918F);
const Color _googleDarkText = Color(0xFFE3E3E3);

/// Full-width Google sign-in button adhering to Google branding guidelines.
///
/// [onPressed] `null` disables the button. [isLoading] replaces the Google "G"
/// mark with a spinner, keeps the label, and ignores taps.
class NbGoogleButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    super.key,
    this.isLoading = false,
  });

  /// Button label (e.g. "Continue with Google").
  final String label;

  /// Tap callback; `null` disables the button.
  final VoidCallback? onPressed;

  /// Whether a sign-in request is currently in progress.
  final bool isLoading;

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = isDark ? _googleDarkFill : _googleLightFill;
    final stroke = isDark ? _googleDarkStroke : _googleLightStroke;
    final textColor = isDark ? _googleDarkText : _googleLightText;
    final asset = isDark
        ? 'assets/brand/google_g_dark.png'
        : 'assets/brand/google_g_light.png';

    // NbTypography has no 500-weight Inter body token; bodyStrong is used for
    // the medium-weight Google button label.
    final labelStyle = context.nbText.bodyStrong.copyWith(color: textColor);

    final leading = isLoading
        ? SizedBox.square(
            dimension: NbSizes.iconSm,
            child: CircularProgressIndicator(strokeWidth: 2, color: textColor),
          )
        : Image.asset(
            asset,
            package: nbPackage,
            width: NbSizes.iconSm,
            height: NbSizes.iconSm,
            excludeFromSemantics: true,
          );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: label,
      excludeSemantics: true,
      onTap: _enabled ? onPressed : null,
      child: NbPressable(
        onTap: _enabled ? onPressed : null,
        child: AnimatedOpacity(
          duration: NbMotion.durationOf(context, NbMotion.fast),
          opacity: onPressed == null && !isLoading ? 0.4 : 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: NbSizes.buttonHeight,
              minWidth: double.infinity,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                borderRadius: NbRadius.all(NbRadius.sm),
                border: Border.all(color: stroke),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: NbSpacing.xl,
                  vertical: NbSpacing.md,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    leading,
                    const SizedBox(width: NbSpacing.md),
                    Flexible(
                      child: Text(
                        label,
                        style: labelStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
