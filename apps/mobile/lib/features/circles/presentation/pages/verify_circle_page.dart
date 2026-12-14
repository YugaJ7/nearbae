import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/presentation/cubit/join_circle_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Screen for verifying and joining a circle using an 8-character invite code.
///
/// When [circleId] is `null` (for example from a deep link), [initialCode] is
/// previewed first so the user can confirm the circle before joining.
class VerifyCirclePage extends StatefulWidget {
  /// Creates a [VerifyCirclePage].
  const new({
    required this.onJoined,
    required this.onBack,
    this.circleId,
    this.circleName,
    this.initialCode,
    super.key,
  });

  /// ID of the circle to join, or `null` when arriving from an invite link.
  final String? circleId;

  /// Display name of the circle when already known.
  final String? circleName;

  /// Optional invite code to prefill (and preview automatically when
  /// [circleId] is `null`).
  final String? initialCode;

  /// Called once the user successfully joins the circle.
  final ValueChanged<MyCircle> onJoined;

  /// Called when the user taps the back button.
  final VoidCallback onBack;

  @override
  State<VerifyCirclePage> createState() => _VerifyCirclePageState();
}

class _VerifyCirclePageState extends State<VerifyCirclePage> {
  late final TextEditingController _codeController;
  bool _hasTriggeredInitialPreview = false;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.initialCode ?? '');
    if (widget.circleId == null && (widget.initialCode ?? '').isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _hasTriggeredInitialPreview) return;
        _hasTriggeredInitialPreview = true;
        unawaited(context.read<JoinCircleCubit>().preview(widget.initialCode!));
      });
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _handleSubmit(BuildContext context, JoinCircleState state) {
    final cubit = context.read<JoinCircleCubit>();
    if (state is JoinCircleLoading || state is JoinCircleLocked) return;

    final code = _codeController.text;
    final knownCircleId = widget.circleId;
    if (knownCircleId != null) {
      unawaited(cubit.join(knownCircleId, code));
      return;
    }

    if (state is JoinCirclePreviewed) {
      final normalizedInput = normalizeInviteCode(code);
      if (normalizedInput == state.code) {
        unawaited(cubit.join(state.circle.id, state.code));
        return;
      }
    }

    unawaited(cubit.preview(code));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;

    return BlocConsumer<JoinCircleCubit, JoinCircleState>(
      listener: (context, state) {
        if (state case JoinCircleJoined(:final circle)) {
          widget.onJoined(circle);
        }
      },
      builder: (context, state) {
        final isLoading = state is JoinCircleLoading;
        final isLocked = state is JoinCircleLocked;
        final previewedCircle = switch (state) {
          JoinCirclePreviewed(:final circle) => circle,
          _ => null,
        };
        final displayName = previewedCircle?.name ?? widget.circleName;
        final title = displayName != null
            ? l10n.circles_verify_title(displayName)
            : l10n.circles_verify_header;

        final errorText = switch (state) {
          JoinCircleInvalidCode() => l10n.error_circle_code_invalid,
          JoinCircleLocked(:final failure) ||
          JoinCircleFailure(:final failure) => failureMessage(
            l10n,
            failure,
            supportEmail: AppContact.supportEmail,
          ),
          _ => null,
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
                    onPressed: isLoading ? null : widget.onBack,
                  ),
                  const SizedBox(width: NbSpacing.md),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.circles_verify_header,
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
                  title,
                  style: t.titleLarge.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: NbSpacing.sm),
              Text(
                l10n.circles_verify_body,
                style: t.bodyDefault.copyWith(color: c.textMuted),
              ),
              if (previewedCircle != null) ...[
                const SizedBox(height: NbSpacing.lg),
                NbCircleTile(
                  icon: previewedCircle.womenOnly
                      ? NbIcons.shieldCheck
                      : NbIcons.users,
                  title: previewedCircle.name,
                  subtitle: l10n.circles_choose_tile_subtitle(
                    previewedCircle.city,
                    previewedCircle.memberCount,
                  ),
                ),
              ],
              const SizedBox(height: NbSpacing.sectionGap),
              Text(
                l10n.circles_verify_code_label,
                style: t.labelDefault.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: NbSpacing.sm),
              NbInput(
                hint: l10n.circles_verify_code_hint,
                controller: _codeController,
                leadingIcon: NbIcons.pin,
                isEnabled: !isLoading && !isLocked,
                maxLength: 8,
                textInputAction: TextInputAction.done,
                errorText: errorText,
                onChanged: (_) {
                  if (state is JoinCircleInvalidCode ||
                      state is JoinCircleFailure) {
                    context.read<JoinCircleCubit>().reset();
                  }
                },
                onSubmitted: (_) => _handleSubmit(context, state),
              ),
              const SizedBox(height: NbSpacing.lg),
              NbPrivacyNote(
                icon: NbIcons.shieldCheck,
                text: l10n.circles_verify_badge_info,
              ),
              const SizedBox(height: NbSpacing.md),
              Text(
                l10n.circles_verify_badge_note,
                style: t.captionDefault.copyWith(color: c.textMuted),
              ),
            ],
          ),
          bottomActions: NbButton(
            label: l10n.circles_verify_submit,
            isLoading: isLoading,
            onPressed: isLoading || isLocked
                ? null
                : () => _handleSubmit(context, state),
          ),
        );
      },
    );
  }
}
