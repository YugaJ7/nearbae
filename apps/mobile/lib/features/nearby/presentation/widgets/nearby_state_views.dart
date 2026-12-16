import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Skeleton loading view for [NearbyInitial] and [NearbyLoading].
class NearbyLoadingView extends StatelessWidget {
  /// Creates a [NearbyLoadingView].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Semantics(
      label: l10n.common_loading_label,
      excludeSemantics: true,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NbSkeleton(height: NbSizes.avatarLg * 3),
          SizedBox(height: NbSpacing.lg),
          NbSkeleton(height: NbSizes.minTapTarget),
          SizedBox(height: NbSpacing.sm),
          NbSkeleton(height: NbSizes.minTapTarget),
        ],
      ),
    );
  }
}

/// Scanning / auto-widening state view for [NearbyScanning].
class NearbyScanningView extends StatelessWidget {
  /// Creates a [NearbyScanningView].
  const new({
    required this.radiusM,
    required this.onWaitInBackground,
    super.key,
  });

  final RadiusM radiusM;
  final VoidCallback onWaitInBackground;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final l10n = context.l10n;

    return StateScreen(
      illustration: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NbRadarPing(child: NbIcon(NbIcons.locateFixed, color: c.textAccent)),
          const SizedBox(height: NbSpacing.lg),
          NbRangeIndicator(
            rangeM: radiusM.metres,
            isWidening: true,
            rangeLabel: formatRangeWithin(l10n, radiusM),
            wideningLabel: l10n.nearby_scanning_widening,
          ),
        ],
      ),
      title: l10n.nearby_scanning_title(radiusM.metres),
      body: l10n.nearby_scanning_body,
      primaryLabel: l10n.nearby_wait_in_background,
      onPrimary: onWaitInBackground,
    );
  }
}

/// Empty state view when widening reached 500 m with nobody nearby.
class NearbyNobodyNearbyView extends StatelessWidget {
  /// Creates a [NearbyNobodyNearbyView].
  const new({
    required this.onWaitInBackground,
    required this.onRetry,
    super.key,
  });

  final VoidCallback onWaitInBackground;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return StateScreen(
      icon: NbIcons.users,
      title: l10n.nearby_nobody_title,
      body: l10n.nearby_nobody_body,
      primaryLabel: l10n.nearby_wait_in_background,
      onPrimary: onWaitInBackground,
      secondaryLabel: l10n.common_retry,
      onSecondary: onRetry,
    );
  }
}

/// State view when Nearby is opened without a live intent.
class NearbyIntentRequiredView extends StatelessWidget {
  /// Creates a [NearbyIntentRequiredView].
  const new({required this.onCreateIntent, super.key});

  final VoidCallback onCreateIntent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return StateScreen(
      icon: NbIcons.plus,
      title: l10n.nearby_intent_required_title,
      body: l10n.nearby_intent_required_body,
      primaryLabel: l10n.nearby_intent_required_cta,
      onPrimary: onCreateIntent,
    );
  }
}

/// State view when the user's live intent ended (expired, cancelled, matched).
class NearbyIntentEndedView extends StatelessWidget {
  /// Creates a [NearbyIntentEndedView].
  const new({
    required this.reason,
    required this.onCreateIntent,
    this.onPostAgain,
    super.key,
  });

  final LiveIntentEndReason reason;
  final VoidCallback? onPostAgain;
  final VoidCallback onCreateIntent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final postAgain = onPostAgain;

    return switch (reason) {
      LiveIntentEndReason.expired => StateScreen(
        icon: NbIcons.clock,
        title: l10n.nearby_intent_expired_title,
        body: l10n.nearby_intent_expired_body,
        primaryLabel: postAgain != null
            ? l10n.nearby_ended_post_again
            : l10n.nearby_intent_required_cta,
        onPrimary: postAgain ?? onCreateIntent,
        secondaryLabel: postAgain != null
            ? l10n.nearby_intent_required_cta
            : null,
        onSecondary: postAgain != null ? onCreateIntent : null,
      ),
      LiveIntentEndReason.cancelled => StateScreen(
        icon: NbIcons.circleX,
        title: l10n.nearby_intent_cancelled_title,
        body: l10n.nearby_intent_cancelled_body,
        primaryLabel: l10n.nearby_intent_required_cta,
        onPrimary: onCreateIntent,
      ),
      LiveIntentEndReason.matched => StateScreen(
        icon: NbIcons.circleCheck,
        title: l10n.nearby_intent_matched_title,
        body: l10n.nearby_intent_matched_body,
      ),
    };
  }
}

/// Offline state view for [NearbyOffline].
class NearbyOfflineView extends StatelessWidget {
  /// Creates a [NearbyOfflineView].
  const new({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return StateScreen(
      icon: NbIcons.wifiOff,
      title: l10n.nearby_offline_title,
      body: l10n.nearby_offline_body,
      primaryLabel: l10n.common_retry,
      onPrimary: onRetry,
    );
  }
}

/// Server-waking state view for [NearbyServerWaking].
class NearbyServerWakingView extends StatelessWidget {
  /// Creates a [NearbyServerWakingView].
  const new({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return StateScreen(
      icon: NbIcons.clock,
      title: l10n.nearby_server_waking_title,
      body: l10n.error_server_waking,
      primaryLabel: l10n.common_retry,
      onPrimary: onRetry,
    );
  }
}

/// Blocked state view for [NearbyBlocked].
class NearbyBlockedView extends StatelessWidget {
  /// Creates a [NearbyBlockedView].
  const new({required this.reason, super.key});

  final NearbyBlockedReason reason;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final body = switch (reason) {
      NearbyBlockedReason.intentNotActive => l10n.error_intent_not_active,
      NearbyBlockedReason.alreadyInGroup =>
        l10n.intent_sheet_blocked_already_in_group,
      NearbyBlockedReason.legalAcceptanceRequired =>
        l10n.error_legal_acceptance_required,
      NearbyBlockedReason.onboardingIncomplete =>
        l10n.error_onboarding_incomplete,
    };

    return StateScreen(
      icon: NbIcons.triangleAlert,
      title: l10n.nearby_blocked_title,
      body: body,
    );
  }
}

/// Generic failure state view for [NearbyFailure].
class NearbyFailureView extends StatelessWidget {
  /// Creates a [NearbyFailureView].
  const new({
    required this.failure,
    required this.supportEmail,
    required this.onRetry,
    super.key,
  });

  final AppFailure failure;
  final String supportEmail;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return StateScreen(
      icon: NbIcons.triangleAlert,
      title: l10n.nearby_blocked_title,
      body: failureMessage(l10n, failure, supportEmail: supportEmail),
      primaryLabel: l10n.common_retry,
      onPrimary: onRetry,
    );
  }
}
