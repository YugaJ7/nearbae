import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/presentation/group_formatters.dart';
import 'package:nearbae/features/group/presentation/group_view_model.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// "Order split" card: one row per active member with share and payment
/// badge. Rows the host can act on are tappable ([onMemberTap]).
class GroupSplitCard extends StatelessWidget {
  /// Creates a [GroupSplitCard].
  const new({
    required this.group,
    required this.meId,
    required this.onMemberTap,
    super.key,
  });

  /// Current group snapshot.
  final Group group;

  /// Signed-in user id.
  final String meId;

  /// Called with a member the host can act on.
  final ValueChanged<GroupMember> onMemberTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final members = group.activeMembers;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: Border(
          top: BorderSide(color: c.borderStrong, width: NbSpacing.xxs),
          left: BorderSide(color: c.borderDefault),
          right: BorderSide(color: c.borderDefault),
          bottom: BorderSide(color: c.borderDefault),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(NbSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.group_split_overline.toUpperCase(),
                    style: t.monoOverline.copyWith(color: c.textMuted),
                  ),
                ),
                NbBadge(
                  label: l10n.group_split_count(
                    members.length,
                    maxGroupMembers,
                  ),
                  tone: NbBadgeTone.neutral,
                ),
              ],
            ),
            for (var i = 0; i < members.length; i++) ...[
              if (i > 0) const NbDivider(),
              _SplitRow(
                group: group,
                member: members[i],
                meId: meId,
                onTap: hostActionsFor(group, members[i], meId).isEmpty
                    ? null
                    : () => onMemberTap(members[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SplitRow extends StatelessWidget {
  const new({
    required this.group,
    required this.member,
    required this.meId,
    required this.onTap,
  });

  final Group group;
  final GroupMember member;
  final String meId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final badge = paymentBadgeOf(member);
    final isHost = member.role == GroupMemberRole.host;
    final role = isHost ? l10n.group_host_label : l10n.group_role_joiner;
    final items = itemsSummary(l10n, member.items);
    final detail = items.isEmpty ? role : l10n.group_member_detail(role, items);
    final name = member.userId == meId
        ? '${member.firstName} (${l10n.group_you_label})'
        : member.firstName;

    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: NbSpacing.md),
      child: Row(
        children: [
          NbAvatar(
            name: member.firstName,
            size: NbAvatarSize.md,
            shape: NbAvatarShape.rounded,
          ),
          const SizedBox(width: NbSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyStrong.copyWith(color: c.textPrimary),
                ),
                Text(
                  detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.captionDefault.copyWith(color: c.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: NbSpacing.sm),
          Text(
            rupees(l10n, member.shareInr),
            style: t.bodyStrong.copyWith(color: c.textPrimary),
          ),
          const SizedBox(width: NbSpacing.sm),
          NbBadge(
            label: paymentBadgeLabel(l10n, badge),
            tone: paymentBadgeTone(badge),
          ),
        ],
      ),
    );

    final tap = onTap;
    if (tap == null) return row;
    return Semantics(
      button: true,
      label: l10n.group_member_actions_semantic(member.firstName),
      child: NbPressable(onTap: tap, child: row),
    );
  }
}
