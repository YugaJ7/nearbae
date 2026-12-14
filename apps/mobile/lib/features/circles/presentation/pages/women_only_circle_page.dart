import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/presentation/cubit/join_circle_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/women_only_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Screen for toggling women-only radar search and joining a women-only circle
/// by invite code.
class WomenOnlyCirclePage extends StatefulWidget {
  /// Creates a [WomenOnlyCirclePage].
  const new({required this.onJoined, required this.onBack, super.key});

  /// Called once the user successfully joins a women-only circle.
  final ValueChanged<MyCircle> onJoined;

  /// Called when the user taps the back button.
  final VoidCallback onBack;

  @override
  State<WomenOnlyCirclePage> createState() => _WomenOnlyCirclePageState();
}

class _WomenOnlyCirclePageState extends State<WomenOnlyCirclePage> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _handleSubmit(BuildContext context, WomenOnlyState state) {
    if (!state.canToggleRadar) return;
    final joinState = state.joinState;
    if (joinState is JoinCircleLoading || joinState is JoinCircleLocked) return;

    final cubit = context.read<WomenOnlyCubit>();
    final code = _codeController.text;
    if (joinState is JoinCirclePreviewed &&
        normalizeInviteCode(code) == joinState.code) {
      unawaited(cubit.joinCircle(joinState.circle.id, joinState.code));
      return;
    }

    unawaited(cubit.previewCode(code));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;

    return BlocConsumer<WomenOnlyCubit, WomenOnlyState>(
      listenWhen: (previous, current) =>
          previous.joinState != current.joinState,
      listener: (context, state) {
        if (state.joinState case JoinCircleJoined(:final circle)) {
          widget.onJoined(circle);
        }
      },
      builder: (context, state) {
        final cubit = context.read<WomenOnlyCubit>();
        final joinState = state.joinState;
        final isJoining = joinState is JoinCircleLoading;
        final isLocked = joinState is JoinCircleLocked;
        final canInteract = state.canToggleRadar;

        final previewedCircle = switch (joinState) {
          JoinCirclePreviewed(:final circle) => circle,
          _ => null,
        };
        final codeError = switch (joinState) {
          JoinCircleInvalidCode() => l10n.error_circle_code_invalid,
          JoinCircleLocked(:final failure) ||
          JoinCircleFailure(:final failure) => failureMessage(
            l10n,
            failure,
            supportEmail: AppContact.supportEmail,
          ),
          _ => null,
        };
        final radarFailure = state.radarFailure;

        return ScreenScaffold(
          header: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  NbIconButton(
                    icon: NbIcons.arrowLeft,
                    semanticLabel: l10n.common_back,
                    onPressed: isJoining ? null : widget.onBack,
                  ),
                  const SizedBox(width: NbSpacing.md),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.circles_women_header,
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
              const NbIconBadge(icon: NbIcons.shieldCheck),
              const SizedBox(height: NbSpacing.xl),
              Semantics(
                header: true,
                child: Text(
                  l10n.circles_women_title,
                  style: t.titleLarge.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: NbSpacing.sm),
              Text(
                l10n.circles_women_body,
                style: t.bodyDefault.copyWith(color: c.textMuted),
              ),
              const SizedBox(height: NbSpacing.sectionGap),
              NbToggleCard(
                label: l10n.circles_women_search_label,
                value: state.radarEnabled,
                onLabel: l10n.circles_women_toggle_on,
                offLabel: l10n.circles_women_toggle_off,
                footnote: l10n.circles_women_footnote,
                onChanged: canInteract && !state.isToggling
                    ? (enabled) => cubit.toggleRadar(enabled: enabled)
                    : null,
              ),
              if (!canInteract) ...[
                const SizedBox(height: NbSpacing.sm),
                NbPrivacyNote(
                  icon: NbIcons.info,
                  text: l10n.circles_women_eligibility_note,
                ),
              ],
              if (radarFailure != null) ...[
                const SizedBox(height: NbSpacing.sm),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    failureMessage(
                      l10n,
                      radarFailure,
                      supportEmail: AppContact.supportEmail,
                    ),
                    style: t.captionDefault.copyWith(color: c.textDanger),
                  ),
                ),
              ],
              if (previewedCircle != null) ...[
                const SizedBox(height: NbSpacing.lg),
                NbCircleTile(
                  icon: NbIcons.shieldCheck,
                  title: previewedCircle.name,
                  subtitle: l10n.circles_choose_tile_subtitle(
                    previewedCircle.city,
                    previewedCircle.memberCount,
                  ),
                ),
              ],
              const SizedBox(height: NbSpacing.sectionGap),
              Text(
                l10n.circles_women_code_label,
                style: t.labelDefault.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: NbSpacing.sm),
              NbInput(
                hint: l10n.circles_women_code_hint,
                controller: _codeController,
                leadingIcon: NbIcons.pin,
                isEnabled: canInteract && !isJoining && !isLocked,
                maxLength: 8,
                textInputAction: TextInputAction.done,
                errorText: codeError,
                onChanged: (_) {
                  if (joinState is JoinCircleInvalidCode ||
                      joinState is JoinCircleFailure) {
                    cubit.resetJoin();
                  }
                },
                onSubmitted: (_) => _handleSubmit(context, state),
              ),
            ],
          ),
          bottomActions: NbButton(
            label: l10n.circles_women_submit,
            isLoading: isJoining,
            onPressed: canInteract && !isJoining && !isLocked
                ? () => _handleSubmit(context, state)
                : null,
          ),
        );
      },
    );
  }
}
