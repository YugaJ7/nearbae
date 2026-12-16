import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/circles/presentation/widgets/join_circle_prompt.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Phase 1 placeholder home screen showing brand, copy, and theme switcher.
class HomePlaceholderPage extends StatelessWidget {
  const new({super.key, this.circlesEnabled = false});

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

    final options = <(ThemeMode, String)>[
      (ThemeMode.system, l10n.settings_theme_system),
      (ThemeMode.light, l10n.settings_theme_light),
      (ThemeMode.dark, l10n.settings_theme_dark),
    ];

    return ScreenScaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: NbSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NbLogo(semanticLabel: l10n.app_title),
            const SizedBox(height: NbSpacing.xl),
            Text(
              l10n.home_placeholder_title,
              style: text.titleLarge.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: NbSpacing.sm),
            Text(
              l10n.home_placeholder_body,
              style: text.bodyDefault.copyWith(color: colors.textMuted),
            ),
            if (circlesEnabled && isUnverified) ...[
              const SizedBox(height: NbSpacing.sectionGap),
              JoinCirclePrompt(onJoin: () => context.go(AppRoutes.circles)),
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
      ),
    );
  }
}
