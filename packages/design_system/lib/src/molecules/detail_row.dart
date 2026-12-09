import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Label on the left, value on the right ("Item · Cold coffee").
class DetailRow extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    super.key,
    this.isEmphasised = false,
  });

  final String label;
  final String value;

  /// Uses `body/strong` for the value (totals, your share).
  final bool isEmphasised;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NbSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: t.bodyDefault.copyWith(color: c.textMuted),
            ),
          ),
          const SizedBox(width: NbSpacing.lg),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: (isEmphasised ? t.bodyStrong : t.bodyDefault).copyWith(
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
