import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_button.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Compact live-intent banner showing the user's active item, platform,
/// remaining time badge, and Edit / Stop actions.
class NbLiveIntentStrip extends StatelessWidget {
  const new({
    required this.itemLabel,
    required this.platformLabel,
    required this.minutesLeftLabel,
    required this.editLabel,
    required this.stopLabel,
    required this.onEdit,
    required this.onStop,
    super.key,
  });

  final String itemLabel;
  final String platformLabel;
  final String minutesLeftLabel;
  final String editLabel;
  final String stopLabel;
  final VoidCallback onEdit;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;

    return Container(
      padding: const EdgeInsets.all(NbSpacing.md),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: NbRadius.all(NbRadius.lg),
        border: Border.all(color: c.borderDefault),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      itemLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodyStrong.copyWith(color: c.textPrimary),
                    ),
                    const SizedBox(height: NbSpacing.xxs),
                    Text(
                      platformLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.captionDefault.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: NbSpacing.sm),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.bgWarning,
                  borderRadius: NbRadius.all(NbRadius.full),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: NbSpacing.sm,
                    vertical: NbSpacing.xs,
                  ),
                  child: Text(
                    minutesLeftLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.captionSmall.copyWith(color: c.textWarning),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: NbSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              NbButton(
                label: editLabel,
                onPressed: onEdit,
                variant: NbButtonVariant.text,
                isExpanded: false,
                compact: true,
              ),
              const SizedBox(width: NbSpacing.xs),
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
        ],
      ),
    );
  }
}
