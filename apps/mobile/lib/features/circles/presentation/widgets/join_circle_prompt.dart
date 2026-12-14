import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Home card prompting users who have not yet joined a circle to join one.
class JoinCirclePrompt extends StatelessWidget {
  /// Creates a [JoinCirclePrompt].
  const new({required this.onJoin, super.key});

  /// Called when the user taps the Join a circle action.
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSelected,
        borderRadius: NbRadius.all(NbRadius.xl),
        border: Border.all(color: c.borderDefault),
      ),
      child: Padding(
        padding: const EdgeInsets.all(NbSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const NbIconBadge(icon: NbIcons.shieldCheck),
                const SizedBox(width: NbSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.home_join_circle_title,
                        style: t.headingList.copyWith(color: c.textPrimary),
                      ),
                      const SizedBox(height: NbSpacing.xs),
                      Text(
                        l10n.home_join_circle_body,
                        style: t.bodyDefault.copyWith(color: c.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: NbSpacing.lg),
            NbButton(
              label: l10n.home_join_circle_action,
              onPressed: onJoin,
              compact: true,
            ),
          ],
        ),
      ),
    );
  }
}
