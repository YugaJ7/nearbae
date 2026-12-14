import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/location/presentation/cubit/location_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Full-screen view shown when device location services are off, permission is
/// denied, permanently denied, or a fix request times out.
class LocationOffView extends StatelessWidget {
  /// Creates a [LocationOffView] for the given non-happy [status].
  const new({
    required this.status,
    required this.onRetry,
    required this.onOpenSettings,
    this.onBack,
    this.onSkip,
    super.key,
  });

  /// The location error status determining the copy and primary action.
  final LocationStatus status;

  /// Called when the user taps "Try again" for `denied` or `timeout`.
  final VoidCallback onRetry;

  /// Called when the user taps "Turn on location" (`serviceOff`) or
  /// "Open settings" (`deniedForever`).
  final VoidCallback onOpenSettings;

  /// Optional back navigation callback.
  final VoidCallback? onBack;

  /// Optional callback to skip location onboarding and continue to Home.
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;
    final back = onBack;

    final (title, body, primaryLabel, onPrimary, icon) = switch (status) {
      LocationStatusServiceOff() => (
        l10n.location_off_title,
        l10n.location_off_body,
        l10n.location_off_enable,
        onOpenSettings,
        NbIcons.pin,
      ),
      LocationStatusDeniedForever() => (
        l10n.location_off_title,
        l10n.location_off_body,
        l10n.location_off_open_settings,
        onOpenSettings,
        NbIcons.settings,
      ),
      LocationStatusDenied() => (
        l10n.location_off_title,
        l10n.location_set_permission_rationale,
        l10n.common_retry,
        onRetry,
        NbIcons.pin,
      ),
      LocationStatusTimeout() => (
        l10n.location_off_title,
        l10n.location_off_timeout,
        l10n.common_retry,
        onRetry,
        NbIcons.clock,
      ),
      LocationIdle() ||
      LocationFixing() ||
      LocationStatusFixed() ||
      LocationStatusSaved() => (
        l10n.location_off_title,
        l10n.location_off_body,
        l10n.common_retry,
        onRetry,
        NbIcons.pin,
      ),
    };

    return ScreenScaffold(
      isScrollable: false,
      header: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (back != null) ...[
                NbIconButton(
                  icon: NbIcons.arrowLeft,
                  semanticLabel: l10n.common_back,
                  onPressed: back,
                ),
                const SizedBox(width: NbSpacing.md),
              ],
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.location_set_header,
                    style: t.headingList.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: NbSpacing.md),
          const NbDivider(),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.only(bottom: NbSpacing.lg),
        child: StateScreen(
          illustration: NbIconBadge(icon: icon),
          title: title,
          body: body,
          primaryLabel: primaryLabel,
          onPrimary: onPrimary,
          secondaryLabel: onSkip == null ? null : l10n.location_off_skip,
          onSecondary: onSkip,
        ),
      ),
    );
  }
}
