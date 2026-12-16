import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/circles/presentation/widgets/join_circle_prompt.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/intent/presentation/widgets/live_intent_strip_view.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Main Home screen: "Start searching" CTA, live-intent strip, optional circle
/// prompt, theme switcher, and sign-out.
class HomePage extends StatelessWidget {
  /// Creates a [HomePage].
  const new({
    required this.onStartSearching,
    required this.onOpenNearby,
    required this.onEditIntent,
    this.onOpenDevMenu,
    this.onJoinCircle,
    this.circlesEnabled = false,
    super.key,
  });

  /// Stable key for the primary "Start searching" CTA button.
  static const Key startSearchingKey = Key('home_start_searching_cta');

  /// Stable key for the Home title (long-press entry to dev menu).
  static const Key titleKey = Key('home_title');

  /// Called when the user taps "Start searching" with no active intent.
  final VoidCallback onStartSearching;

  /// Called when the user taps the live-intent strip or "Start searching"
  /// while an intent is active.
  final VoidCallback onOpenNearby;

  /// Called when the user taps Edit on the live-intent strip.
  final ValueChanged<LiveIntent> onEditIntent;

  /// Called when the user long-presses the Home title in debug/profile builds.
  final VoidCallback? onOpenDevMenu;

  /// Optional override for tapping "Join a circle" when [circlesEnabled] is
  /// true. Defaults to navigating to [AppRoutes.circles].
  final VoidCallback? onJoinCircle;

  /// Whether circle onboarding and prompts are enabled.
  final bool circlesEnabled;

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = context.l10n;

    final confirmed = await NbConfirmDialog.show(
      context,
      title: l10n.home_logout_confirm_title,
      message: l10n.home_logout_confirm_body,
      cancelLabel: l10n.common_cancel,
      confirmLabel: l10n.home_logout_confirm_action,
      destructive: true,
    );

    if ((confirmed ?? false) && context.mounted) {
      context.read<SessionBloc>().add(const SessionSignOutRequested());
    }
  }

  LiveIntentState? _watchLiveIntentState(BuildContext context) {
    try {
      return context.watch<LiveIntentCubit>().state;
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.nbColors;
    final text = context.nbText;
    final currentMode = context.select<ThemeCubit, ThemeMode>(
      (cubit) => cubit.state,
    );
    final isUnverified = context.select<SessionBloc, bool>(
      (bloc) =>
          bloc.state is SessionReady &&
          !(bloc.state as SessionReady).user.verified,
    );
    final liveState = _watchLiveIntentState(context);
    final hasLiveIntent = liveState is LiveIntentActive;

    final options = <(ThemeMode, String)>[
      (ThemeMode.system, l10n.settings_theme_system),
      (ThemeMode.light, l10n.settings_theme_light),
      (ThemeMode.dark, l10n.settings_theme_dark),
    ];

    return ScreenScaffold(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          NbLogo(semanticLabel: l10n.app_title),
          const SizedBox(height: NbSpacing.md),
          Semantics(
            header: true,
            child: GestureDetector(
              key: titleKey,
              onLongPress: onOpenDevMenu,
              child: Text(
                l10n.home_title,
                style: text.displayScreen.copyWith(color: colors.textPrimary),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasLiveIntent) ...[
            Semantics(
              button: true,
              label: l10n.home_live_strip_open_nearby,
              child: NbPressable(
                onTap: onOpenNearby,
                child: LiveIntentStripView(onEdit: onEditIntent),
              ),
            ),
            const SizedBox(height: NbSpacing.sectionGap),
          ],
          Text(
            l10n.home_subtitle,
            style: text.bodyDefault.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: NbSpacing.lg),
          NbButton(
            key: startSearchingKey,
            label: l10n.home_start_searching_cta,
            leadingIcon: NbIcons.search,
            onPressed: hasLiveIntent ? onOpenNearby : onStartSearching,
          ),
          if (circlesEnabled && isUnverified) ...[
            const SizedBox(height: NbSpacing.sectionGap),
            JoinCirclePrompt(
              onJoin: onJoinCircle ?? () => context.go(AppRoutes.circles),
            ),
          ],
          const SizedBox(height: NbSpacing.sectionGap),
          Text(
            l10n.home_placeholder_theme_label,
            style: text.labelDefault.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: NbSpacing.sm),
          Wrap(
            spacing: NbSpacing.sm,
            runSpacing: NbSpacing.sm,
            children: [
              for (final (mode, label) in options)
                NbChip(
                  label: label,
                  isSelected: currentMode == mode,
                  onSelected: () => context.read<ThemeCubit>().setMode(mode),
                ),
            ],
          ),
          const SizedBox(height: NbSpacing.sectionGap),
          NbButton(
            label: l10n.home_placeholder_logout,
            variant: NbButtonVariant.secondary,
            leadingIcon: NbIcons.logOut,
            isDestructive: true,
            onPressed: () => _confirmSignOut(context),
          ),
        ],
      ),
    );
  }
}
