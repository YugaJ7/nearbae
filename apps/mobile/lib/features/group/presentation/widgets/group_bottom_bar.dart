import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/presentation/bloc/group_bloc.dart';
import 'package:nearbae/features/group/presentation/chat/chat_bloc.dart';
import 'package:nearbae/features/group/presentation/group_formatters.dart';
import 'package:nearbae/features/group/presentation/group_view_model.dart';
import 'package:nearbae/features/group/presentation/widgets/group_order_cards.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Pinned bottom area: the current user's main action, handover quick
/// replies (after ordering) and the chat composer.
class GroupBottomBar extends StatelessWidget {
  /// Creates a [GroupBottomBar].
  const new({
    required this.group,
    required this.me,
    required this.busyAction,
    required this.onEditItems,
    required this.onAlreadyPaid,
    super.key,
  });

  /// Current group snapshot.
  final Group group;

  /// The signed-in member, if still in the group.
  final GroupMember? me;

  /// In-flight action, to show spinners and block double taps.
  final GroupBusyAction? busyAction;

  /// Opens the item editor.
  final VoidCallback onEditItems;

  /// Asks a joiner to confirm a UPI payment made earlier, without opening the
  /// UPI app again.
  final VoidCallback onAlreadyPaid;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final action = _PrimaryAction(
      group: group,
      me: me,
      busyAction: busyAction,
      onEditItems: onEditItems,
      onAlreadyPaid: onAlreadyPaid,
    );
    final showQuickReplies =
        group.status == GroupStatus.ordered && (me?.active ?? false);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        action,
        if (showQuickReplies) ...[
          const SizedBox(height: NbSpacing.sm),
          NbQuickReplies(
            replies: [
              l10n.group_quick_on_my_way,
              l10n.group_quick_at_gate,
              l10n.group_quick_arrived,
            ],
            onSelected: (reply) =>
                context.read<ChatBloc>().add(ChatEvent.quickReply(reply)),
          ),
        ],
        const SizedBox(height: NbSpacing.sm),
        NbChatComposer(
          hint: l10n.group_chat_hint,
          sendSemanticLabel: l10n.group_chat_send,
          maxLength: maxChatMessageLength,
          isEnabled: me?.active ?? false,
          onSend: (text) => context.read<ChatBloc>().add(ChatEvent.send(text)),
        ),
      ],
    );
  }
}

class _PrimaryAction extends StatelessWidget {
  const new({
    required this.group,
    required this.me,
    required this.busyAction,
    required this.onEditItems,
    required this.onAlreadyPaid,
  });

  final Group group;
  final GroupMember? me;
  final GroupBusyAction? busyAction;
  final VoidCallback onEditItems;
  final VoidCallback onAlreadyPaid;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final bloc = context.read<GroupBloc>();
    final isBusy = busyAction != null;
    final member = me;
    final host = memberName(group, group.hostId) ?? l10n.group_host_label;

    switch (primaryActionFor(group, member)) {
      case GroupPrimaryAction.becomeHost:
        return Semantics(
          hint: l10n.group_become_host_semantic,
          child: NbButton(
            label: l10n.group_become_host,
            isLoading: busyAction == GroupBusyAction.becomeHost,
            onPressed: isBusy
                ? null
                : () => bloc.add(const GroupEvent.becomeHost()),
          ),
        );
      case GroupPrimaryAction.addItems:
        return NbButton(
          label: l10n.group_items_add,
          leadingIcon: NbIcons.plus,
          onPressed: isBusy ? null : onEditItems,
        );
      case GroupPrimaryAction.pay:
        final upi = group.hostUpiId;
        final share = member?.shareInr ?? 0;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (upi == null || upi.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: NbSpacing.sm),
                child: Text(
                  l10n.group_pay_no_upi(host),
                  style: t.captionDefault.copyWith(color: c.textSecondary),
                ),
              )
            else ...[
              NbButton(
                label: l10n.group_pay_upi_cta(host, share),
                isLoading: busyAction == GroupBusyAction.payUpi,
                onPressed: isBusy
                    ? null
                    : () => bloc.add(
                        GroupEvent.payUpi(
                          payeeFallbackName: l10n.group_host_label,
                          note: l10n.group_upi_note,
                        ),
                      ),
              ),
              NbButton(
                label: l10n.group_pay_already_paid,
                variant: NbButtonVariant.text,
                isLoading: busyAction == GroupBusyAction.confirmPaid,
                onPressed: isBusy ? null : onAlreadyPaid,
              ),
            ],
            NbButton(
              label: l10n.group_pay_cash,
              variant: upi == null || upi.isEmpty
                  ? NbButtonVariant.primary
                  : NbButtonVariant.text,
              isLoading: busyAction == GroupBusyAction.payCash,
              onPressed: isBusy
                  ? null
                  : () => bloc.add(const GroupEvent.payCash()),
            ),
          ],
        );
      case GroupPrimaryAction.awaitingHost:
        return GroupStatusNote(
          text: paymentStatusText(l10n, member!.payment.status),
        );
      case GroupPrimaryAction.settled:
        return GroupStatusNote(
          text: paymentStatusText(l10n, member!.payment.status),
          isPositive: true,
        );
      case GroupPrimaryAction.placeOrder:
        final ready = isReadyToOrder(group);
        final platform = formatPlatformName(l10n, group.platform);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: NbSpacing.sm),
              child: Text(
                ready
                    ? l10n.group_place_ready(platform)
                    : l10n.group_place_not_ready,
                style: t.captionDefault.copyWith(
                  color: ready ? c.textSuccess : c.textSecondary,
                ),
              ),
            ),
            NbButton(
              label: l10n.group_place_mark_placed,
              isLoading: busyAction == GroupBusyAction.placeOrder,
              onPressed: isBusy || !ready
                  ? null
                  : () => bloc.add(const GroupEvent.placeOrder()),
            ),
          ],
        );
      case GroupPrimaryAction.markReceived:
        return NbButton(
          label: l10n.group_mark_received,
          isLoading: busyAction == GroupBusyAction.received,
          onPressed: isBusy
              ? null
              : () => bloc.add(const GroupEvent.received()),
        );
      case GroupPrimaryAction.waitingForOthers:
        return GroupStatusNote(
          text: l10n.group_received_waiting(pendingReceivers(group)),
          isPositive: true,
        );
      case GroupPrimaryAction.none:
        return const SizedBox.shrink();
    }
  }
}
