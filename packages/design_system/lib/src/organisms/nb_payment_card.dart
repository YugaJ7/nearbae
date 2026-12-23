import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_badge.dart';
import 'package:nearbae_design_system/src/atoms/nb_button.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Payment state shown on an [NbPaymentCard].
enum NbPaymentStatus { pending, sent, confirmed, cash }

/// Payment card: amount, payee label, status pill, and primary/secondary
/// action slots (e.g. Pay with UPI / Pay in cash; I paid / Not yet; Confirm /
/// Not received).
class NbPaymentCard extends StatelessWidget {
  const new({
    required this.amount,
    required this.payeeLabel,
    required this.status,
    required this.statusLabel,
    super.key,
    this.subtitle,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.isPrimaryLoading = false,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  final String amount;
  final String payeeLabel;
  final NbPaymentStatus status;
  final String statusLabel;
  final String? subtitle;
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;
  final bool isPrimaryLoading;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  NbBadgeTone get _badgeTone => switch (status) {
    NbPaymentStatus.pending => NbBadgeTone.warning,
    NbPaymentStatus.sent => NbBadgeTone.info,
    NbPaymentStatus.confirmed => NbBadgeTone.success,
    NbPaymentStatus.cash => NbBadgeTone.neutral,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final sub = subtitle;
    final primary = primaryActionLabel;
    final secondary = secondaryActionLabel;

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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        payeeLabel,
                        style: t.bodyStrong.copyWith(color: c.textPrimary),
                      ),
                      if (sub != null) ...[
                        const SizedBox(height: NbSpacing.xxs),
                        Text(
                          sub,
                          style: t.captionDefault.copyWith(color: c.textMuted),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: NbSpacing.md),
                Text(
                  amount,
                  style: t.headingList.copyWith(color: c.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: NbSpacing.sm),
            // Own row: long labels must not squeeze the name at 360 px, 1.3×.
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: NbBadge(label: statusLabel, tone: _badgeTone),
            ),
            if (primary != null || secondary != null) ...[
              const SizedBox(height: NbSpacing.lg),
              if (primary != null)
                NbButton(
                  label: primary,
                  onPressed: onPrimaryAction,
                  isLoading: isPrimaryLoading,
                ),
              if (primary != null && secondary != null)
                const SizedBox(height: NbSpacing.sm),
              if (secondary != null)
                NbButton(
                  label: secondary,
                  variant: NbButtonVariant.secondary,
                  onPressed: onSecondaryAction,
                ),
            ],
          ],
        ),
      ),
    );
  }
}
