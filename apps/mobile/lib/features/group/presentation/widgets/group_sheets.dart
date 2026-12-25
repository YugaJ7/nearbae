import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/presentation/group_formatters.dart';
import 'package:nearbae/features/group/presentation/group_view_model.dart';
import 'package:nearbae/features/group/presentation/items/items_form.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Meeting point chosen in [showMeetingPointSheet].
typedef MeetingPointInput = ({String label, String? note});

/// Opens the meeting point editor (host only).
Future<MeetingPointInput?> showMeetingPointSheet(
  BuildContext context, {
  MeetingPoint? current,
}) => showModalBottomSheet<MeetingPointInput>(
  context: context,
  isScrollControlled: true,
  builder: (sheetContext) => MeetingPointSheet(
    current: current,
    onClose: () => Navigator.of(sheetContext).pop(),
    onSaved: (value) => Navigator.of(sheetContext).pop(value),
  ),
);

/// Meeting point form: a public place label and an optional note.
class MeetingPointSheet extends StatefulWidget {
  /// Creates a [MeetingPointSheet].
  const new({
    required this.onClose,
    required this.onSaved,
    super.key,
    this.current,
  });

  /// Existing meeting point, if any.
  final MeetingPoint? current;

  /// Dismisses without saving.
  final VoidCallback onClose;

  /// Called with the trimmed label and note.
  final ValueChanged<MeetingPointInput> onSaved;

  @override
  State<MeetingPointSheet> createState() => _MeetingPointSheetState();
}

class _MeetingPointSheetState extends State<MeetingPointSheet> {
  late final TextEditingController _label = TextEditingController(
    text: widget.current?.label ?? '',
  );
  late final TextEditingController _note = TextEditingController(
    text: widget.current?.note ?? '',
  );
  bool _showError = false;

  @override
  void dispose() {
    _label.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!isValidMeetingPointLabel(_label.text)) {
      setState(() => _showError = true);
      return;
    }
    final note = _note.text.trim();
    widget.onSaved((
      label: _label.text.trim(),
      note: note.isEmpty ? null : note,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SheetScaffold(
        title: l10n.group_meeting_point_set,
        closeLabel: l10n.common_cancel,
        onClose: widget.onClose,
        actions: NbButton(label: l10n.group_save, onPressed: _save),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NbInput(
              hint: l10n.group_meeting_point_hint,
              controller: _label,
              leadingIcon: NbIcons.mapPin,
              maxLength: maxMeetingPointLabelLength,
              textInputAction: TextInputAction.next,
              errorText: _showError ? l10n.group_meeting_point_invalid : null,
            ),
            const SizedBox(height: NbSpacing.md),
            NbInput(
              hint: l10n.group_meeting_point_note_label,
              controller: _note,
              maxLength: maxMeetingPointNoteLength,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks whether a UPI payment went through; `true` = "Yes, I paid".
Future<bool?> showDidYouPaySheet(BuildContext context) =>
    showModalBottomSheet<bool>(
      context: context,
      builder: (sheetContext) {
        final l10n = sheetContext.l10n;
        return SheetScaffold(
          title: l10n.group_pay_did_it_go_through,
          closeLabel: l10n.common_cancel,
          onClose: () => Navigator.of(sheetContext).pop(),
          actions: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NbButton(
                label: l10n.group_pay_yes_paid,
                onPressed: () => Navigator.of(sheetContext).pop(true),
              ),
              NbButton(
                label: l10n.group_pay_not_yet,
                variant: NbButtonVariant.text,
                onPressed: () => Navigator.of(sheetContext).pop(false),
              ),
            ],
          ),
          child: Text(
            l10n.group_payment_never_claim,
            style: sheetContext.nbText.bodyDefault.copyWith(
              color: sheetContext.nbColors.textSecondary,
            ),
          ),
        );
      },
    );

/// No UPI app: shows the UPI ID and amount to copy; `true` = "Yes, I paid".
Future<bool?> showUpiFallbackSheet(
  BuildContext context, {
  required String upiId,
  required int amountInr,
}) => showModalBottomSheet<bool>(
  context: context,
  builder: (sheetContext) {
    final l10n = sheetContext.l10n;
    final c = sheetContext.nbColors;
    final t = sheetContext.nbText;
    void copy(String value) {
      unawaited(Clipboard.setData(ClipboardData(text: value)));
      NbSnackBar.show(sheetContext, l10n.group_pay_copied);
    }

    return SheetScaffold(
      title: l10n.group_pay_fallback_title,
      closeLabel: l10n.common_cancel,
      onClose: () => Navigator.of(sheetContext).pop(),
      actions: NbButton(
        label: l10n.group_pay_yes_paid,
        onPressed: () => Navigator.of(sheetContext).pop(true),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.group_pay_fallback_body,
            style: t.bodyDefault.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: NbSpacing.lg),
          DetailRow(label: upiId, value: rupees(l10n, amountInr)),
          const SizedBox(height: NbSpacing.md),
          NbButton(
            label: l10n.group_pay_copy_upi,
            variant: NbButtonVariant.secondary,
            leadingIcon: NbIcons.copy,
            onPressed: () => copy(upiId),
          ),
          const SizedBox(height: NbSpacing.sm),
          NbButton(
            label: l10n.group_pay_copy_amount,
            variant: NbButtonVariant.secondary,
            leadingIcon: NbIcons.copy,
            onPressed: () => copy('$amountInr'),
          ),
        ],
      ),
    );
  },
);

/// Host's actions for one joiner; resolves to the chosen action.
Future<HostMemberAction?> showMemberActionsSheet(
  BuildContext context, {
  required GroupMember member,
  required List<HostMemberAction> actions,
}) => showModalBottomSheet<HostMemberAction>(
  context: context,
  builder: (sheetContext) {
    final l10n = sheetContext.l10n;
    String label(HostMemberAction action) => switch (action) {
      HostMemberAction.confirmPayment => l10n.group_host_confirm_yes,
      HostMemberAction.rejectPayment => l10n.group_host_confirm_no,
      HostMemberAction.agreeCash => l10n.group_host_agree_cash,
      HostMemberAction.rejectCash => l10n.group_host_reject_cash,
      HostMemberAction.remind => l10n.group_host_remind,
      HostMemberAction.markOutOfStock => l10n.group_mark_out_of_stock,
    };
    return SheetScaffold(
      title: member.firstName,
      closeLabel: l10n.common_cancel,
      onClose: () => Navigator.of(sheetContext).pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final action in actions)
            Padding(
              padding: const EdgeInsets.only(bottom: NbSpacing.sm),
              child: NbButton(
                label: label(action),
                variant: NbButtonVariant.secondary,
                isDestructive: action == HostMemberAction.markOutOfStock,
                onPressed: () => Navigator.of(sheetContext).pop(action),
              ),
            ),
        ],
      ),
    );
  },
);

/// Group overflow menu; resolves to the chosen entry.
Future<GroupMenuAction?> showGroupMenuSheet(
  BuildContext context, {
  required List<GroupMenuAction> actions,
}) => showModalBottomSheet<GroupMenuAction>(
  context: context,
  builder: (sheetContext) {
    final l10n = sheetContext.l10n;
    return SheetScaffold(
      title: l10n.group_page_title,
      closeLabel: l10n.common_cancel,
      onClose: () => Navigator.of(sheetContext).pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final action in actions)
            Padding(
              padding: const EdgeInsets.only(bottom: NbSpacing.sm),
              child: NbButton(
                label: switch (action) {
                  GroupMenuAction.findMore => l10n.group_find_more,
                  GroupMenuAction.report => l10n.report_title,
                  GroupMenuAction.leave => l10n.group_leave,
                  GroupMenuAction.close => l10n.group_close,
                },
                variant: NbButtonVariant.secondary,
                leadingIcon: switch (action) {
                  GroupMenuAction.findMore => NbIcons.users,
                  GroupMenuAction.report => NbIcons.shieldCheck,
                  GroupMenuAction.leave || GroupMenuAction.close => null,
                },
                isDestructive:
                    action == GroupMenuAction.leave ||
                    action == GroupMenuAction.close,
                onPressed: () => Navigator.of(sheetContext).pop(action),
              ),
            ),
        ],
      ),
    );
  },
);
