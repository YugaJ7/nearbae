import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_badge.dart';
import 'package:nearbae_design_system/src/atoms/nb_button.dart';
import 'package:nearbae_design_system/src/atoms/nb_divider.dart';
import 'package:nearbae_design_system/src/molecules/nb_item_row.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Single item entry inside [NbOrderMemberGroup].
@immutable
class NbOrderItem {
  const new({
    required this.name,
    this.quantity = 1,
    this.amount,
    this.statusBadge,
    this.statusBadgeTone = NbBadgeTone.warning,
    this.onEdit,
    this.editSemanticLabel,
    this.onRemove,
    this.removeSemanticLabel,
  });

  final String name;
  final int quantity;
  final String? amount;
  final String? statusBadge;
  final NbBadgeTone statusBadgeTone;
  final VoidCallback? onEdit;
  final String? editSemanticLabel;
  final VoidCallback? onRemove;
  final String? removeSemanticLabel;
}

/// Items belonging to one group member inside [NbOrderItemsCard].
@immutable
class NbOrderMemberGroup {
  const new({required this.memberName, required this.items, this.share});

  final String memberName;
  final String? share;
  final List<NbOrderItem> items;
}

/// "Items to add" card grouped per member with an optional platform app button.
class NbOrderItemsCard extends StatelessWidget {
  const new({
    required this.title,
    required this.groups,
    super.key,
    this.platformActionLabel,
    this.onOpenPlatform,
  });

  /// Overline header, e.g. `"Items to add"` (shown uppercase).
  final String title;
  final List<NbOrderMemberGroup> groups;

  /// Optional button label, e.g. `"Open Blinkit app"`.
  final String? platformActionLabel;
  final VoidCallback? onOpenPlatform;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final actionLabel = platformActionLabel;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: NbRadius.all(NbRadius.md),
        border: Border.all(color: c.borderDefault),
      ),
      child: Padding(
        padding: const EdgeInsets.all(NbSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title.toUpperCase(),
              style: t.monoOverline.copyWith(color: c.textMuted),
            ),
            const SizedBox(height: NbSpacing.md),
            for (var i = 0; i < groups.length; i++) ...[
              if (i > 0) ...[
                const SizedBox(height: NbSpacing.sm),
                const NbDivider(),
                const SizedBox(height: NbSpacing.sm),
              ],
              _MemberSection(group: groups[i]),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: NbSpacing.lg),
              NbButton(
                label: actionLabel,
                variant: NbButtonVariant.secondary,
                onPressed: onOpenPlatform,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MemberSection extends StatelessWidget {
  const new({required this.group});

  final NbOrderMemberGroup group;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final share = group.share;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                group.memberName,
                style: t.labelDefault.copyWith(color: c.textSecondary),
              ),
            ),
            if (share != null) ...[
              const SizedBox(width: NbSpacing.sm),
              Text(share, style: t.bodyStrong.copyWith(color: c.textPrimary)),
            ],
          ],
        ),
        const SizedBox(height: NbSpacing.xs),
        for (final item in group.items)
          NbItemRow(
            name: item.name,
            quantity: item.quantity,
            amount: item.amount,
            statusBadge: item.statusBadge,
            statusBadgeTone: item.statusBadgeTone,
            onEdit: item.onEdit,
            editSemanticLabel: item.editSemanticLabel,
            onRemove: item.onRemove,
            removeSemanticLabel: item.removeSemanticLabel,
          ),
      ],
    );
  }
}
