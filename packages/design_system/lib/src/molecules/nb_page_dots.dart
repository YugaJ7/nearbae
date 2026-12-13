import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Page indicator dots where the active page expands into an elongated pill.
///
/// Renders [SizedBox.shrink] when [count] is 0 or less. The caller supplies the
/// already-localised [semanticLabel] (for example, "Page 2 of 3").
class NbPageDots extends StatelessWidget {
  const new({
    required this.count,
    required this.index,
    required this.semanticLabel,
    super.key,
  });

  /// Total number of pages.
  final int count;

  /// Zero-based index of the active page (clamped into range).
  final int index;

  /// Full localised accessibility label for the indicator.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();

    final c = context.nbColors;
    final activeIndex = index.clamp(0, count - 1);
    final duration = NbMotion.durationOf(context, NbMotion.fast);

    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: NbSpacing.xs),
            AnimatedContainer(
              duration: duration,
              curve: NbMotion.fastCurve,
              width: i == activeIndex
                  ? NbSizes.pageDotActiveWidth
                  : NbSizes.pageDotSize,
              height: NbSizes.pageDotSize,
              decoration: BoxDecoration(
                color: i == activeIndex ? c.textPrimary : c.borderDefault,
                borderRadius: NbRadius.all(NbRadius.full),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
