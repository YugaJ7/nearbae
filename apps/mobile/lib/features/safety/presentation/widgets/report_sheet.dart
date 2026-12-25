import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/safety/domain/report_reason.dart';
import 'package:nearbae/features/safety/domain/safety_repository.dart';
import 'package:nearbae/features/safety/presentation/cubit/report_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Someone who can be reported or blocked.
typedef ReportTarget = ({String userId, String name});

/// Opens the "Report or block" sheet about [target] and tells the user when
/// the person was blocked. Resolves to whether that happened.
///
/// Pass [groupId] when both are in that group: the report then carries its
/// latest chat messages.
Future<bool> showReportSheet(
  BuildContext context, {
  required ReportTarget target,
  String? groupId,
  SafetyRepository? repository,
}) async {
  final blocked = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => BlocProvider<ReportCubit>(
      create: (_) => ReportCubit(
        repository: repository ?? getIt<SafetyRepository>(),
        userId: target.userId,
        groupId: groupId,
      ),
      child: ReportSheet(name: target.name, isInGroup: groupId != null),
    ),
  );
  if (blocked != true) return false;
  if (context.mounted) {
    final l10n = context.l10n;
    NbSnackBar.show(
      context,
      groupId == null
          ? l10n.report_blocked(target.name)
          : l10n.report_blocked_in_group(target.name),
    );
  }
  return true;
}

/// Asks which of [targets] the report is about.
Future<ReportTarget?> showReportTargetSheet(
  BuildContext context, {
  required List<ReportTarget> targets,
}) => showModalBottomSheet<ReportTarget>(
  context: context,
  builder: (sheetContext) {
    final l10n = sheetContext.l10n;
    return SheetScaffold(
      title: l10n.report_pick_title,
      closeLabel: l10n.common_cancel,
      onClose: () => Navigator.of(sheetContext).pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final target in targets)
            Padding(
              padding: const EdgeInsets.only(bottom: NbSpacing.sm),
              child: NbButton(
                label: target.name,
                variant: NbButtonVariant.secondary,
                onPressed: () => Navigator.of(sheetContext).pop(target),
              ),
            ),
        ],
      ),
    );
  },
);

/// Content of the "Report or block" sheet. Pops `true` after blocking.
///
/// Expects a [ReportCubit] above it.
class ReportSheet extends StatelessWidget {
  /// Creates a [ReportSheet] about [name].
  const new({required this.name, required this.isInGroup, super.key});

  /// First name of the person.
  final String name;

  /// Whether the report carries the group's latest chat messages.
  final bool isInGroup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ReportCubit, ReportState>(
      listenWhen: (previous, current) =>
          !previous.isBlocked && current.isBlocked,
      listener: (context, _) {
        // Never pop the page below when the sheet is already closing.
        if (ModalRoute.of(context)?.isCurrent ?? false) {
          Navigator.of(context).pop(true);
        }
      },
      builder: (context, state) {
        final isBusy = state.busy != null;
        return _StayWhileBusy(
          isBusy: isBusy,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: SheetScaffold(
              title: switch (state) {
                ReportState(wasAlreadyReported: true) =>
                  l10n.report_already_title,
                ReportState(isReported: true) => l10n.report_sent_title,
                _ => l10n.report_title,
              },
              closeLabel: l10n.common_cancel,
              onClose: () => Navigator.of(context).maybePop(),
              actions: _Actions(name: name, state: state),
              child: state.isReported
                  ? _SentBody(
                      name: name,
                      wasAlreadyReported: state.wasAlreadyReported,
                    )
                  : _Form(name: name, isInGroup: isInGroup, state: state),
            ),
          ),
        );
      },
    );
  }
}

/// Keeps the sheet open until the answer is in. Otherwise a block that fails
/// after the sheet was closed would look like it worked.
class _StayWhileBusy extends StatelessWidget {
  const new({required this.isBusy, required this.child});

  final bool isBusy;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !isBusy,
    // The sheet's drag-to-close ignores PopScope, so take the drag here.
    child: GestureDetector(
      onVerticalDragUpdate: isBusy ? (_) {} : null,
      child: child,
    ),
  );
}

class _Form extends StatelessWidget {
  const new({required this.name, required this.isInGroup, required this.state});

  final String name;
  final bool isInGroup;
  final ReportState state;

  static String _reasonLabel(AppLocalizations l10n, ReportReason reason) =>
      switch (reason) {
        ReportReason.harassment => l10n.report_reason_harassment,
        ReportReason.unsafeBehaviour => l10n.report_reason_unsafe,
        ReportReason.noShow => l10n.report_reason_no_show,
        ReportReason.paymentIssue => l10n.report_reason_payment,
        ReportReason.fakeProfile => l10n.report_reason_fake,
        ReportReason.underage => l10n.report_reason_underage,
        ReportReason.spam => l10n.report_reason_spam,
        ReportReason.other => l10n.report_reason_other,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final cubit = context.read<ReportCubit>();
    final isBusy = state.busy != null;
    final overline = t.monoOverline.copyWith(color: c.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.report_intro(name),
          style: t.bodyDefault.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: NbSpacing.lg),
        Text(l10n.report_reason_label.toUpperCase(), style: overline),
        const SizedBox(height: NbSpacing.sm),
        NbChoiceChipGroup<ReportReason>(
          options: [
            for (final reason in ReportReason.values)
              (reason, _reasonLabel(l10n, reason)),
          ],
          selected: state.reason,
          onSelected: isBusy ? null : cubit.selectReason,
        ),
        if (state.showReasonError) ...[
          const SizedBox(height: NbSpacing.xs),
          _ErrorText(l10n.report_reason_required),
        ],
        const SizedBox(height: NbSpacing.lg),
        Text(l10n.report_details_label.toUpperCase(), style: overline),
        const SizedBox(height: NbSpacing.sm),
        NbInput(
          hint: l10n.report_details_hint,
          isEnabled: !isBusy,
          maxLength: reportDetailsMaxLength,
          maxLines: 4,
          onChanged: cubit.changeDetails,
        ),
        const SizedBox(height: NbSpacing.md),
        if (isInGroup) ...[
          NbPrivacyNote(
            text: l10n.report_chat_note,
            icon: NbIcons.messageCircle,
          ),
          const SizedBox(height: NbSpacing.sm),
        ],
        NbPrivacyNote(text: l10n.report_block_note, icon: NbIcons.shieldCheck),
      ],
    );
  }
}

class _SentBody extends StatelessWidget {
  const new({required this.name, required this.wasAlreadyReported});

  final String name;
  final bool wasAlreadyReported;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            wasAlreadyReported
                ? l10n.report_already_body(name)
                : l10n.report_sent_body,
            style: context.nbText.bodyDefault.copyWith(
              color: context.nbColors.textMuted,
            ),
          ),
        ),
        const SizedBox(height: NbSpacing.md),
        NbPrivacyNote(text: l10n.report_block_note, icon: NbIcons.shieldCheck),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const new({required this.name, required this.state});

  final String name;
  final ReportState state;

  static String _message(AppLocalizations l10n, AppFailure failure) =>
      switch (failure) {
        ApiFailure(code: 'NOT_FOUND') => l10n.report_person_gone,
        _ => failureMessage(
          l10n,
          failure,
          supportEmail: AppContact.supportEmail,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<ReportCubit>();
    final isBusy = state.busy != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Inside the sheet: a snack bar would show up behind it.
        if (state.failure case final failure?) ...[
          _ErrorText(_message(l10n, failure)),
          const SizedBox(height: NbSpacing.sm),
        ],
        if (state.isReported)
          NbButton(
            label: l10n.report_done,
            onPressed: isBusy ? null : () => Navigator.of(context).pop(),
          )
        else
          NbButton(
            label: l10n.report_submit,
            isLoading: state.busy == ReportAction.report,
            onPressed: isBusy ? null : () => unawaited(cubit.report()),
          ),
        const SizedBox(height: NbSpacing.md),
        NbButton(
          label: l10n.report_block(name),
          variant: NbButtonVariant.secondary,
          isLoading: state.busy == ReportAction.block,
          onPressed: isBusy ? null : () => unawaited(cubit.block()),
        ),
      ],
    );
  }
}

class _ErrorText extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      text,
      style: context.nbText.captionDefault.copyWith(
        color: context.nbColors.textDanger,
      ),
    ),
  );
}
