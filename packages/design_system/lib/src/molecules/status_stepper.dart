import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Host → Paid → Ordered → Received progress (SPEC §9.5 Status stepper).
///
/// Steps before [currentIndex] are done, [currentIndex] is current, the rest
/// are upcoming. Labels come from ARB.
class StatusStepper extends StatelessWidget {
  const new({
    required this.labels,
    required this.currentIndex,
    super.key,
    this.semanticsLabelBuilder,
  });

  final List<String> labels;
  final int currentIndex;

  /// Builds the screen-reader summary, for example "Step 2 of 4: Paid".
  final String Function(int step, int total, String label)?
  semanticsLabelBuilder;

  static const double _dot = 10;
  static const double _currentDot = 16;

  @override
  Widget build(BuildContext context) {
    assert(labels.length >= 2, 'A stepper needs at least two steps');
    final c = context.nbColors;
    final t = context.nbText;
    final current = currentIndex.clamp(0, labels.length - 1);
    final summary =
        semanticsLabelBuilder?.call(
          current + 1,
          labels.length,
          labels[current],
        ) ??
        labels[current];
    return Semantics(
      label: summary,
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox(
            height: _currentDot,
            child: Row(
              children: [
                for (var i = 0; i < labels.length; i++) ...[
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: i == 0
                              ? const SizedBox()
                              : _Line(isDone: i <= current),
                        ),
                        _Dot(
                          size: i == current ? _currentDot : _dot,
                          color: i <= current ? c.textPrimary : c.borderDefault,
                        ),
                        Expanded(
                          child: i == labels.length - 1
                              ? const SizedBox()
                              : _Line(isDone: i < current),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: NbSpacing.md),
          Row(
            children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: NbSpacing.xxs,
                    ),
                    child: Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodyDefault.copyWith(
                        color: i <= current ? c.textPrimary : c.textMuted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const new({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}

class _Line extends StatelessWidget {
  const new({required this.isDone});

  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    return SizedBox(
      height: isDone ? 2 : 1,
      child: ColoredBox(color: isDone ? c.textPrimary : c.borderDefault),
    );
  }
}
