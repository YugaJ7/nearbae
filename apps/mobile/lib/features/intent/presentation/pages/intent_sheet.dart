import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/presentation/cubit/intent_sheet_cubit.dart';
import 'package:nearbae/features/intent/presentation/widgets/intent_sheet_form.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Bottom sheet for posting a new live intent or editing an existing one.
///
/// Expects an [IntentSheetCubit] to be provided by the caller via
/// [BlocProvider].
class IntentSheet extends StatelessWidget {
  /// Creates an [IntentSheet].
  const new({
    required this.onClose,
    this.onSubmitted,
    this.onOpenAppSettings,
    this.onOpenLocationSettings,
    this.onOpenGroup,
    this.supportEmail = AppContact.supportEmail,
    super.key,
  });

  /// Called when the user taps the sheet close button.
  final VoidCallback onClose;

  /// Called when the intent is created or updated on the server.
  final ValueChanged<LiveIntent>? onSubmitted;

  /// Called when the user taps "Open settings" after permanent denial.
  final VoidCallback? onOpenAppSettings;

  /// Called when the user taps "Open settings" while location services are off.
  final VoidCallback? onOpenLocationSettings;

  /// Opens the user's current group when posting is blocked by it.
  final VoidCallback? onOpenGroup;

  /// Support contact email used when formatting account-level failures.
  final String supportEmail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocConsumer<IntentSheetCubit, IntentSheetState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status is IntentSheetSubmitted,
      listener: (context, state) {
        if (state.status case IntentSheetSubmitted(:final intent)) {
          onSubmitted?.call(intent);
        }
      },
      builder: (context, state) {
        final cubit = context.read<IntentSheetCubit>();
        final isBusy =
            state.status is IntentSheetFixingLocation ||
            state.status is IntentSheetSubmitting;

        final isSubmitting = state.status is IntentSheetSubmitting;

        // Back and barrier taps are ignored while a post is in flight, so the
        // result is not dropped mid-request.
        return PopScope(
          canPop: !isSubmitting,
          child: SheetScaffold(
            title: state.isEditing
                ? l10n.intent_sheet_edit_title
                : l10n.intent_sheet_title,
            closeLabel: l10n.common_cancel,
            onClose: isSubmitting ? () {} : onClose,
            actions: _buildActions(context, cubit, state, isBusy),
            child: IntentSheetForm(
              state: state,
              isBusy: isBusy,
              onPlatformChanged: cubit.setPlatform,
              onCartValueChanged: cubit.setCartValueInr,
              onGapChanged: cubit.setFreeDeliveryGapInr,
              onLandmarkChanged: cubit.setLandmark,
              onMoveLocationChanged: cubit.setMoveLocation,
            ),
          ),
        );
      },
    );
  }

  Widget _buildActions(
    BuildContext context,
    IntentSheetCubit cubit,
    IntentSheetState state,
    bool isBusy,
  ) {
    final banner = _statusBanner(context, cubit, state);
    final buttons = _buildActionButtons(context, cubit, state, isBusy);
    if (banner == null) return buttons;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        banner,
        const SizedBox(height: NbSpacing.md),
        buttons,
      ],
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    IntentSheetCubit cubit,
    IntentSheetState state,
    bool isBusy,
  ) {
    final l10n = context.l10n;

    if (state.status is IntentSheetSavedLocationFallback) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NbButton(
            label: l10n.intent_sheet_fallback_confirm,
            onPressed: () => cubit.confirmSavedLocation(),
          ),
          const SizedBox(height: NbSpacing.sm),
          NbButton(
            label: l10n.common_retry,
            variant: NbButtonVariant.secondary,
            onPressed: () => cubit.submit(),
          ),
        ],
      );
    }

    if (state.status case IntentSheetLocationFailed(:final reason)) {
      final settingsCallback = switch (reason) {
        LocationFixFailureReason.serviceOff => onOpenLocationSettings,
        LocationFixFailureReason.deniedForever => onOpenAppSettings,
        LocationFixFailureReason.denied ||
        LocationFixFailureReason.timeout => null,
      };
      if (settingsCallback != null) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NbButton(
              label: l10n.location_off_open_settings,
              onPressed: settingsCallback,
            ),
            const SizedBox(height: NbSpacing.sm),
            NbButton(
              label: l10n.common_retry,
              variant: NbButtonVariant.secondary,
              onPressed: () => cubit.submit(),
            ),
          ],
        );
      }
      return NbButton(
        label: l10n.common_retry,
        onPressed: () => cubit.submit(),
      );
    }

    if (state.status
        case IntentSheetBlocked(reason: IntentSheetBlockedReason.alreadyInGroup)
        when onOpenGroup != null) {
      return NbButton(label: l10n.group_open_active, onPressed: onOpenGroup);
    }

    final submitLabel = state.isEditing
        ? l10n.intent_sheet_submit_edit
        : l10n.intent_sheet_submit_create;

    return NbButton(
      label: submitLabel,
      isLoading: isBusy,
      onPressed: isBusy ? null : () => cubit.submit(),
    );
  }

  Widget? _statusBanner(
    BuildContext context,
    IntentSheetCubit cubit,
    IntentSheetState state,
  ) {
    final l10n = context.l10n;

    return switch (state.status) {
      IntentSheetEditing() ||
      IntentSheetInvalid() ||
      IntentSheetSubmitted() => null,
      IntentSheetFixingLocation() => _StatusCard(
        icon: NbIcons.locateFixed,
        title: l10n.intent_sheet_fixing_location,
      ),
      IntentSheetSubmitting() => _StatusCard(
        icon: NbIcons.send,
        title: l10n.intent_sheet_submitting,
      ),
      IntentSheetSavedLocationFallback(:final savedLocation) => _StatusCard(
        icon: NbIcons.mapPin,
        title: l10n.intent_sheet_fallback_title,
        body: switch (savedLocation.landmark?.trim()) {
          final landmark? when landmark.isNotEmpty =>
            l10n.intent_sheet_fallback_body(landmark),
          _ => l10n.intent_sheet_fallback_body_no_landmark,
        },
      ),
      IntentSheetLocationFailed(:final reason) => _StatusCard(
        icon: NbIcons.mapPin,
        title: l10n.intent_sheet_location_failed_title,
        body: switch (reason) {
          LocationFixFailureReason.serviceOff =>
            l10n.intent_sheet_location_failed_service_off,
          LocationFixFailureReason.denied =>
            l10n.intent_sheet_location_failed_denied,
          LocationFixFailureReason.deniedForever =>
            l10n.intent_sheet_location_failed_denied_forever,
          LocationFixFailureReason.timeout =>
            l10n.intent_sheet_location_failed_timeout,
        },
        isError: true,
      ),
      IntentSheetThrottled(:final retryAfterS) => _StatusCard(
        icon: NbIcons.clock,
        title: formatRetryAfter(l10n, retryAfterS),
        isError: true,
      ),
      IntentSheetOffline() => _StatusCard(
        icon: NbIcons.wifiOff,
        title: l10n.error_network,
        isError: true,
      ),
      IntentSheetServerWaking() => _StatusCard(
        icon: NbIcons.clock,
        title: l10n.error_server_waking,
      ),
      IntentSheetBlocked(:final reason) => _StatusCard(
        icon: NbIcons.triangleAlert,
        title: switch (reason) {
          IntentSheetBlockedReason.intentAlreadyActive =>
            l10n.error_intent_already_active,
          IntentSheetBlockedReason.intentNotActive =>
            l10n.error_intent_not_active,
          IntentSheetBlockedReason.alreadyInGroup =>
            l10n.intent_sheet_blocked_already_in_group,
          IntentSheetBlockedReason.legalAcceptanceRequired =>
            l10n.error_legal_acceptance_required,
          IntentSheetBlockedReason.onboardingIncomplete =>
            l10n.error_onboarding_incomplete,
        },
        isError: true,
      ),
      IntentSheetFailure(:final failure) => _StatusCard(
        icon: NbIcons.triangleAlert,
        title: failureMessage(l10n, failure, supportEmail: supportEmail),
        isError: true,
      ),
    };
  }
}

class _StatusCard extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    this.body,
    this.isError = false,
  });

  final NbIcons icon;
  final String title;
  final String? body;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final subtitle = body;

    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.bgRaised,
          borderRadius: NbRadius.all(NbRadius.md),
          border: Border.all(color: isError ? c.borderDanger : c.borderDefault),
        ),
        child: Padding(
          padding: const EdgeInsets.all(NbSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NbIcon(
                icon,
                size: NbSizes.iconSm,
                color: isError ? c.textDanger : c.iconPrimary,
              ),
              const SizedBox(width: NbSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: t.bodyStrong.copyWith(
                        color: isError ? c.textDanger : c.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: NbSpacing.xxs),
                      Text(
                        subtitle,
                        style: t.captionDefault.copyWith(color: c.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
