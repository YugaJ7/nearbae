import 'package:material_ui/material_ui.dart';

/// Elevation tokens.
///
/// SPEC §9 defines no shadows: surfaces are separated by `bg/*` colours and
/// `border/*` outlines. Only floating layers (sheets, toasts) get a soft
/// shadow. Values are provisional until the Figma "Design system" page is
/// exported (see docs/design-map.md).
abstract final class NbElevation {
  static const List<BoxShadow> none = [];

  /// Bottom sheets and toasts.
  static List<BoxShadow> floating(Color shadow) => [
    BoxShadow(color: shadow, blurRadius: 24, offset: const Offset(0, 8)),
  ];
}
