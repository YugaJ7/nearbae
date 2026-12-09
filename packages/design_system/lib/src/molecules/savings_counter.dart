import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';
import 'package:nearbae_design_system/src/tokens/nb_typography.dart';

/// Formats a whole-rupee amount for display, for example `₹240`.
typedef SavingsFormatter = String Function(int amount);

/// "Delivery fees saved" hero number on Home (SPEC §9.5, §11).
///
/// Counts up from the previous [amount] with motion/slow; jumps straight to
/// the value under reduce motion. The figure uses the mono/number metrics
/// (70/76, −8 %) in Inter 800, which is what `design/Home.png` shows (the
/// spec's IBM Plex Mono is used for overlines only; see design-map).
class SavingsCounter extends StatelessWidget {
  const new({
    required this.overline,
    required this.amount,
    required this.format,
    super.key,
    this.caption,
  });

  /// For example "Delivery fees saved" (shown uppercase).
  final String overline;
  final int amount;
  final SavingsFormatter format;

  /// For example "Across 8 pooled orders".
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final figure = t.monoNumber.copyWith(
      fontFamily: nbFontInter,
      package: nbPackage,
      fontWeight: FontWeight.w800,
      color: c.textPrimary,
    );
    final cap = caption;
    return Semantics(
      label: [overline, format(amount), ?cap].join(', '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            overline.toUpperCase(),
            style: t.monoOverline.copyWith(color: c.textWarning),
          ),
          const SizedBox(height: NbSpacing.sm),
          TweenAnimationBuilder<int>(
            tween: IntTween(end: amount),
            duration: NbMotion.durationOf(context, NbMotion.slow),
            curve: NbMotion.countUpCurve,
            builder: (context, value, _) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(format(value), maxLines: 1, style: figure),
            ),
          ),
          if (cap != null) ...[
            const SizedBox(height: NbSpacing.sm),
            Text(cap, style: t.bodyDefault.copyWith(color: c.textMuted)),
          ],
        ],
      ),
    );
  }
}
