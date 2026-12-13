import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/location/presentation/cubit/location_cubit.dart';
import 'package:nearbae/features/location/presentation/pages/location_off_view.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Screen for confirming the user's approximate device location and optional
/// nearby landmark. Coordinates are never displayed (ADR 0030).
///
/// Expects a [LocationCubit] to be provided above this widget.
class SetLocationPage extends StatefulWidget {
  /// Creates a [SetLocationPage].
  const new({required this.onSaved, this.onBack, this.onSkip, super.key});

  /// Called once the cubit persists a new location snapshot.
  final VoidCallback onSaved;

  /// Optional back navigation callback.
  final VoidCallback? onBack;

  /// Optional callback to skip location onboarding from the off states.
  final VoidCallback? onSkip;

  @override
  State<SetLocationPage> createState() => _SetLocationPageState();
}

class _SetLocationPageState extends State<SetLocationPage> {
  late final TextEditingController _landmarkController;

  @override
  void initState() {
    super.initState();
    _landmarkController = TextEditingController(
      text: context.read<LocationCubit>().state.landmark,
    );
  }

  @override
  void dispose() {
    _landmarkController.dispose();
    super.dispose();
  }

  void _handleSubmit(LocationCubit cubit) {
    unawaited(cubit.requestFix());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;
    final back = widget.onBack;

    return BlocConsumer<LocationCubit, LocationState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        switch (state.status) {
          case LocationStatusFixed():
            context.read<LocationCubit>().save();
          case LocationStatusSaved():
            widget.onSaved();
          case LocationIdle() ||
              LocationFixing() ||
              LocationStatusServiceOff() ||
              LocationStatusDenied() ||
              LocationStatusDeniedForever() ||
              LocationStatusTimeout():
            break;
        }
      },
      builder: (context, state) {
        final cubit = context.read<LocationCubit>();
        final isLocationOff = switch (state.status) {
          LocationStatusServiceOff() ||
          LocationStatusDenied() ||
          LocationStatusDeniedForever() ||
          LocationStatusTimeout() => true,
          LocationIdle() ||
          LocationFixing() ||
          LocationStatusFixed() ||
          LocationStatusSaved() => false,
        };

        if (isLocationOff) {
          return LocationOffView(
            status: state.status,
            onBack: back,
            onRetry: () => unawaited(cubit.requestFix()),
            onOpenSettings: () => unawaited(cubit.openSettings()),
            onSkip: widget.onSkip,
          );
        }

        final isFixing = state.status is LocationFixing;

        return ScreenScaffold(
          header: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (back != null) ...[
                    NbIconButton(
                      icon: NbIcons.arrowLeft,
                      semanticLabel: l10n.common_back,
                      onPressed: isFixing ? null : back,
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
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.location_set_title,
                  style: t.titleLarge.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: NbSpacing.xs),
              Text(
                l10n.location_set_body,
                style: t.bodyDefault.copyWith(color: c.textMuted),
              ),
              const SizedBox(height: NbSpacing.xl),
              const NbMapCard(icon: NbIcons.pin),
              const SizedBox(height: NbSpacing.xl),
              Text(
                l10n.location_set_landmark_label,
                style: t.labelDefault.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: NbSpacing.sm),
              NbInput(
                hint: l10n.location_set_landmark_hint,
                controller: _landmarkController,
                leadingIcon: NbIcons.pin,
                isEnabled: !isFixing,
                textInputAction: TextInputAction.done,
                onChanged: cubit.landmarkChanged,
                onSubmitted: isFixing ? null : (_) => _handleSubmit(cubit),
              ),
              const SizedBox(height: NbSpacing.md),
              NbPrivacyNote(text: l10n.location_set_privacy_note),
            ],
          ),
          bottomActions: NbButton(
            label: isFixing
                ? l10n.location_set_locating
                : l10n.location_set_submit,
            onPressed: isFixing ? null : () => _handleSubmit(cubit),
          ),
        );
      },
    );
  }
}
