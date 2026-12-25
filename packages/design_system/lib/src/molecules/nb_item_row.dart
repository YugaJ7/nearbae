import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_badge.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Item line: name, `×qty` (hidden when 1), optional amount, and optional
/// trailing status badge or edit/remove actions.
class NbItemRow extends StatelessWidget {
  const new({
    required this.name,
    super.key,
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

  /// Optional formatted price, e.g. `"₹58"`.
  final String? amount;

  /// Optional trailing badge, e.g. `"Out of stock"`.
  final String? statusBadge;
  final NbBadgeTone statusBadgeTone;
  final VoidCallback? onEdit;
  final String? editSemanticLabel;
  final VoidCallback? onRemove;
  final String? removeSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final title = quantity > 1 ? '$name ×$quantity' : name;
    final badge = statusBadge;
    final amt = amount;
    final edit = onEdit;
    final remove = onRemove;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NbSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: t.bodyDefault.copyWith(color: c.textPrimary),
            ),
          ),
          if (amt != null) ...[
            const SizedBox(width: NbSpacing.sm),
            Text(amt, style: t.bodyStrong.copyWith(color: c.textPrimary)),
          ],
          if (badge != null) ...[
            const SizedBox(width: NbSpacing.sm),
            NbBadge(label: badge, tone: statusBadgeTone),
          ],
          if (edit != null) ...[
            const SizedBox(width: NbSpacing.xs),
            _RowIconAction(
              icon: NbIcons.squarePen,
              color: c.iconMuted,
              semanticLabel: editSemanticLabel ?? name,
              onTap: edit,
            ),
          ],
          if (remove != null) ...[
            const SizedBox(width: NbSpacing.xs),
            _RowIconAction(
              icon: NbIcons.trash2,
              color: c.textDanger,
              semanticLabel: removeSemanticLabel ?? name,
              onTap: remove,
            ),
          ],
        ],
      ),
    );
  }
}

class _RowIconAction extends StatelessWidget {
  const new({
    required this.icon,
    required this.color,
    required this.semanticLabel,
    required this.onTap,
  });

  final NbIcons icon;
  final Color color;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: NbPressable(
        onTap: onTap,
        child: SizedBox.square(
          dimension: NbSizes.minTapTarget,
          child: Center(
            child: NbIcon(icon, size: NbSizes.iconSm, color: color),
          ),
        ),
      ),
    );
  }
}
