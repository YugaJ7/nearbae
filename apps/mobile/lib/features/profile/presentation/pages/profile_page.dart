import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Profile tab: account summary, order history, notification settings, theme
/// appearance switcher, and log out.
class ProfilePage extends StatelessWidget {
  /// Creates a [ProfilePage].
  const new({super.key});

  /// Stable key for the Log out button.
  static const Key logoutKey = Key('profile_logout_button');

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
    final user = context.select<SessionBloc, ({String? name, String? email})>((
      bloc,
    ) {
      final state = bloc.state;
      if (state is! SessionReady) return (name: null, email: null);
      return (name: state.user.displayName, email: state.user.email);
    });

    final options = <(ThemeMode, String)>[
      (ThemeMode.system, l10n.settings_theme_system),
      (ThemeMode.light, l10n.settings_theme_light),
      (ThemeMode.dark, l10n.settings_theme_dark),
    ];

    final displayName = user.name?.trim();
    final email = user.email?.trim();

    return ScreenScaffold(
      header: Semantics(
        header: true,
        child: Text(
          l10n.profile_title,
          style: text.displayScreen.copyWith(color: colors.textPrimary),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.profile_account_label,
            style: text.labelDefault.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: NbSpacing.sm),
          Container(
            padding: const EdgeInsets.all(NbSpacing.lg),
            decoration: BoxDecoration(
              color: colors.bgSurface,
              borderRadius: NbRadius.all(NbRadius.md),
              border: Border.all(color: colors.borderDefault),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (displayName != null && displayName.isNotEmpty) ...[
                  Text(
                    displayName,
                    style: text.bodyStrong.copyWith(color: colors.textPrimary),
                  ),
                  if (email != null && email.isNotEmpty)
                    const SizedBox(height: NbSpacing.xs),
                ],
                if (email != null && email.isNotEmpty)
                  Text(
                    email,
                    style: text.bodyDefault.copyWith(color: colors.textMuted),
                  ),
              ],
            ),
          ),
          const SizedBox(height: NbSpacing.sm),
          SettingsRow(
            icon: NbIcons.history,
            title: l10n.orders_title,
            onTap: () => context.push(AppRoutes.orders),
          ),
          SettingsRow(
            icon: NbIcons.bell,
            title: l10n.profile_notifications_row,
            showDivider: false,
            onTap: () => context.push(AppRoutes.notificationSettings),
          ),
          const SizedBox(height: NbSpacing.sectionGap),
          Text(
            l10n.profile_appearance_label,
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
            key: logoutKey,
            label: l10n.profile_logout,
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
