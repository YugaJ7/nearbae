import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Bottom sheet showing a live 60-second countdown while waiting for a
/// neighbour to respond to an outgoing join request.
class RequestSentSheet extends StatelessWidget {
  /// Creates a [RequestSentSheet].
  const new({
    required this.request,
    required this.remaining,
    required this.onCancel,
    required this.onDismiss,
    super.key,
    this.isCancelling = false,
  });

  /// The pending outgoing request.
  final JoinRequest request;

  /// Remaining countdown duration.
  final Duration remaining;

  /// Called when the user taps "Cancel request".
  final VoidCallback onCancel;

  /// Called when the user closes the sheet without cancelling.
  final VoidCallback onDismiss;

  /// Whether a cancel request is currently in flight.
  final bool isCancelling;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final seconds = remaining.inSeconds;
    final circle = request.to.verifiedCircleName;

    return SheetScaffold(
      title: l10n.requests_sent_title,
      closeLabel: l10n.common_back,
      onClose: onDismiss,
      actions: NbButton(
        label: l10n.requests_sent_cancel,
        variant: NbButtonVariant.secondary,
        isLoading: isCancelling,
        onPressed: onCancel,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.requests_sent_waiting(request.to.name),
                  style: t.headingSection.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(width: NbSpacing.sm),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.bgSelected,
                  borderRadius: NbRadius.all(NbRadius.sm),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: NbSpacing.sm,
                    vertical: NbSpacing.xs,
                  ),
                  child: Text(
                    formatApproxDistance(l10n, request.distanceM),
                    style: t.monoOverline.copyWith(color: c.textAccent),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: NbSpacing.lg),
          NbCountdownRing(
            remaining: remaining,
            caption: l10n.requests_sent_seconds_left(seconds),
            semanticLabel: l10n.requests_sent_seconds_left(seconds),
          ),
          const SizedBox(height: NbSpacing.lg),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.bgCanvas,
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
                    children: [
                      NbAvatar(name: request.to.name),
                      const SizedBox(width: NbSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              request.to.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.bodyStrong.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                            if (circle != null) ...[
                              const SizedBox(height: NbSpacing.xxs),
                              Text(
                                circle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.captionDefault.copyWith(
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (circle != null)
                        NbVerifiedBadge(semanticLabel: circle),
                    ],
                  ),
                  const SizedBox(height: NbSpacing.md),
                  const NbDivider(),
                  const SizedBox(height: NbSpacing.xs),
                  DetailRow(
                    label: l10n.intent_sheet_platform_label,
                    value: formatPlatformName(l10n, request.platform),
                  ),
                  DetailRow(
                    label: l10n.intent_sheet_cart_label,
                    value: formatAmountInr(l10n, request.fromCartValueInr),
                    isEmphasised: true,
                  ),
                  DetailRow(
                    label: l10n.intent_sheet_gap_label,
                    value: formatAmountInr(l10n, request.fromGapInr),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
