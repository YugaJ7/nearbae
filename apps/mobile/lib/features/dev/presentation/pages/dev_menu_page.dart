import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';
import 'package:nearbae/features/dev/presentation/cubit/dev_menu_cubit.dart';
import 'package:nearbae/features/dev/presentation/pages/dev_state_gallery_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Debug/profile-only developer menu for inspecting environment/socket status,
/// opening the state gallery, overriding GPS location, and seeding local data.
///
/// Expects a [DevMenuCubit] to be provided via [BlocProvider].
class DevMenuPage extends StatefulWidget {
  /// Creates a [DevMenuPage].
  const new({this.onBack, super.key});

  /// Called when the user taps the back button.
  final VoidCallback? onBack;

  @override
  State<DevMenuPage> createState() => _DevMenuPageState();
}

class _DevMenuPageState extends State<DevMenuPage> {
  late final TextEditingController _latController = TextEditingController();
  late final TextEditingController _lngController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final overridePoint = context.read<DevMenuCubit>().state.overridePoint;
    if (overridePoint != null) {
      _latController.text = overridePoint.lat.toString();
      _lngController.text = overridePoint.lng.toString();
    }
  }

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  void _openGallery(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const DevStateGalleryPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;

    return BlocConsumer<DevMenuCubit, DevMenuState>(
      listenWhen: (previous, current) =>
          current.feedback != null && previous.feedback != current.feedback,
      listener: (context, state) {
        final feedback = state.feedback;
        if (feedback == null) return;
        final message = switch (feedback) {
          DevMenuSeeded(:final count) => l10n.dev_menu_seed_success(count),
          DevMenuCleared() => l10n.dev_menu_clear_seed_success,
          DevMenuOverrideSaved() => l10n.dev_menu_override_saved,
          DevMenuOverrideCleared() => l10n.dev_menu_override_cleared,
          DevMenuInvalidCoordinates() => l10n.dev_menu_override_invalid,
          DevMenuLocationUnavailable() => l10n.dev_menu_seed_no_location,
          DevMenuForbidden403() => l10n.dev_menu_seed_forbidden,
          DevMenuFailure(:final failure) => failureMessage(
            l10n,
            failure,
            supportEmail: AppContact.supportEmail,
          ),
        };
        NbSnackBar.show(context, message);
      },
      builder: (context, state) {
        final cubit = context.read<DevMenuCubit>();
        final socketLabel = switch (state.socketState) {
          RealtimeConnectionState.connected => l10n.dev_menu_socket_connected,
          RealtimeConnectionState.connecting => l10n.dev_menu_socket_connecting,
          RealtimeConnectionState.disconnected =>
            l10n.dev_menu_socket_disconnected,
        };

        return ScreenScaffold(
          header: Row(
            children: [
              if (widget.onBack case final onBack?) ...[
                NbIconButton(
                  icon: NbIcons.arrowLeft,
                  semanticLabel: l10n.common_back,
                  onPressed: onBack,
                ),
                const SizedBox(width: NbSpacing.sm),
              ],
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.dev_menu_title,
                    style: t.displayScreen.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NbButton(
                label: l10n.dev_menu_gallery_button,
                onPressed: () => _openGallery(context),
              ),
              const SizedBox(height: NbSpacing.sectionGap),
              Text(
                l10n.dev_menu_env_section,
                style: t.headingSection.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: NbSpacing.sm),
              DetailRow(
                label: l10n.dev_menu_api_url_label,
                value: state.apiBaseUrl,
              ),
              const SizedBox(height: NbSpacing.xs),
              DetailRow(
                label: l10n.dev_menu_socket_status_label,
                value: socketLabel,
              ),
              const SizedBox(height: NbSpacing.sectionGap),
              const NbDivider(),
              const SizedBox(height: NbSpacing.sectionGap),
              Text(
                l10n.dev_menu_override_section,
                style: t.headingSection.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: NbSpacing.xs),
              Text(
                state.hasOverride
                    ? l10n.dev_menu_override_active
                    : l10n.dev_menu_override_inactive,
                style: t.bodyDefault.copyWith(
                  color: state.hasOverride ? c.textAccent : c.textMuted,
                ),
              ),
              const SizedBox(height: NbSpacing.sm),
              NbInput(
                controller: _latController,
                hint: l10n.dev_menu_override_lat_hint,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
              ),
              const SizedBox(height: NbSpacing.sm),
              NbInput(
                controller: _lngController,
                hint: l10n.dev_menu_override_lng_hint,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
              ),
              const SizedBox(height: NbSpacing.sm),
              NbButton(
                label: l10n.dev_menu_override_set_button,
                variant: NbButtonVariant.secondary,
                onPressed: () => cubit.setLocationOverride(
                  latText: _latController.text,
                  lngText: _lngController.text,
                ),
              ),
              if (state.hasOverride) ...[
                const SizedBox(height: NbSpacing.sm),
                NbButton(
                  label: l10n.dev_menu_override_clear_button,
                  variant: NbButtonVariant.secondary,
                  onPressed: () {
                    _latController.clear();
                    _lngController.clear();
                    cubit.clearLocationOverride();
                  },
                ),
              ],
              const SizedBox(height: NbSpacing.sectionGap),
              const NbDivider(),
              const SizedBox(height: NbSpacing.sectionGap),
              Text(
                l10n.dev_menu_seed_section,
                style: t.headingSection.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: NbSpacing.sm),
              NbButton(
                label: l10n.dev_menu_seed_button,
                isLoading: state.isBusy,
                onPressed: state.isBusy ? null : cubit.seedFivePeople,
              ),
              const SizedBox(height: NbSpacing.sm),
              NbButton(
                label: l10n.dev_menu_clear_seed_button,
                variant: NbButtonVariant.secondary,
                isDestructive: true,
                onPressed: state.isBusy ? null : cubit.clearSeed,
              ),
            ],
          ),
        );
      },
    );
  }
}
