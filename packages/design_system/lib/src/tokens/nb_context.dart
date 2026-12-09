import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_colors.dart';
import 'package:nearbae_design_system/src/tokens/nb_typography.dart';

/// Shortcuts to the token extensions of the nearest [Theme].
extension NbThemeContext on BuildContext {
  /// Colour tokens; falls back to light if the theme has no [NbColors].
  NbColors get nbColors =>
      Theme.of(this).extension<NbColors>() ?? NbColors.light;

  /// Text styles; falls back to [NbTypography.standard].
  NbTypography get nbText =>
      Theme.of(this).extension<NbTypography>() ?? NbTypography.standard;
}
