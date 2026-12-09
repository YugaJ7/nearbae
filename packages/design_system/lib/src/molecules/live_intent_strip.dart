import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_button.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// The user's live intent with Edit and Stop actions (Nearby header).
class LiveIntentStrip extends StatelessWidget {
  const new({
    required this.title,
    required this.subtitle,
    required this.editLabel,
    required this.stopLabel,
    required this.onEdit,
    required this.onStop,
    super.key,
  });

  /// For example "You need Cold coffee · ₹58".
  final String title;

  /// For example "Blinkit · Live for 24 more min".
  final String subtitle;
  final String editLabel;
  final String stopLabel;
  final VoidCallback? onEdit;
  final VoidCallback? onStop;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    return Container(
      padding: const EdgeInsetsDirectional.only(
        start: NbSpacing.lg,
        end: NbSpacing.xs,
        top: NbSpacing.md,
        bottom: NbSpacing.md,
      ),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: NbRadius.all(NbRadius.lg),
        border: Border.all(color: c.borderDefault),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyStrong.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: NbSpacing.xxs),
                Text(
                  subtitle,
                  style: t.captionDefault.copyWith(color: c.textMuted),
                ),
              ],
            ),
          ),
          NbButton(
            label: editLabel,
            onPressed: onEdit,
            variant: NbButtonVariant.text,
            isExpanded: false,
            compact: true,
          ),
          NbButton(
            label: stopLabel,
            onPressed: onStop,
            variant: NbButtonVariant.text,
            isExpanded: false,
            isDestructive: true,
            compact: true,
          ),
        ],
      ),
    );
  }
}
