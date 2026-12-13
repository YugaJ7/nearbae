import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// App-wide skeleton loading placeholder built from [NbSkeleton] blocks.
///
/// [NbSkeleton] automatically stops its pulse animation when platform reduce
/// motion is enabled. Announces loading to screen readers via a [Semantics]
/// live region while excluding the decorative skeleton blocks.
class LoadingStateView extends StatelessWidget {
  /// Creates a loading state view with [itemCount] placeholder blocks.
  const new({super.key, this.itemCount = 3, this.semanticLabel});

  /// Number of skeleton placeholder rows to display.
  final int itemCount;

  /// Optional screen-reader label overriding the default localized label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel ?? context.l10n.common_loading_label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(NbSpacing.screenHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const NbSkeleton(
                height: NbSizes.stateIconTile,
                radius: NbRadius.md,
              ),
              for (var i = 0; i < itemCount; i++) ...[
                const SizedBox(height: NbSpacing.sectionGap),
                const _SkeletonRow(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        NbSkeleton(height: NbSizes.avatarLg, isCircle: true),
        SizedBox(width: NbSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NbSkeleton(),
              SizedBox(height: NbSpacing.sm),
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.65,
                child: NbSkeleton(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Full-screen error state displaying [message] with an optional retry action.
class ErrorStateView extends StatelessWidget {
  /// Creates an error state view.
  const new({required this.message, this.onRetry, super.key});

  /// Localized error message shown to the user.
  final String message;

  /// Optional callback invoked when the user taps the retry button.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return StateScreen(
      icon: NbIcons.triangleAlert,
      title: message,
      primaryLabel: onRetry != null ? context.l10n.common_retry : null,
      onPrimary: onRetry,
    );
  }
}

/// Full-screen offline state shown when there is no network connectivity.
class OfflineStateView extends StatelessWidget {
  /// Creates an offline state view with an optional retry callback.
  const new({this.onRetry, super.key});

  /// Optional callback invoked when the user taps the retry button.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StateScreen(
      icon: NbIcons.wifiOff,
      title: l10n.error_network,
      primaryLabel: onRetry != null ? l10n.common_retry : null,
      onPrimary: onRetry,
    );
  }
}

/// Full-screen state shown while the backend is waking up from a cold start.
///
/// Announces changes via a [Semantics] live region and renders a static
/// progress indicator when reduce motion is enabled.
class ServerWakingStateView extends StatelessWidget {
  /// Creates a server-waking state view with an optional retry callback.
  const new({this.onRetry, super.key});

  /// Optional callback invoked when the user taps the retry button.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final l10n = context.l10n;
    final reduceMotion = NbMotion.reduceMotion(context);

    return Semantics(
      liveRegion: true,
      child: StateScreen(
        illustration: Container(
          width: NbSizes.stateIconTile,
          height: NbSizes.stateIconTile,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.bgRaised,
            borderRadius: NbRadius.all(NbRadius.xl),
          ),
          child: SizedBox.square(
            dimension: NbSizes.iconMd,
            child: CircularProgressIndicator(
              // A determinate value keeps the indicator static under reduce
              // motion so no animation ticker runs.
              value: reduceMotion ? 0.75 : null,
              strokeWidth: NbSizes.iconStroke,
              color: c.brandBlue,
              backgroundColor: c.borderDefault,
            ),
          ),
        ),
        title: l10n.app_connecting_banner,
        body: l10n.error_server_waking,
        primaryLabel: onRetry != null ? l10n.common_retry : null,
        onPrimary: onRetry,
      ),
    );
  }
}

/// Selects [OfflineStateView], [ServerWakingStateView], or [ErrorStateView]
/// based on the given [AppFailure].
class FailureStateView extends StatelessWidget {
  /// Creates a state view matching [failure].
  const new({
    required this.failure,
    required this.supportEmail,
    this.onRetry,
    super.key,
  });

  /// The failure to render.
  final AppFailure failure;

  /// Support contact email interpolated into suspended-account messages.
  final String supportEmail;

  /// Optional callback invoked when the user taps the retry button.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (failure) {
      NetworkFailure() => OfflineStateView(onRetry: onRetry),
      ServerUnavailableFailure() => ServerWakingStateView(onRetry: onRetry),
      ApiFailure() || AuthFailure() || UnknownFailure() => ErrorStateView(
        message: failureMessage(
          context.l10n,
          failure,
          supportEmail: supportEmail,
        ),
        onRetry: onRetry,
      ),
    };
  }
}
