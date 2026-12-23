import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/presentation/bloc/group_bloc.dart';
import 'package:nearbae/features/group/presentation/group_formatters.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Warning shown to a joiner whose item the host marked out of stock.
class GroupItemUnavailableBanner extends StatelessWidget {
  /// Creates a [GroupItemUnavailableBanner].
  const new({required this.me, required this.onReplace, super.key});

  /// The signed-in member (with `itemUnavailable` set).
  final GroupMember me;

  /// Opens the item editor to pick a replacement.
  final VoidCallback onReplace;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = itemsSummary(l10n, me.items);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NbSystemMessage(
          text:
              '${l10n.group_item_unavailable_title(items)} '
              '${l10n.group_item_unavailable_body}',
          icon: NbIcons.triangleAlert,
          tone: NbSystemMessageTone.warning,
        ),
        const SizedBox(height: NbSpacing.sm),
        NbButton(
          label: l10n.group_item_unavailable_replace,
          variant: NbButtonVariant.secondary,
          onPressed: onReplace,
        ),
      ],
    );
  }
}

/// Host's cards for joiners who paid by UPI or proposed cash.
class GroupHostConfirmations extends StatelessWidget {
  /// Creates a [GroupHostConfirmations].
  const new({
    required this.members,
    required this.busyAction,
    required this.onConfirm,
    required this.onReject,
    super.key,
  });

  /// Joiners waiting for the host (see `paymentsAwaitingHost`).
  final List<GroupMember> members;

  /// In-flight action, to show a spinner on the confirm button.
  final GroupBusyAction? busyAction;

  /// Confirms the member's payment (UPI received or cash agreed).
  final ValueChanged<GroupMember> onConfirm;

  /// Rejects the member's payment back to pending.
  final ValueChanged<GroupMember> onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isBusy =
        busyAction == GroupBusyAction.confirmPayment ||
        busyAction == GroupBusyAction.rejectPayment;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final member in members) ...[
          NbPaymentCard(
            amount: rupees(l10n, member.shareInr),
            payeeLabel: member.firstName,
            status: member.payment.status == MemberPaymentStatus.cashProposed
                ? NbPaymentStatus.cash
                : NbPaymentStatus.sent,
            statusLabel: paymentStatusText(l10n, member.payment.status),
            subtitle: member.payment.status == MemberPaymentStatus.sent
                ? l10n.group_host_confirm_title(
                    member.shareInr,
                    member.firstName,
                  )
                : null,
            primaryActionLabel:
                member.payment.status == MemberPaymentStatus.sent
                ? l10n.group_host_confirm_yes
                : l10n.group_host_agree_cash,
            onPrimaryAction: isBusy ? null : () => onConfirm(member),
            isPrimaryLoading: busyAction == GroupBusyAction.confirmPayment,
            secondaryActionLabel:
                member.payment.status == MemberPaymentStatus.sent
                ? l10n.group_host_confirm_no
                : l10n.group_host_reject_cash,
            onSecondaryAction: isBusy ? null : () => onReject(member),
          ),
          const SizedBox(height: NbSpacing.md),
        ],
      ],
    );
  }
}

/// Host's "Add to your {platform} cart" list with the Open-app button.
class GroupCartCard extends StatelessWidget {
  /// Creates a [GroupCartCard].
  const new({
    required this.group,
    required this.meId,
    required this.onOpenPlatform,
    super.key,
  });

  /// Current group snapshot.
  final Group group;

  /// Signed-in user id (the host).
  final String meId;

  /// Opens the delivery platform app.
  final VoidCallback onOpenPlatform;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final platform = formatPlatformName(l10n, group.platform);
    final groups = [
      for (final member in group.activeMembers)
        if (member.items.isNotEmpty)
          NbOrderMemberGroup(
            memberName: l10n.group_cart_for(
              member.userId == meId ? l10n.group_you_label : member.firstName,
            ),
            share: rupees(l10n, member.shareInr),
            items: [
              for (final item in member.items)
                NbOrderItem(
                  name: item.name,
                  quantity: item.quantity,
                  amount: item.amountInr == null
                      ? null
                      : rupees(l10n, item.amountInr!),
                  statusBadge: member.itemUnavailable
                      ? l10n.group_place_out_of_stock
                      : null,
                  statusBadgeTone: NbBadgeTone.danger,
                ),
            ],
          ),
    ];
    return NbOrderItemsCard(
      title: l10n.group_cart_overline(platform),
      groups: groups,
      platformActionLabel: l10n.group_place_open_app(platform),
      onOpenPlatform: onOpenPlatform,
    );
  }
}

/// The signed-in member's items, share and an edit button (before ordering).
class GroupMyItemsCard extends StatelessWidget {
  /// Creates a [GroupMyItemsCard].
  const new({
    required this.group,
    required this.me,
    required this.onEdit,
    super.key,
  });

  /// Current group snapshot.
  final Group group;

  /// The signed-in member.
  final GroupMember me;

  /// Opens the item editor.
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final platform = formatPlatformName(l10n, group.platform);
    final hasItems = me.items.isNotEmpty;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: NbRadius.all(NbRadius.md),
        border: Border.all(color: c.borderDefault),
      ),
      child: Padding(
        padding: const EdgeInsets.all(NbSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.group_items_title.toUpperCase(),
              style: t.monoOverline.copyWith(color: c.textMuted),
            ),
            const SizedBox(height: NbSpacing.sm),
            if (!hasItems)
              Text(
                l10n.group_items_empty(platform),
                style: t.bodyDefault.copyWith(color: c.textSecondary),
              )
            else ...[
              for (final item in me.items)
                NbItemRow(
                  name: item.name,
                  quantity: item.quantity,
                  amount: item.amountInr == null
                      ? null
                      : rupees(l10n, item.amountInr!),
                ),
              const SizedBox(height: NbSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.group_share_label,
                      style: t.bodyStrong.copyWith(color: c.textPrimary),
                    ),
                  ),
                  Text(
                    rupees(l10n, me.shareInr),
                    style: t.bodyStrong.copyWith(color: c.textPrimary),
                  ),
                ],
              ),
            ],
            const SizedBox(height: NbSpacing.md),
            NbButton(
              label: hasItems ? l10n.group_items_edit : l10n.group_items_add,
              variant: NbButtonVariant.secondary,
              leadingIcon: hasItems ? NbIcons.squarePen : NbIcons.plus,
              onPressed: onEdit,
            ),
          ],
        ),
      ),
    );
  }
}

/// After ordering: the member's items and where to pick them up.
class GroupHandoverCard extends StatelessWidget {
  /// Creates a [GroupHandoverCard].
  const new({required this.group, required this.me, super.key});

  /// Current group snapshot.
  final Group group;

  /// The signed-in member.
  final GroupMember me;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final host = memberName(group, group.hostId) ?? l10n.group_host_label;
    final place = group.meetingPoint?.label;
    final items = itemsSummary(l10n, me.items);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: Border(
          top: BorderSide(color: c.borderStrong, width: NbSpacing.xxs),
          left: BorderSide(color: c.borderDefault),
          right: BorderSide(color: c.borderDefault),
          bottom: BorderSide(color: c.borderDefault),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(NbSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.group_handover_title.toUpperCase(),
              style: t.monoOverline.copyWith(color: c.textMuted),
            ),
            if (items.isNotEmpty) ...[
              const SizedBox(height: NbSpacing.sm),
              Text(items, style: t.titleLarge.copyWith(color: c.textPrimary)),
            ],
            if (!group.isHost(me.userId)) ...[
              const SizedBox(height: NbSpacing.sm),
              Text(
                place == null
                    ? l10n.group_handover_body_no_place(host)
                    : l10n.group_handover_body(host, place),
                style: t.bodyDefault.copyWith(color: c.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Meeting point card; the host can tap it (or the button) to edit.
class GroupMeetingPointSection extends StatelessWidget {
  /// Creates a [GroupMeetingPointSection].
  const new({
    required this.group,
    required this.isHost,
    required this.onEdit,
    super.key,
  });

  /// Current group snapshot.
  final Group group;

  /// Whether the signed-in member is the host.
  final bool isHost;

  /// Opens the meeting point editor (host only).
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final point = group.meetingPoint;
    if (point == null) {
      if (!isHost || !canEditMeetingPoint(group)) {
        return const SizedBox.shrink();
      }
      return NbButton(
        label: l10n.group_meeting_point_set,
        variant: NbButtonVariant.secondary,
        leadingIcon: NbIcons.mapPin,
        onPressed: onEdit,
      );
    }
    final note = point.note;
    return MeetingPointCard(
      overline: l10n.group_meeting_point_label,
      place: note == null || note.isEmpty
          ? point.label
          : '${point.label} · $note',
      onTap: isHost && canEditMeetingPoint(group) ? onEdit : null,
    );
  }
}

/// Whether the meeting point can still be changed (any live status).
bool canEditMeetingPoint(Group group) => group.status != GroupStatus.closed;

/// Status line under the bottom actions for settled/awaiting joiners and
/// members waiting for others to receive.
class GroupStatusNote extends StatelessWidget {
  /// Creates a [GroupStatusNote].
  const new({required this.text, this.isPositive = false, super.key});

  /// Message to show.
  final String text;

  /// Success tone instead of info.
  final bool isPositive;

  @override
  Widget build(BuildContext context) => NbSystemMessage(
    text: text,
    icon: isPositive ? NbIcons.circleCheck : NbIcons.clock,
    tone: isPositive ? NbSystemMessageTone.success : NbSystemMessageTone.info,
  );
}
