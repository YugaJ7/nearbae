import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Design-system snack bar styled strictly with tokens for light and dark mode.
///
/// Use [NbSnackBar.show] to replace any currently visible snack bar via the
/// nearest [ScaffoldMessenger].
abstract final class NbSnackBar {
  /// Builds a tokenized floating [SnackBar] displaying [message].
  static SnackBar build(
    BuildContext context, {
    required String message,
  }) {
    final c = context.nbColors;
    final t = context.nbText;

    return SnackBar(
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      backgroundColor: c.bgInverse,
      shape: RoundedRectangleBorder(
        borderRadius: NbRadius.all(NbRadius.lg),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: NbSpacing.lg,
        vertical: NbSpacing.md,
      ),
      content: Text(
        message,
        style: t.bodyDefault.copyWith(color: c.textOnInverse),
      ),
    );
  }

  /// Hides any active snack bar and shows a tokenized snack bar with [message].
  ///
  /// If [messenger] is omitted, uses `ScaffoldMessenger.maybeOf(context)`.
  static void show(
    BuildContext context,
    String message, {
    ScaffoldMessengerState? messenger,
  }) {
    final target = messenger ?? ScaffoldMessenger.maybeOf(context);
    if (target == null) return;
    target
      ..hideCurrentSnackBar()
      ..showSnackBar(build(context, message: message));
  }
}
