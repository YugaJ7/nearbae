import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/presentation/group_view_model.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Big title, platform badge, member line and the Host → Received stepper.
class GroupSummaryHeader extends StatelessWidget {
  /// Creates a [GroupSummaryHeader].
  const new({required this.group, required this.me, super.key});

  /// Current group snapshot.
  final Group group;

  /// The signed-in member, if still in the group.
  final GroupMember? me;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final platform = formatPlatformName(l10n, group.platform);
    final active = group.activeMembers;
    final isHost = me != null && group.isHost(me!.userId);
    final subtitle = isHost
        ? l10n.group_subtitle_hosting(active.length, maxGroupMembers)
        : active.map((m) => m.firstName).join(' · ');
    final title = group.status == GroupStatus.ordered
        ? l10n.group_ordered_title
        : l10n.group_title(platform);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: t.displayScreen.copyWith(color: c.textPrimary),
                ),
              ),
            ),
            const SizedBox(width: NbSpacing.md),
            NbBadge(label: platform),
          ],
        ),
        const SizedBox(height: NbSpacing.sm),
        Text(subtitle, style: t.bodyDefault.copyWith(color: c.textMuted)),
        const SizedBox(height: NbSpacing.xl),
        StatusStepper(
          labels: [
            l10n.group_step_host,
            l10n.group_step_paid,
            l10n.group_step_ordered,
            l10n.group_step_received,
          ],
          currentIndex: groupStepIndex(group, me),
        ),
      ],
    );
  }
}
