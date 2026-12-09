import 'package:material_ui/material_ui.dart';

/// Package that bundles the font files (see this package's pubspec).
const String nbFontPackage = nbPackage;

/// This package's name, for assets loaded with `package:`.
const String nbPackage = 'nearbae_design_system';

/// Inter: UI text.
const String nbFontInter = 'Inter';

/// IBM Plex Mono: overlines and numbers.
const String nbFontMono = 'IBMPlexMono';

/// Text styles (SPEC §9.2), colour-free, exposed as a [ThemeExtension].
///
/// Read them with `context.nbText`; components add the colour token.
/// Letter spacing converts from Figma percent as `fontSize × percent / 100`,
/// and line height as `lineHeight / fontSize`.
@immutable
class NbTypography extends ThemeExtension<NbTypography> {
  const new({
    required this.displayHero,
    required this.displayScreen,
    required this.titleLarge,
    required this.headingSection,
    required this.headingList,
    required this.bodyDefault,
    required this.bodyStrong,
    required this.labelDefault,
    required this.labelCompact,
    required this.captionDefault,
    required this.captionSmall,
    required this.monoOverline,
    required this.monoNumber,
  });

  /// `display/hero`: Inter 800, 54/53, -7%.
  final TextStyle displayHero;

  /// `display/screen`: Inter 700, 42/43, -5%.
  final TextStyle displayScreen;

  /// `title/large`: Inter 700, 32/36, -4%.
  final TextStyle titleLarge;

  /// `heading/section`: Inter 600, 19/25, -2%.
  final TextStyle headingSection;

  /// `heading/list`: Inter 700, 20/24, +0%.
  final TextStyle headingList;

  /// `body/default`: Inter 400, 15/22, +0%.
  final TextStyle bodyDefault;

  /// `body/strong`: Inter 600, 15/22, +0%.
  final TextStyle bodyStrong;

  /// `label/default`: Inter 600, 14/20, +0%.
  final TextStyle labelDefault;

  /// `label/compact`: Inter 600, 14/18, +0%.
  final TextStyle labelCompact;

  /// `caption/default`: Inter 500, 13/18, +0%.
  final TextStyle captionDefault;

  /// `caption/small`: Inter 500, 12/17, +0%.
  final TextStyle captionSmall;

  /// `mono/overline`: IBMPlexMono 500, 11/16, +5%, UPPERCASE.
  final TextStyle monoOverline;

  /// `mono/number`: IBMPlexMono 500, 70/76, -8%.
  final TextStyle monoNumber;

  /// The single type scale used in light and dark themes.
  static const standard = NbTypography(
    displayHero: TextStyle(
      fontFamily: nbFontInter,
      package: nbFontPackage,
      fontWeight: FontWeight.w800,
      fontSize: 54,
      height: 53 / 54,
      letterSpacing: -3.78,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    displayScreen: TextStyle(
      fontFamily: nbFontInter,
      package: nbFontPackage,
      fontWeight: FontWeight.w700,
      fontSize: 42,
      height: 43 / 42,
      letterSpacing: -2.1,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    titleLarge: TextStyle(
      fontFamily: nbFontInter,
      package: nbFontPackage,
      fontWeight: FontWeight.w700,
      fontSize: 32,
      height: 36 / 32,
      letterSpacing: -1.28,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    headingSection: TextStyle(
      fontFamily: nbFontInter,
      package: nbFontPackage,
      fontWeight: FontWeight.w600,
      fontSize: 19,
      height: 25 / 19,
      letterSpacing: -0.38,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    headingList: TextStyle(
      fontFamily: nbFontInter,
      package: nbFontPackage,
      fontWeight: FontWeight.w700,
      fontSize: 20,
      height: 24 / 20,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    bodyDefault: TextStyle(
      fontFamily: nbFontInter,
      package: nbFontPackage,
      fontWeight: FontWeight.w400,
      fontSize: 15,
      height: 22 / 15,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    bodyStrong: TextStyle(
      fontFamily: nbFontInter,
      package: nbFontPackage,
      fontWeight: FontWeight.w600,
      fontSize: 15,
      height: 22 / 15,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    labelDefault: TextStyle(
      fontFamily: nbFontInter,
      package: nbFontPackage,
      fontWeight: FontWeight.w600,
      fontSize: 14,
      height: 20 / 14,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    labelCompact: TextStyle(
      fontFamily: nbFontInter,
      package: nbFontPackage,
      fontWeight: FontWeight.w600,
      fontSize: 14,
      height: 18 / 14,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    captionDefault: TextStyle(
      fontFamily: nbFontInter,
      package: nbFontPackage,
      fontWeight: FontWeight.w500,
      fontSize: 13,
      height: 18 / 13,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    captionSmall: TextStyle(
      fontFamily: nbFontInter,
      package: nbFontPackage,
      fontWeight: FontWeight.w500,
      fontSize: 12,
      height: 17 / 12,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    monoOverline: TextStyle(
      fontFamily: nbFontMono,
      package: nbFontPackage,
      fontWeight: FontWeight.w500,
      fontSize: 11,
      height: 16 / 11,
      letterSpacing: 0.55,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    monoNumber: TextStyle(
      fontFamily: nbFontMono,
      package: nbFontPackage,
      fontWeight: FontWeight.w500,
      fontSize: 70,
      height: 76 / 70,
      letterSpacing: -5.6,
      leadingDistribution: TextLeadingDistribution.even,
    ),
  );

  @override
  NbTypography copyWith({
    TextStyle? displayHero,
    TextStyle? displayScreen,
    TextStyle? titleLarge,
    TextStyle? headingSection,
    TextStyle? headingList,
    TextStyle? bodyDefault,
    TextStyle? bodyStrong,
    TextStyle? labelDefault,
    TextStyle? labelCompact,
    TextStyle? captionDefault,
    TextStyle? captionSmall,
    TextStyle? monoOverline,
    TextStyle? monoNumber,
  }) {
    return NbTypography(
      displayHero: displayHero ?? this.displayHero,
      displayScreen: displayScreen ?? this.displayScreen,
      titleLarge: titleLarge ?? this.titleLarge,
      headingSection: headingSection ?? this.headingSection,
      headingList: headingList ?? this.headingList,
      bodyDefault: bodyDefault ?? this.bodyDefault,
      bodyStrong: bodyStrong ?? this.bodyStrong,
      labelDefault: labelDefault ?? this.labelDefault,
      labelCompact: labelCompact ?? this.labelCompact,
      captionDefault: captionDefault ?? this.captionDefault,
      captionSmall: captionSmall ?? this.captionSmall,
      monoOverline: monoOverline ?? this.monoOverline,
      monoNumber: monoNumber ?? this.monoNumber,
    );
  }

  @override
  NbTypography lerp(NbTypography? other, double t) {
    if (other == null) return this;
    return NbTypography(
      displayHero: TextStyle.lerp(displayHero, other.displayHero, t)!,
      displayScreen: TextStyle.lerp(displayScreen, other.displayScreen, t)!,
      titleLarge: TextStyle.lerp(titleLarge, other.titleLarge, t)!,
      headingSection: TextStyle.lerp(headingSection, other.headingSection, t)!,
      headingList: TextStyle.lerp(headingList, other.headingList, t)!,
      bodyDefault: TextStyle.lerp(bodyDefault, other.bodyDefault, t)!,
      bodyStrong: TextStyle.lerp(bodyStrong, other.bodyStrong, t)!,
      labelDefault: TextStyle.lerp(labelDefault, other.labelDefault, t)!,
      labelCompact: TextStyle.lerp(labelCompact, other.labelCompact, t)!,
      captionDefault: TextStyle.lerp(captionDefault, other.captionDefault, t)!,
      captionSmall: TextStyle.lerp(captionSmall, other.captionSmall, t)!,
      monoOverline: TextStyle.lerp(monoOverline, other.monoOverline, t)!,
      monoNumber: TextStyle.lerp(monoNumber, other.monoNumber, t)!,
    );
  }
}
