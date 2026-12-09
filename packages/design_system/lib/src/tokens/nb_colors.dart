// Values transcribed from docs/SPEC.md §9.1 (light / dark). Keep in sync with the spec table.
import 'package:material_ui/material_ui.dart';

/// Semantic colour tokens (SPEC §9.1), exposed as a [ThemeExtension].
///
/// Read them with `context.nbColors`. Feature code must never use raw colours.
@immutable
class NbColors extends ThemeExtension<NbColors> {
  const new({
    required this.bgCanvas,
    required this.bgSurface,
    required this.bgRaised,
    required this.bgSelected,
    required this.bgInverse,
    required this.bgAccent,
    required this.bgWarning,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textOnInverse,
    required this.textAccent,
    required this.textWarning,
    required this.textSuccess,
    required this.textDanger,
    required this.borderDefault,
    required this.borderStrong,
    required this.borderSelected,
    required this.borderAccent,
    required this.borderWarning,
    required this.borderDanger,
    required this.borderSuccess,
    required this.iconPrimary,
    required this.iconMuted,
    required this.brandBlue,
    required this.brandTeal,
    required this.illustrationCoral,
    required this.illustrationInk,
    required this.illustrationPaper,
  });

  /// `bg/canvas` — Screen background.
  final Color bgCanvas;

  /// `bg/surface` — Cards, sheets, bottom nav.
  final Color bgSurface;

  /// `bg/raised` — Secondary buttons, default chips.
  final Color bgRaised;

  /// `bg/selected` — Selected chips, avatars.
  final Color bgSelected;

  /// `bg/inverse` — Primary buttons.
  final Color bgInverse;

  /// `bg/accent` — "You" marker, toggles, live states.
  final Color bgAccent;

  /// `bg/warning` — Timers, pickup point.
  final Color bgWarning;

  /// `text/primary` — Headings, body.
  final Color textPrimary;

  /// `text/secondary` — Chip and control labels.
  final Color textSecondary;

  /// `text/muted` — Supporting text.
  final Color textMuted;

  /// `text/on-inverse` — Text on primary buttons and accent.
  final Color textOnInverse;

  /// `text/accent` — Links, names on radar.
  final Color textAccent;

  /// `text/warning` — Countdowns, pickup labels.
  final Color textWarning;

  /// `text/success` — Savings, positive.
  final Color textSuccess;

  /// `text/danger` — Destructive actions.
  final Color textDanger;

  /// `border/default` — Outlines, dividers.
  final Color borderDefault;

  /// `border/strong` — Selected chip outline.
  final Color borderStrong;

  /// `border/selected` — Selected surfaces.
  final Color borderSelected;

  /// `border/accent` — Active tab, radar rings.
  final Color borderAccent;

  /// `border/warning` — Pickup/timer outlines.
  final Color borderWarning;

  /// `border/danger` — Destructive outlines.
  final Color borderDanger;

  /// `border/success` — Positive outlines.
  final Color borderSuccess;

  /// `icon/primary` — Default icons.
  final Color iconPrimary;

  /// `icon/muted` — Secondary icons, handles.
  final Color iconMuted;

  /// `brand/blue` — Logo only.
  final Color brandBlue;

  /// `brand/teal` — Logo, illustration accent.
  final Color brandTeal;

  /// `illustration/coral` — Illustration accent.
  final Color illustrationCoral;

  /// `illustration/ink` — Illustration line work.
  final Color illustrationInk;

  /// `illustration/paper` — Illustration ground.
  final Color illustrationPaper;

  /// Light theme values.
  static const light = NbColors(
    bgCanvas: Color(0xFFFFFFFF),
    bgSurface: Color(0xFFFAFAFB),
    bgRaised: Color(0xFFF2F4F7),
    bgSelected: Color(0xFFEAF0FF),
    bgInverse: Color(0xFF23272F),
    bgAccent: Color(0xFF2455C5),
    bgWarning: Color(0xFFFFF3D8),
    textPrimary: Color(0xFF171A20),
    textSecondary: Color(0xFF23272F),
    textMuted: Color(0xFF586171),
    textOnInverse: Color(0xFFFFFFFF),
    textAccent: Color(0xFF2455C5),
    textWarning: Color(0xFF78520F),
    textSuccess: Color(0xFF306747),
    textDanger: Color(0xFFA02035),
    borderDefault: Color(0xFFDDE1E8),
    borderStrong: Color(0xFF23272F),
    borderSelected: Color(0xFFDCEBFF),
    borderAccent: Color(0xFF2455C5),
    borderWarning: Color(0xFF78520F),
    borderDanger: Color(0xFFA02035),
    borderSuccess: Color(0xFF306747),
    iconPrimary: Color(0xFF171A20),
    iconMuted: Color(0xFF586171),
    brandBlue: Color(0xFF2455C5),
    brandTeal: Color(0xFF2DCEBE),
    illustrationCoral: Color(0xFFFF5A36),
    illustrationInk: Color(0xFF1C1F3A),
    illustrationPaper: Color(0xFFF5F0E6),
  );

  /// Dark theme values.
  static const dark = NbColors(
    bgCanvas: Color(0xFF0B1426),
    bgSurface: Color(0xFF131F36),
    bgRaised: Color(0xFF1B2B46),
    bgSelected: Color(0xFF182C55),
    bgInverse: Color(0xFFF5F8FF),
    bgAccent: Color(0xFF8FB0FF),
    bgWarning: Color(0xFF3A2A0C),
    textPrimary: Color(0xFFF5F8FF),
    textSecondary: Color(0xFFDBE4F3),
    textMuted: Color(0xFFA8BAD1),
    textOnInverse: Color(0xFF0B1426),
    textAccent: Color(0xFF8FB0FF),
    textWarning: Color(0xFFFFC96E),
    textSuccess: Color(0xFF9AEEBD),
    textDanger: Color(0xFFFFACAD),
    borderDefault: Color(0xFF2A3B5C),
    borderStrong: Color(0xFFDBE4F3),
    borderSelected: Color(0xFF22407E),
    borderAccent: Color(0xFF8FB0FF),
    borderWarning: Color(0xFFFFC96E),
    borderDanger: Color(0xFFFFACAD),
    borderSuccess: Color(0xFF9AEEBD),
    iconPrimary: Color(0xFFF5F8FF),
    iconMuted: Color(0xFFA8BAD1),
    brandBlue: Color(0xFF2455C5),
    brandTeal: Color(0xFF2DCEBE),
    illustrationCoral: Color(0xFFFF5A36),
    illustrationInk: Color(0xFFDBE4F3),
    illustrationPaper: Color(0xFF1B2B46),
  );

  @override
  NbColors copyWith({
    Color? bgCanvas,
    Color? bgSurface,
    Color? bgRaised,
    Color? bgSelected,
    Color? bgInverse,
    Color? bgAccent,
    Color? bgWarning,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textOnInverse,
    Color? textAccent,
    Color? textWarning,
    Color? textSuccess,
    Color? textDanger,
    Color? borderDefault,
    Color? borderStrong,
    Color? borderSelected,
    Color? borderAccent,
    Color? borderWarning,
    Color? borderDanger,
    Color? borderSuccess,
    Color? iconPrimary,
    Color? iconMuted,
    Color? brandBlue,
    Color? brandTeal,
    Color? illustrationCoral,
    Color? illustrationInk,
    Color? illustrationPaper,
  }) {
    return NbColors(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgSurface: bgSurface ?? this.bgSurface,
      bgRaised: bgRaised ?? this.bgRaised,
      bgSelected: bgSelected ?? this.bgSelected,
      bgInverse: bgInverse ?? this.bgInverse,
      bgAccent: bgAccent ?? this.bgAccent,
      bgWarning: bgWarning ?? this.bgWarning,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textOnInverse: textOnInverse ?? this.textOnInverse,
      textAccent: textAccent ?? this.textAccent,
      textWarning: textWarning ?? this.textWarning,
      textSuccess: textSuccess ?? this.textSuccess,
      textDanger: textDanger ?? this.textDanger,
      borderDefault: borderDefault ?? this.borderDefault,
      borderStrong: borderStrong ?? this.borderStrong,
      borderSelected: borderSelected ?? this.borderSelected,
      borderAccent: borderAccent ?? this.borderAccent,
      borderWarning: borderWarning ?? this.borderWarning,
      borderDanger: borderDanger ?? this.borderDanger,
      borderSuccess: borderSuccess ?? this.borderSuccess,
      iconPrimary: iconPrimary ?? this.iconPrimary,
      iconMuted: iconMuted ?? this.iconMuted,
      brandBlue: brandBlue ?? this.brandBlue,
      brandTeal: brandTeal ?? this.brandTeal,
      illustrationCoral: illustrationCoral ?? this.illustrationCoral,
      illustrationInk: illustrationInk ?? this.illustrationInk,
      illustrationPaper: illustrationPaper ?? this.illustrationPaper,
    );
  }

  @override
  NbColors lerp(NbColors? other, double t) {
    if (other == null) return this;
    return NbColors(
      bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t)!,
      bgSurface: Color.lerp(bgSurface, other.bgSurface, t)!,
      bgRaised: Color.lerp(bgRaised, other.bgRaised, t)!,
      bgSelected: Color.lerp(bgSelected, other.bgSelected, t)!,
      bgInverse: Color.lerp(bgInverse, other.bgInverse, t)!,
      bgAccent: Color.lerp(bgAccent, other.bgAccent, t)!,
      bgWarning: Color.lerp(bgWarning, other.bgWarning, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textOnInverse: Color.lerp(textOnInverse, other.textOnInverse, t)!,
      textAccent: Color.lerp(textAccent, other.textAccent, t)!,
      textWarning: Color.lerp(textWarning, other.textWarning, t)!,
      textSuccess: Color.lerp(textSuccess, other.textSuccess, t)!,
      textDanger: Color.lerp(textDanger, other.textDanger, t)!,
      borderDefault: Color.lerp(borderDefault, other.borderDefault, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      borderSelected: Color.lerp(borderSelected, other.borderSelected, t)!,
      borderAccent: Color.lerp(borderAccent, other.borderAccent, t)!,
      borderWarning: Color.lerp(borderWarning, other.borderWarning, t)!,
      borderDanger: Color.lerp(borderDanger, other.borderDanger, t)!,
      borderSuccess: Color.lerp(borderSuccess, other.borderSuccess, t)!,
      iconPrimary: Color.lerp(iconPrimary, other.iconPrimary, t)!,
      iconMuted: Color.lerp(iconMuted, other.iconMuted, t)!,
      brandBlue: Color.lerp(brandBlue, other.brandBlue, t)!,
      brandTeal: Color.lerp(brandTeal, other.brandTeal, t)!,
      illustrationCoral: Color.lerp(
        illustrationCoral,
        other.illustrationCoral,
        t,
      )!,
      illustrationInk: Color.lerp(illustrationInk, other.illustrationInk, t)!,
      illustrationPaper: Color.lerp(
        illustrationPaper,
        other.illustrationPaper,
        t,
      )!,
    );
  }
}
