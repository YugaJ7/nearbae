import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/settings/domain/account_settings.dart';
import 'package:nearbae/features/settings/presentation/cubit/notification_settings_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Switches for the push categories of v1 (ADR 0035).
class NotificationSettingsPage extends StatelessWidget {
  /// Creates a [NotificationSettingsPage].
  const new({super.key});

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;

    return BlocConsumer<NotificationSettingsCubit, NotificationSettingsState>(
      listener: (context, state) {
        if (state case NotificationSettingsLoaded(:final saveFailure?)) {
          NbSnackBar.show(
            context,
            failureMessage(
              l10n,
              saveFailure,
              supportEmail: AppContact.supportEmail,
            ),
          );
        }
      },
      builder: (context, state) {
        void retry() =>
            unawaited(context.read<NotificationSettingsCubit>().load());

        return ScreenScaffold(
          isScrollable: false,
          header: Row(
            children: [
              NbIconButton(
                icon: NbIcons.arrowLeft,
                semanticLabel: l10n.common_back,
                onPressed: () => _goBack(context),
              ),
              const SizedBox(width: NbSpacing.sm),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.notification_settings_title,
                    style: t.titleLarge.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
            ],
          ),
          body: switch (state) {
            NotificationSettingsLoading() => const _SettingsSkeleton(),
            NotificationSettingsOffline() => StateScreen(
              icon: NbIcons.wifiOff,
              title: l10n.error_network,
              primaryLabel: l10n.common_retry,
              onPrimary: retry,
            ),
            NotificationSettingsError(:final failure) => StateScreen(
              icon: failure is ServerUnavailableFailure
                  ? NbIcons.clock
                  : NbIcons.triangleAlert,
              title: failure is ServerUnavailableFailure
                  ? l10n.common_server_waking_title
                  : l10n.error_unknown,
              body: failureMessage(
                l10n,
                failure,
                supportEmail: AppContact.supportEmail,
              ),
              primaryLabel: l10n.common_retry,
              onPrimary: retry,
            ),
            NotificationSettingsLoaded(:final settings) => _SettingsBody(
              settings: settings,
            ),
          },
        );
      },
    );
  }
}

class _SettingsBody extends StatelessWidget {
  const new({required this.settings});

  final AccountSettings settings;

  static (NbIcons, String, String) _describe(
    AppLocalizations l10n,
    NotificationPreference preference,
  ) => switch (preference) {
    NotificationPreference.nearbyOrders => (
      NbIcons.mapPin,
      l10n.notif_channel_nearby_orders_name,
      l10n.notif_channel_nearby_orders_description,
    ),
    NotificationPreference.requests => (
      NbIcons.users,
      l10n.notif_channel_requests_name,
      l10n.notif_channel_requests_description,
    ),
    NotificationPreference.orderUpdates => (
      NbIcons.bell,
      l10n.notif_channel_order_updates_name,
      l10n.notif_channel_order_updates_description,
    ),
    NotificationPreference.messages => (
      NbIcons.messageCircle,
      l10n.notif_channel_messages_name,
      l10n.notif_channel_messages_description,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final cubit = context.read<NotificationSettingsCubit>();

    return ListView(
      padding: const EdgeInsets.only(bottom: NbSpacing.xl),
      children: [
        Text(
          l10n.notification_settings_title,
          style: t.displayScreen.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: NbSpacing.xs),
        Text(
          l10n.notification_settings_subtitle,
          style: t.bodyDefault.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: NbSpacing.sm),
        for (final preference in NotificationPreference.values)
          if (_describe(l10n, preference) case (
            final icon,
            final title,
            final subtitle,
          ))
            SettingsRow(
              icon: icon,
              title: title,
              subtitle: subtitle,
              trailing: NbToggle(
                key: ValueKey(preference),
                value: settings.isOn(preference),
                semanticLabel: title,
                onChanged: (isOn) =>
                    unawaited(cubit.setPreference(preference, isOn: isOn)),
              ),
            ),
        const SizedBox(height: NbSpacing.lg),
        Text(
          l10n.notification_settings_note,
          style: t.captionDefault.copyWith(color: c.textMuted),
        ),
      ],
    );
  }
}

class _SettingsSkeleton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NbSkeleton(width: 180, height: 28),
          const SizedBox(height: NbSpacing.sm),
          const NbSkeleton(width: 240),
          for (final _ in NotificationPreference.values)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: NbSpacing.lg),
              child: Row(
                children: [
                  NbSkeleton(width: 24, height: 24),
                  SizedBox(width: NbSpacing.lg),
                  Expanded(child: NbSkeleton()),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
