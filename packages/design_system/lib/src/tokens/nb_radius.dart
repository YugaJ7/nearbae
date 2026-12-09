import 'package:material_ui/material_ui.dart';

/// Corner radii (SPEC §9.4).
abstract final class NbRadius {
  /// Badges.
  static const double xs = 4;

  /// Buttons, chips, inputs.
  static const double sm = 8;

  /// Icon buttons, compact cards.
  static const double control = 9;

  /// Cards.
  static const double md = 10;

  /// Sheets, strips.
  static const double lg = 12;

  /// Map, large cards.
  static const double xl = 16;

  /// Pill markers.
  static const double xxl = 22;

  /// Circles, toggles.
  static const double full = 999;

  static BorderRadius all(double radius) =>
      BorderRadius.all(Radius.circular(radius));
}
