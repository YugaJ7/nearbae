import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/presentation/cubit/request_circle_cubit.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Screen for creating a new circle with name, type, city, optional landmark,
/// current location fix, and (when eligible) the women-only toggle.
class RequestCirclePage extends StatefulWidget {
  /// Creates a [RequestCirclePage].
  const new({
    required this.canCreateWomenOnly,
    required this.onCreated,
    required this.onBack,
    super.key,
  });

  /// Whether the signed-in user is eligible to create a women-only circle.
  final bool canCreateWomenOnly;

  /// Called once the new circle is created.
  final ValueChanged<MyCircle> onCreated;

  /// Called when the user taps the back button.
  final VoidCallback onBack;

  @override
  State<RequestCirclePage> createState() => _RequestCirclePageState();
}

class _RequestCirclePageState extends State<RequestCirclePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _landmarkController = TextEditingController();
  final FocusNode _cityFocusNode = FocusNode();
  final FocusNode _landmarkFocusNode = FocusNode();

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _landmarkController.dispose();
    _cityFocusNode.dispose();
    _landmarkFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;

    return BlocConsumer<RequestCircleCubit, RequestCircleState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status case RequestCircleCreated(:final circle)) {
          widget.onCreated(circle);
        }
      },
      builder: (context, state) {
        final cubit = context.read<RequestCircleCubit>();
        final isLocating = state.status is RequestCircleFixingLocation;
        final isSubmitting = state.status is RequestCircleSubmitting;
        final isBusy = isLocating || isSubmitting;

        final nameErrorText = state.showErrors && state.nameError != null
            ? l10n.error_validation_failed
            : null;
        final cityErrorText = state.showErrors && state.cityError != null
            ? l10n.error_validation_failed
            : null;
        final landmarkErrorText =
            state.showErrors && state.landmarkError != null
            ? l10n.error_validation_failed
            : null;

        final submitFailure = switch (state.status) {
          RequestCircleThrottled(:final failure) ||
          RequestCircleFailure(:final failure) => failure,
          _ => null,
        };

        final locationErrorText = switch (state.locationIssue) {
          LocationServiceOff() => l10n.location_off_title,
          LocationDenied() || LocationDeniedForever() => l10n.location_off_body,
          LocationTimeout() => l10n.location_off_timeout,
          LocationFixed() || null =>
            state.showErrors && state.locationMissing
                ? l10n.location_off_body
                : null,
        };

        return ScreenScaffold(
          header: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  NbIconButton(
                    icon: NbIcons.arrowLeft,
                    semanticLabel: l10n.common_back,
                    onPressed: isSubmitting ? null : widget.onBack,
                  ),
                  const SizedBox(width: NbSpacing.md),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.circles_request_header,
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
                  l10n.circles_request_title,
                  style: t.titleLarge.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: NbSpacing.sm),
              Text(
                l10n.circles_request_body,
                style: t.bodyDefault.copyWith(color: c.textMuted),
              ),
              const SizedBox(height: NbSpacing.xl),
              const NbMapCard(
                icon: NbIcons.home,
                height: NbSizes.mapCardCompactHeight,
              ),
              const SizedBox(height: NbSpacing.xl),
              Text(
                l10n.circles_request_name_label,
                style: t.labelDefault.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: NbSpacing.sm),
              NbInput(
                hint: l10n.circles_request_name_hint,
                controller: _nameController,
                isEnabled: !isBusy,
                maxLength: 60,
                textInputAction: TextInputAction.next,
                errorText: nameErrorText,
                onChanged: cubit.nameChanged,
                onSubmitted: (_) => _cityFocusNode.requestFocus(),
              ),
              const SizedBox(height: NbSpacing.lg),
              Text(
                l10n.circles_request_type_label,
                style: t.labelDefault.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: NbSpacing.sm),
              NbChoiceChipGroup<CircleType>(
                options: [
                  (CircleType.hostel, l10n.circles_request_type_hostel),
                  (CircleType.pg, l10n.circles_request_type_pg),
                  (CircleType.society, l10n.circles_request_type_society),
                  (CircleType.flat, l10n.circles_request_type_flat),
                  (CircleType.office, l10n.circles_request_type_office),
                ],
                selected: state.type,
                onSelected: isBusy ? null : cubit.typeChanged,
              ),
              const SizedBox(height: NbSpacing.lg),
              Text(
                l10n.circles_request_city_label,
                style: t.labelDefault.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: NbSpacing.sm),
              NbInput(
                hint: l10n.circles_request_city_hint,
                controller: _cityController,
                focusNode: _cityFocusNode,
                isEnabled: !isBusy,
                maxLength: 40,
                textInputAction: TextInputAction.next,
                errorText: cityErrorText,
                onChanged: cubit.cityChanged,
                onSubmitted: (_) => _landmarkFocusNode.requestFocus(),
              ),
              const SizedBox(height: NbSpacing.lg),
              Text(
                l10n.circles_request_landmark_label,
                style: t.labelDefault.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: NbSpacing.sm),
              NbInput(
                hint: l10n.circles_request_landmark_hint,
                controller: _landmarkController,
                focusNode: _landmarkFocusNode,
                isEnabled: !isBusy,
                maxLength: 80,
                textInputAction: TextInputAction.done,
                errorText: landmarkErrorText,
                onChanged: cubit.landmarkChanged,
              ),
              const SizedBox(height: NbSpacing.lg),
              NbButton(
                label: isLocating
                    ? l10n.location_set_locating
                    : l10n.circles_request_use_location,
                variant: NbButtonVariant.secondary,
                leadingIcon: state.point != null
                    ? NbIcons.circleCheck
                    : NbIcons.locateFixed,
                isLoading: isLocating,
                onPressed: isBusy ? null : cubit.useCurrentLocation,
              ),
              if (locationErrorText != null) ...[
                const SizedBox(height: NbSpacing.xs),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    locationErrorText,
                    style: t.captionDefault.copyWith(color: c.textDanger),
                  ),
                ),
              ],
              if (widget.canCreateWomenOnly) ...[
                const SizedBox(height: NbSpacing.lg),
                NbToggleCard(
                  label: l10n.circles_request_women_only_label,
                  value: state.womenOnly,
                  onLabel: l10n.circles_women_toggle_on,
                  offLabel: l10n.circles_women_toggle_off,
                  onChanged: isBusy
                      ? null
                      : (value) => cubit.womenOnlyChanged(value: value),
                ),
              ],
              if (submitFailure != null) ...[
                const SizedBox(height: NbSpacing.md),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    failureMessage(
                      l10n,
                      submitFailure,
                      supportEmail: AppContact.supportEmail,
                    ),
                    style: t.captionDefault.copyWith(color: c.textDanger),
                  ),
                ),
              ],
              const SizedBox(height: NbSpacing.lg),
              NbPrivacyNote(text: l10n.circles_request_privacy_note),
            ],
          ),
          bottomActions: NbButton(
            label: l10n.circles_request_submit,
            isLoading: isSubmitting,
            onPressed: isBusy ? null : cubit.submit,
          ),
        );
      },
    );
  }
}
