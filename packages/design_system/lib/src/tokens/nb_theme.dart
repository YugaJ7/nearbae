import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_colors.dart';
import 'package:nearbae_design_system/src/tokens/nb_typography.dart';

/// Builds the app [ThemeData] from the Nearbae tokens (ADR 0013).
///
/// Material widgets get a [ColorScheme] and [TextTheme] mapped from the
/// tokens; Nearbae components read [NbColors] and [NbTypography] directly.
abstract final class NbTheme {
  static ThemeData light() => _build(Brightness.light, NbColors.light);

  static ThemeData dark() => _build(Brightness.dark, NbColors.dark);

  static ThemeData _build(Brightness brightness, NbColors c) {
    const t = NbTypography.standard;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.bgAccent,
      onPrimary: c.textOnInverse,
      secondary: c.bgInverse,
      onSecondary: c.textOnInverse,
      error: c.textDanger,
      onError: c.bgCanvas,
      surface: c.bgCanvas,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textMuted,
      surfaceContainerLowest: c.bgCanvas,
      surfaceContainerLow: c.bgSurface,
      surfaceContainer: c.bgSurface,
      surfaceContainerHigh: c.bgRaised,
      surfaceContainerHighest: c.bgRaised,
      outline: c.borderDefault,
      outlineVariant: c.borderDefault,
      inverseSurface: c.bgInverse,
      onInverseSurface: c.textOnInverse,
    );
    final textTheme = TextTheme(
      displayLarge: t.displayHero,
      displayMedium: t.displayScreen,
      headlineLarge: t.titleLarge,
      headlineSmall: t.headingList,
      titleLarge: t.headingList,
      titleMedium: t.headingSection,
      bodyLarge: t.bodyDefault,
      bodyMedium: t.bodyDefault,
      labelLarge: t.labelDefault,
      labelMedium: t.captionDefault,
      bodySmall: t.captionDefault,
      labelSmall: t.captionSmall,
    ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      textTheme: textTheme,
      fontFamily: nbFontInter,
      package: nbFontPackage,
      scaffoldBackgroundColor: c.bgCanvas,
      canvasColor: c.bgCanvas,
      dividerColor: c.borderDefault,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: <ThemeExtension<dynamic>>[c, t],
    );
  }
}
