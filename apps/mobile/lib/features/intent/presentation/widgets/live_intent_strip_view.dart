import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Live-intent strip wired to [LiveIntentCubit].
///
/// Renders [NbLiveIntentStrip] when [LiveIntentState] is [LiveIntentActive],
/// confirms before stopping, and surfaces transient
/// [LiveIntentActive.actionFailure] errors via [NbSnackBar] without hiding the
/// strip.
class LiveIntentStripView extends StatelessWidget {
  /// Creates a [LiveIntentStripView].
  const new({
    required this.onEdit,
    this.supportEmail = AppContact.supportEmail,
    this.showActionFailureSnackbar = true,
    super.key,
  });

  /// Called when the user taps Edit on the active strip.
  final ValueChanged<LiveIntent> onEdit;

  /// Support contact email used when formatting account-level failures.
  final String supportEmail;

  /// Whether this widget should display [NbSnackBar] for
  /// [LiveIntentActive.actionFailure]. Set to `false` when an ancestor page
  /// already listens for [LiveIntentActive.actionFailure].
  final bool showActionFailureSnackbar;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocConsumer<LiveIntentCubit, LiveIntentState>(
      listenWhen: (previous, current) {
        if (!showActionFailureSnackbar) return false;
        if (current is! LiveIntentActive) return false;
        final nextFailure = current.actionFailure;
        if (nextFailure == null) return false;
        final prevFailure = previous is LiveIntentActive
            ? previous.actionFailure
            : null;
        return nextFailure != prevFailure;
      },
      listener: (context, state) {
        if (state is LiveIntentActive && state.actionFailure != null) {
          NbSnackBar.show(
            context,
            failureMessage(
              l10n,
              state.actionFailure!,
              supportEmail: supportEmail,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is! LiveIntentActive) {
          return const SizedBox.shrink();
        }

        final intent = state.intent;
        final amountLabel = formatAmountInr(l10n, intent.amountInr);
        final itemLabel = switch (intent.mode) {
          IntentMode.needItem => l10n.intent_strip_need_item(
            intent.itemName,
            amountLabel,
          ),
          IntentMode.ordering => l10n.intent_strip_ordering(
            intent.itemName,
            amountLabel,
          ),
        };
        final platformName = formatPlatformName(l10n, intent.platform);
        final timeLeftText = formatTimeLeft(l10n, state.timeLeft);
        final platformLabel = l10n.intent_strip_platform_line(
          platformName,
          timeLeftText,
        );
        final expiringMinutes = state.expiringMinutesLeft;
        final badgeLabel = expiringMinutes != null
            ? l10n.intent_strip_expiring_soon(expiringMinutes)
            : timeLeftText;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NbLiveIntentStrip(
              itemLabel: itemLabel,
              platformLabel: platformLabel,
              minutesLeftLabel: badgeLabel,
              editLabel: l10n.intent_strip_edit,
              stopLabel: l10n.intent_strip_stop,
              onEdit: state.isActing ? () {} : () => onEdit(intent),
              onStop: state.isActing ? () {} : () => _confirmStop(context),
            ),
            if (expiringMinutes != null) ...[
              const SizedBox(height: NbSpacing.xs),
              NbButton(
                label: l10n.intent_strip_renew,
                variant: NbButtonVariant.secondary,
                isLoading: state.isActing,
                onPressed: state.isActing
                    ? null
                    : () => context.read<LiveIntentCubit>().renew(),
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _confirmStop(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<LiveIntentCubit>();
    final confirmed = await NbConfirmDialog.show(
      context,
      title: l10n.intent_strip_stop_confirm_title,
      message: l10n.intent_strip_stop_confirm_body,
      confirmLabel: l10n.intent_strip_stop_confirm_action,
      cancelLabel: l10n.common_cancel,
      destructive: true,
    );
    if (confirmed == true && context.mounted) {
      await cubit.stop();
    }
  }
}
