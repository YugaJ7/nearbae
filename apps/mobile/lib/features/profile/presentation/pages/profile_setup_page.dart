import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/widgets/sub_page_header.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/profile/domain/profile_validation.dart';
import 'package:nearbae/features/profile/presentation/avatar_colors.dart';
import 'package:nearbae/features/profile/presentation/cubit/profile_setup_cubit.dart';
import 'package:nearbae/features/profile/presentation/cubit/profile_setup_state.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Profile setup screen collecting avatar colour, display name, gender, and
/// optional UPI ID.
class ProfileSetupPage extends StatelessWidget {
  /// Creates a [ProfileSetupPage] that calls [onSubmit] with a validated
  /// [ProfileDraft] when Continue is tapped.
  const new({
    required this.onSubmit,
    this.initial,
    this.isSubmitting = false,
    this.isEditing = false,
    super.key,
  });

  /// Called with a trimmed, validated [ProfileDraft] on submit.
  final ValueChanged<ProfileDraft> onSubmit;

  /// Optional initial values used to prefill the form when editing.
  final ProfileDraft? initial;

  /// Disables inputs and shows a loading indicator on Continue while true.
  final bool isSubmitting;

  /// Shows the "Edit profile" texts instead of the onboarding ones.
  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileSetupCubit>(
      create: (_) => ProfileSetupCubit(initial: initial),
      child: _ProfileSetupView(
        onSubmit: onSubmit,
        initial: initial,
        isSubmitting: isSubmitting,
        isEditing: isEditing,
      ),
    );
  }
}

class _ProfileSetupView extends StatefulWidget {
  const new({
    required this.onSubmit,
    required this.initial,
    required this.isSubmitting,
    required this.isEditing,
  });

  final ValueChanged<ProfileDraft> onSubmit;
  final ProfileDraft? initial;
  final bool isSubmitting;
  final bool isEditing;

  @override
  State<_ProfileSetupView> createState() => _ProfileSetupViewState();
}

class _ProfileSetupViewState extends State<_ProfileSetupView> {
  late final TextEditingController _nameController;
  late final TextEditingController _upiController;
  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _upiFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial?.name ?? '');
    _upiController = TextEditingController(text: widget.initial?.upiId ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _upiController.dispose();
    _nameFocusNode.dispose();
    _upiFocusNode.dispose();
    super.dispose();
  }

  void _handleSubmit(BuildContext context) {
    if (widget.isSubmitting) return;
    final draft = context.read<ProfileSetupCubit>().submit();
    if (draft != null) {
      widget.onSubmit(draft);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;

    return BlocBuilder<ProfileSetupCubit, ProfileSetupState>(
      builder: (context, state) {
        final cubit = context.read<ProfileSetupCubit>();
        final nameErrorText = switch ((state.showErrors, state.nameError)) {
          (true, NameError.required) => l10n.profile_setup_name_required,
          (true, NameError.tooLong) => l10n.profile_setup_name_too_long,
          _ => null,
        };
        final upiErrorText = switch ((state.showErrors, state.upiError)) {
          (true, UpiError.invalid) => l10n.profile_setup_upi_invalid,
          _ => null,
        };
        final showGenderError = state.showErrors && state.genderMissing;
        final selectedNbColor = state.avatarColor.toNbColor();
        final canPop = Navigator.of(context).canPop();

        return ScreenScaffold(
          header: widget.isEditing
              ? SubPageHeader(
                  title: l10n.nav_profile,
                  fallbackRoute: AppRoutes.profile,
                  isEnabled: !widget.isSubmitting,
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        if (canPop) ...[
                          NbIconButton(
                            icon: NbIcons.arrowLeft,
                            semanticLabel: l10n.common_back,
                            onPressed: widget.isSubmitting
                                ? null
                                : () => Navigator.of(context).maybePop(),
                          ),
                          const SizedBox(width: NbSpacing.md),
                        ],
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              l10n.profile_setup_header_title,
                              style: t.titleLarge.copyWith(
                                color: c.textPrimary,
                              ),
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
              if (widget.isEditing) ...[
                SubPageIntro(
                  title: l10n.profile_edit_title,
                  body: l10n.profile_edit_subtitle,
                ),
                const SizedBox(height: NbSpacing.sectionGap),
              ],
              Text(
                l10n.profile_setup_avatar_title,
                style: t.headingSection.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: NbSpacing.xs),
              Text(
                l10n.profile_setup_avatar_subtitle,
                style: t.bodyDefault.copyWith(color: c.textMuted),
              ),
              const SizedBox(height: NbSpacing.md),
              NbAvatarColorPicker(
                initial: _avatarInitial(state.name),
                selected: selectedNbColor,
                onSelected: widget.isSubmitting
                    ? null
                    : (color) => cubit.avatarSelected(color.toColorId()),
                semanticLabelFor: (color) {
                  final label = _avatarColorLabel(l10n, color);
                  return color == selectedNbColor
                      ? l10n.profile_avatar_colour_selected(label)
                      : label;
                },
              ),
              const SizedBox(height: NbSpacing.sectionGap),
              Text(
                l10n.profile_setup_name_label,
                style: t.labelDefault.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: NbSpacing.sm),
              NbInput(
                hint: l10n.profile_setup_name_hint,
                controller: _nameController,
                focusNode: _nameFocusNode,
                leadingIcon: NbIcons.user,
                isEnabled: !widget.isSubmitting,
                maxLength: nameMaxLength,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                errorText: nameErrorText,
                onChanged: cubit.nameChanged,
                onSubmitted: (_) => _upiFocusNode.requestFocus(),
              ),
              const SizedBox(height: NbSpacing.sectionGap),
              Text(
                l10n.profile_setup_gender_label,
                style: t.labelDefault.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: NbSpacing.sm),
              NbChoiceChipGroup<ProfileGender>(
                options: [
                  (ProfileGender.female, l10n.profile_setup_gender_woman),
                  (ProfileGender.male, l10n.profile_setup_gender_man),
                  (ProfileGender.other, l10n.profile_setup_gender_other),
                  (
                    ProfileGender.preferNot,
                    l10n.profile_setup_gender_prefer_not,
                  ),
                ],
                selected: state.gender,
                onSelected: widget.isSubmitting ? null : cubit.genderSelected,
              ),
              if (showGenderError) ...[
                const SizedBox(height: NbSpacing.xs),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.profile_setup_gender_required,
                    style: t.captionDefault.copyWith(color: c.textDanger),
                  ),
                ),
              ],
              const SizedBox(height: NbSpacing.xs),
              Text(
                l10n.profile_setup_gender_help,
                style: t.captionDefault.copyWith(color: c.textMuted),
              ),
              const SizedBox(height: NbSpacing.sectionGap),
              Text(
                l10n.profile_setup_upi_label,
                style: t.labelDefault.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: NbSpacing.sm),
              NbInput(
                hint: l10n.profile_setup_upi_hint,
                controller: _upiController,
                focusNode: _upiFocusNode,
                leadingIcon: NbIcons.pin,
                isEnabled: !widget.isSubmitting,
                maxLength: upiIdMaxLength,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                errorText: upiErrorText,
                onChanged: cubit.upiChanged,
                onSubmitted: (_) => _handleSubmit(context),
              ),
              const SizedBox(height: NbSpacing.xs),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: NbSpacing.xxs),
                    child: NbIcon(
                      NbIcons.lock,
                      size: NbSizes.iconSm,
                      color: c.iconMuted,
                    ),
                  ),
                  const SizedBox(width: NbSpacing.sm),
                  Expanded(
                    child: Text(
                      widget.isEditing
                          ? l10n.profile_edit_upi_note
                          : l10n.profile_setup_upi_help,
                      style: t.captionDefault.copyWith(color: c.textMuted),
                    ),
                  ),
                ],
              ),
            ],
          ),
          bottomActions: NbButton(
            label: widget.isEditing
                ? l10n.profile_edit_save
                : l10n.profile_setup_continue,
            isLoading: widget.isSubmitting,
            onPressed: widget.isSubmitting
                ? null
                : () => _handleSubmit(context),
          ),
        );
      },
    );
  }

  static String _avatarInitial(String rawName) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) return '?';
    return String.fromCharCode(trimmed.runes.first).toUpperCase();
  }

  static String _avatarColorLabel(AppLocalizations l10n, NbAvatarColor color) =>
      switch (color) {
        NbAvatarColor.blue => l10n.profile_avatar_colour_blue,
        NbAvatarColor.amber => l10n.profile_avatar_colour_amber,
        NbAvatarColor.teal => l10n.profile_avatar_colour_teal,
        NbAvatarColor.coral => l10n.profile_avatar_colour_coral,
        NbAvatarColor.neutral => l10n.profile_avatar_colour_neutral,
      };
}
