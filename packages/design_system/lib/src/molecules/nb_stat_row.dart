import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Colour of the figure in an [NbStat].
enum NbStatTone {
  /// `text/primary`.
  neutral,

  /// `text/warning`: money saved.
  savings,

  /// `text/success`: good ratings.
  positive,
}

/// One figure of an [NbStatRow].
@immutable
class NbStat {
  const new({
    required this.value,
    required this.label,
    this.tone = NbStatTone.neutral,
    this.semanticLabel,
  });

  /// Formatted figure, e.g. `₹240`.
  final String value;

  /// Short caption shown in capitals below the figure.
  final String label;
  final NbStatTone tone;

  /// Read instead of `value, label`, for figures that need explaining.
  final String? semanticLabel;
}

/// Equal columns of figures with a caption each (Profile, SPEC §9.5).
class NbStatRow extends StatelessWidget {
  const new({required this.stats, super.key});

  final List<NbStat> stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, stat) in stats.indexed) ...[
          if (index > 0) const SizedBox(width: NbSpacing.md),
          Expanded(child: _StatColumn(stat: stat)),
        ],
      ],
    );
  }
}

class _StatColumn extends StatelessWidget {
  const new({required this.stat});

  final NbStat stat;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    return Semantics(
      label: stat.semanticLabel ?? '${stat.value}, ${stat.label}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              stat.value,
              maxLines: 1,
              style: t.titleLarge.copyWith(
                color: switch (stat.tone) {
                  NbStatTone.neutral => c.textPrimary,
                  NbStatTone.savings => c.textWarning,
                  NbStatTone.positive => c.textSuccess,
                },
              ),
            ),
          ),
          const SizedBox(height: NbSpacing.xs),
          Text(
            stat.label.toUpperCase(),
            style: t.monoOverline.copyWith(color: c.textMuted),
          ),
        ],
      ),
    );
  }
}
