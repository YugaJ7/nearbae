import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_avatar.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_colors.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Fixed avatar colour identifiers accepted by the backend (ADR-0028).
///
/// Token mapping (verified ≥ 4.5:1 WCAG contrast in light and dark):
/// - [blue]: fill `bgAccent`, letter `textOnInverse`
/// - [amber]: fill `bgWarning`, letter `textWarning`
/// - [teal]: fill `brandTeal`, letter `textPrimary` (light) / `bgCanvas` (dark)
/// - [coral]: fill `illustrationCoral`, letter `textPrimary` (light) / `bgCanvas` (dark)
/// - [neutral]: fill `bgRaised`, letter `textPrimary`
enum NbAvatarColor {
  /// Accent blue (`bgAccent` / `textOnInverse`).
  blue,

  /// Warm amber (`bgWarning` / `textWarning`).
  amber,

  /// Brand teal (`brandTeal` / `textPrimary` light, `bgCanvas` dark).
  teal,

  /// Illustration coral (`illustrationCoral` / `textPrimary` light, `bgCanvas` dark).
  coral,

  /// Neutral raised surface (`bgRaised` / `textPrimary`).
  neutral;

  /// Canonical server identifier for this colour.
  String get id => name;
}

/// Radio-group picker for choosing an [NbAvatarColor] using initial avatars.
///
/// `onSelected` `null` disables all options.
class NbAvatarColorPicker extends StatelessWidget {
  const new({
    required this.initial,
    required this.selected,
    required this.onSelected,
    required this.semanticLabelFor,
    super.key,
  });

  /// Display name or initial shown inside each colour option.
  final String initial;

  /// Currently selected colour.
  final NbAvatarColor selected;

  /// Called when a colour option is tapped; `null` disables the picker.
  final ValueChanged<NbAvatarColor>? onSelected;

  /// Supplies the localised accessibility label for each [NbAvatarColor].
  final String Function(NbAvatarColor) semanticLabelFor;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final brightness = Theme.of(context).brightness;
    final onSelected = this.onSelected;
    final duration = NbMotion.durationOf(context, NbMotion.fast);

    return AnimatedOpacity(
      duration: duration,
      opacity: onSelected == null ? 0.4 : 1,
      child: Wrap(
        spacing: NbSpacing.md,
        runSpacing: NbSpacing.md,
        children: [
          for (final color in NbAvatarColor.values)
            _buildOption(
              color: color,
              isSelected: color == selected,
              colors: c,
              brightness: brightness,
              duration: duration,
              onTap: onSelected == null ? null : () => onSelected(color),
            ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required NbAvatarColor color,
    required bool isSelected,
    required NbColors colors,
    required Brightness brightness,
    required Duration duration,
    required VoidCallback? onTap,
  }) {
    final (fill, foreground) = _resolveColors(color, colors, brightness);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      enabled: onTap != null,
      label: semanticLabelFor(color),
      excludeSemantics: true,
      child: NbPressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: duration,
          curve: NbMotion.fastCurve,
          padding: const EdgeInsets.all(NbSpacing.xxs),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? colors.borderStrong : colors.bgCanvas,
              width: NbSizes.focusRingWidth,
            ),
          ),
          child: NbAvatar(
            name: initial,
            fillColor: fill,
            foregroundColor: foreground,
          ),
        ),
      ),
    );
  }

  static (Color, Color) _resolveColors(
    NbAvatarColor color,
    NbColors c,
    Brightness brightness,
  ) => switch (color) {
    NbAvatarColor.blue => (c.bgAccent, c.textOnInverse),
    NbAvatarColor.amber => (c.bgWarning, c.textWarning),
    NbAvatarColor.teal => (
      c.brandTeal,
      brightness == Brightness.dark ? c.bgCanvas : c.textPrimary,
    ),
    NbAvatarColor.coral => (
      c.illustrationCoral,
      brightness == Brightness.dark ? c.bgCanvas : c.textPrimary,
    ),
    NbAvatarColor.neutral => (c.bgRaised, c.textPrimary),
  };
}
