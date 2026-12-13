import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Phase 1 placeholder home screen showing brand, copy, and theme switcher.
class HomePlaceholderPage extends StatelessWidget {
  const new({super.key});

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = context.l10n;
    final colors = context.nbColors;
    final text = context.nbText;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.bgSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: NbRadius.all(NbRadius.lg),
          side: BorderSide(color: colors.borderDefault),
        ),
        titlePadding: const EdgeInsets.fromLTRB(
          NbSpacing.xl,
          NbSpacing.xl,
          NbSpacing.xl,
          0,
        ),
        contentPadding: const EdgeInsets.fromLTRB(
          NbSpacing.xl,
          NbSpacing.md,
          NbSpacing.xl,
          NbSpacing.lg,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(
          NbSpacing.lg,
          0,
          NbSpacing.lg,
          NbSpacing.md,
        ),
        title: Text(
          l10n.home_logout_confirm_title,
          style: text.titleLarge.copyWith(color: colors.textPrimary),
        ),
        content: Text(
          l10n.home_logout_confirm_body,
          style: text.bodyDefault.copyWith(color: colors.textMuted),
        ),
        actions: [
          NbButton(
            label: l10n.common_cancel,
            variant: NbButtonVariant.text,
            isExpanded: false,
            compact: true,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          NbButton(
            label: l10n.home_logout_confirm_action,
            variant: NbButtonVariant.text,
            isExpanded: false,
            isDestructive: true,
            compact: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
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
