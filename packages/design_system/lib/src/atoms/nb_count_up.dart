import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';

/// Counts a figure up to [amount] (SPEC §11.4).
///
/// Starts from zero the first time and from the previous figure when [amount]
/// changes. Shows the final figure at once under reduce motion.
class NbCountUp extends StatelessWidget {
  const new({required this.amount, required this.builder, super.key});

  final int amount;

  /// Builds the figure for each step of the count.
  final Widget Function(BuildContext context, int value) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<int>(
    tween: IntTween(begin: 0, end: amount),
    duration: NbMotion.durationOf(context, NbMotion.slow),
    curve: NbMotion.countUpCurve,
    builder: (context, value, _) => builder(context, value),
  );
}
