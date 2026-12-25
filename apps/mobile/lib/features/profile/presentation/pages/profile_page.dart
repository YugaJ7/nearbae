import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae/features/profile/presentation/avatar_colors.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Profile tab: who the user is, their savings, and every settings screen.
class ProfilePage extends StatelessWidget {
  /// Creates a [ProfilePage].
  const new({super.key});

  /// Stable key for the Log out row.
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
    final user = context.select<SessionBloc, SessionUser?>(
      (bloc) => switch (bloc.state) {
        SessionReady(:final user) => user,
        _ => null,
      },
    );
    void open(String route) => unawaited(context.push(route));

    return ScreenScaffold(
      header: Semantics(
        header: true,
        child: Text(
          l10n.profile_title,
          style: context.nbText.displayScreen.copyWith(
            color: context.nbColors.textPrimary,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (user != null) ...[
            _Identity(user: user),
            const SizedBox(height: NbSpacing.lg),
            const NbDivider(),
            const SizedBox(height: NbSpacing.lg),
            _Stats(user: user),
            const SizedBox(height: NbSpacing.lg),
            const NbDivider(),
            const SizedBox(height: NbSpacing.lg),
          ],
          _SectionLabel(l10n.profile_section_preferences),
          SettingsRow(
            icon: NbIcons.bell,
            title: l10n.profile_notifications_row,
            subtitle: l10n.profile_notifications_row_subtitle,
            onTap: () => open(AppRoutes.notificationSettings),
          ),
          SettingsRow(
            icon: NbIcons.shieldCheck,
            title: l10n.blocked_title,
            subtitle: l10n.profile_blocked_row_subtitle,
            onTap: () => open(AppRoutes.blockedUsers),
          ),
          const SizedBox(height: NbSpacing.lg),
          _SectionLabel(l10n.profile_appearance_label),
          const SizedBox(height: NbSpacing.sm),
          const _ThemeChips(),
          const SizedBox(height: NbSpacing.sectionGap),
          _SectionLabel(l10n.profile_section_about),
          SettingsRow(
            icon: NbIcons.circleQuestionMark,
            title: l10n.help_title,
            subtitle: l10n.profile_help_row_subtitle,
            onTap: () => open(AppRoutes.help),
          ),
          SettingsRow(
            icon: NbIcons.fileText,
            title: l10n.legal_terms_title,
            onTap: () => open(AppRoutes.legalTerms),
          ),
          SettingsRow(
            icon: NbIcons.lock,
            title: l10n.legal_privacy_title,
            onTap: () => open(AppRoutes.legalPrivacy),
          ),
          SettingsRow(
            icon: NbIcons.code,
            title: l10n.open_source_title,
            subtitle: l10n.profile_open_source_row_subtitle,
            onTap: () => open(AppRoutes.openSource),
          ),
          const SizedBox(height: NbSpacing.sectionGap),
          _SectionLabel(l10n.profile_account_label),
          SettingsRow(
            icon: NbIcons.squarePen,
            title: l10n.profile_edit_title,
            subtitle: l10n.profile_edit_row_subtitle,
            onTap: () => open(AppRoutes.profileEdit),
          ),
          SettingsRow(
            icon: NbIcons.history,
            title: l10n.orders_title,
            subtitle: l10n.profile_orders_row_subtitle,
            onTap: () => open(AppRoutes.orders),
          ),
          SettingsRow(
            key: logoutKey,
            icon: NbIcons.logOut,
            title: l10n.profile_logout,
            subtitle: l10n.profile_logout_row_subtitle,
            onTap: () => unawaited(_confirmSignOut(context)),
          ),
          SettingsRow(
            icon: NbIcons.trash2,
            title: l10n.profile_delete_row,
            subtitle: l10n.profile_delete_row_subtitle,
            isDestructive: true,
            showDivider: false,
            onTap: () => open(AppRoutes.deleteAccount),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text.toUpperCase(),
      style: context.nbText.monoOverline.copyWith(
        color: context.nbColors.textSecondary,
      ),
    ),
  );
}

class _Identity extends StatelessWidget {
  const new({required this.user});

  final SessionUser user;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final name = user.displayName?.trim() ?? '';
    final colors = user.avatarColor?.toNbColor().resolve(context);
    return Row(
      children: [
        ExcludeSemantics(
          child: NbAvatar(
            name: name.isEmpty ? user.email : name,
            shape: NbAvatarShape.rounded,
            fillColor: colors?.fill,
            foregroundColor: colors?.foreground,
          ),
        ),
        const SizedBox(width: NbSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (name.isNotEmpty)
                Text(name, style: t.headingList.copyWith(color: c.textPrimary)),
              Text(
                user.email,
                style: t.captionDefault.copyWith(color: c.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const new({required this.user});

  final SessionUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final positive = user.positivePercent;
    return NbStatRow(
      stats: [
        NbStat(
          value: formatAmountInr(l10n, user.feesSavedInr),
          label: l10n.profile_stat_saved,
          tone: NbStatTone.savings,
          countUp: (
            amount: user.feesSavedInr,
            format: (amount) => formatAmountInr(l10n, amount),
          ),
        ),
        NbStat(value: '${user.ordersPooled}', label: l10n.profile_stat_orders),
        if (positive == null)
          NbStat(
            value: l10n.profile_stat_no_ratings_value,
            label: l10n.profile_stat_positive,
            semanticLabel: l10n.profile_stat_no_ratings_semantic,
          )
        else
          NbStat(
            value: l10n.profile_stat_positive_value(positive),
            label: l10n.profile_stat_positive,
            tone: NbStatTone.positive,
          ),
      ],
    );
  }
}

class _ThemeChips extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentMode = context.watch<ThemeCubit>().state;
    return Wrap(
      spacing: NbSpacing.sm,
      runSpacing: NbSpacing.sm,
      children: [
        for (final (mode, label) in [
          (ThemeMode.system, l10n.settings_theme_system),
          (ThemeMode.light, l10n.settings_theme_light),
          (ThemeMode.dark, l10n.settings_theme_dark),
        ])
          NbChip(
            label: label,
            isSelected: currentMode == mode,
            onSelected: () => context.read<ThemeCubit>().setMode(mode),
          ),
      ],
    );
  }
}
