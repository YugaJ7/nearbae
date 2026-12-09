import 'package:material_ui/material_ui.dart';

/// Motion tokens (SPEC §9.6).
///
/// Use [NbMotion.durationOf] so that animations collapse to [Duration.zero]
/// when the system "reduce motion" setting is on.
abstract final class NbMotion {
  /// Taps, toggles, chip select, button press scale.
  static const Duration fast = Duration(milliseconds: 120);
  static const Curve fastCurve = Curves.easeOut;

  /// Sheets, cards, list item entrance, page elements.
  static const Duration medium = Duration(milliseconds: 240);
  static const Curve mediumCurve = Curves.easeInOutCubic;

  /// Match celebration, avatar pop-in.
  static const Duration slow = Duration(milliseconds: 400);
  static const Curve slowCurve = Curves.easeOutBack;

  /// Hero savings count-up.
  static const Curve countUpCurve = Curves.easeOutCubic;

  /// Skeleton shimmer pulse, looped.
  static const Duration skeletonPulse = Duration(milliseconds: 1200);

  /// Radar sweep, looped.
  static const Duration radar = Duration(milliseconds: 2400);
  static const Curve radarCurve = Curves.linear;

  /// Delay between list items in a staggered entrance.
  static const Duration staggerStep = Duration(milliseconds: 40);

  /// Items after this index enter without extra delay.
  static const int staggerMaxItems = 8;

  /// Scale applied to a pressed button.
  static const double pressedScale = 0.97;

  /// Whether the platform asks for reduced motion.
  static bool reduceMotion(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or [Duration.zero] when reduce motion is on.
  static Duration durationOf(BuildContext context, Duration duration) =>
      reduceMotion(context) ? Duration.zero : duration;

  /// Stagger delay for the item at [index].
  static Duration staggerDelay(int index) =>
      staggerStep * (index < staggerMaxItems ? index : staggerMaxItems);
}
