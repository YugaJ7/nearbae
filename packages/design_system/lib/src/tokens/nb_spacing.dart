/// Spacing scale in logical px (SPEC §9.3). Logical px equal Figma px (§9.7).
abstract final class NbSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Horizontal padding of every screen on compact widths.
  static const double screenHorizontal = xl;

  /// Gap between sections of a screen.
  static const double sectionGap = xl;

  /// Default gap between list items (the spec allows 8–12).
  static const double itemGap = sm;

  /// Vertical content padding inside NbInput to centre 20 px text in 52 px.
  static const double inputVertical = 15;
}
