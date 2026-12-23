import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/features/group/domain/chat_message.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/presentation/bloc/group_bloc.dart';
import 'package:nearbae/features/group/presentation/group_view_model.dart';
import 'package:nearbae/l10n/gen/app_localizations.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Localized label for a payment badge.
String paymentBadgeLabel(AppLocalizations l10n, PaymentBadgeKind kind) =>
    switch (kind) {
      PaymentBadgeKind.host => l10n.group_host_label,
      PaymentBadgeKind.unpaid => l10n.group_badge_unpaid,
      PaymentBadgeKind.sent => l10n.group_badge_sent,
      PaymentBadgeKind.paid => l10n.group_badge_paid,
      PaymentBadgeKind.cashPending ||
      PaymentBadgeKind.cash => l10n.group_badge_cash,
      PaymentBadgeKind.outOfStock => l10n.group_place_out_of_stock,
    };

/// Badge tone for a payment badge.
NbBadgeTone paymentBadgeTone(PaymentBadgeKind kind) => switch (kind) {
  PaymentBadgeKind.host || PaymentBadgeKind.sent => NbBadgeTone.info,
  PaymentBadgeKind.paid || PaymentBadgeKind.cash => NbBadgeTone.success,
  PaymentBadgeKind.unpaid ||
  PaymentBadgeKind.cashPending => NbBadgeTone.warning,
  PaymentBadgeKind.outOfStock => NbBadgeTone.danger,
};

/// Localized payment status line for a joiner's own payment.
String paymentStatusText(AppLocalizations l10n, MemberPaymentStatus status) =>
    switch (status) {
      MemberPaymentStatus.notApplicable ||
      MemberPaymentStatus.pending => l10n.group_payment_pending,
      MemberPaymentStatus.sent => l10n.group_payment_sent,
      MemberPaymentStatus.confirmed => l10n.group_payment_confirmed,
      MemberPaymentStatus.cashProposed => l10n.group_payment_cash_proposed,
      MemberPaymentStatus.cashAgreed => l10n.group_payment_cash_agreed,
    };

/// Rupee amount, e.g. `₹58`.
String rupees(AppLocalizations l10n, int amount) =>
    l10n.group_pay_amount(amount);

/// Item names joined for a one-line summary, e.g. `Cold coffee, Chips ×2`.
String itemsSummary(AppLocalizations l10n, List<GroupItem> items) => items
    .map(
      (item) => item.quantity > 1
          ? '${item.name} ${l10n.group_quantity_times(item.quantity)}'
          : item.name,
    )
    .join(', ');

/// First name of [userId] in [group], or `null` when unknown.
String? memberName(Group group, String? userId) {
  if (userId == null) return null;
  return group.me(userId)?.firstName;
}

/// Localized text of a system chat message (server `systemCode` + params).
String systemMessageText(AppLocalizations l10n, ChatMessage message) {
  final rawName = message.params['name'] ?? message.params['firstName'];
  final name = rawName is String ? rawName : '';
  final rawLabel = message.params['label'];
  final label = rawLabel is String ? rawLabel : '';
  return switch (message.systemCode) {
    'group_created' => l10n.group_system_group_created,
    'host_changed' => l10n.group_system_host_changed(name),
    'member_joined' => l10n.group_system_member_joined(name),
    'member_left' => l10n.group_system_member_left(name),
    'order_placed' => l10n.group_system_order_placed(name),
    'share_changed' => l10n.group_system_share_changed(name),
    'item_unavailable' => l10n.group_system_item_unavailable(name),
    'meeting_point_set' => l10n.group_system_meeting_point_set(label),
    'payment_confirmed' => l10n.group_system_payment_confirmed(name),
    'refund_reminder' => l10n.group_system_refund_reminder(name),
    'refund_due' => l10n.group_system_refund_due(name),
    'refund_item_unavailable' => l10n.group_system_refund_item_unavailable(
      name,
    ),
    _ => l10n.group_system_unknown,
  };
}

/// Localized snack bar text for a one-shot [GroupTransientMessage].
String transientMessageText(
  AppLocalizations l10n,
  GroupTransientMessage message,
) => switch (message) {
  GroupTransientPaymentsNotSettled() => l10n.group_error_not_settled,
  GroupTransientItemsMissing() => l10n.group_error_items_missing,
  GroupTransientHostChangeLocked() => l10n.group_error_host_locked,
  GroupTransientShareRequired() => l10n.group_pay_share_required,
  GroupTransientHostHasNoUpi(:final hostName) => l10n.group_pay_no_upi(
    hostName ?? l10n.group_host_label,
  ),
  GroupTransientRemindTooSoon() => l10n.group_host_remind_too_soon,
  GroupTransientLeaveNotAllowed() => l10n.group_leave_ordered_blocked,
  GroupTransientReminderSent() => l10n.group_host_reminded,
  GroupTransientFindMorePosted() => l10n.group_find_more_posted,
  GroupTransientLocationRequired() => l10n.group_location_required,
  GroupTransientPaymentChanged() => l10n.group_pay_changed,
  GroupTransientMemberGone() => l10n.group_member_gone,
  GroupTransientOffline() => l10n.group_offline,
  GroupTransientServerWaking() => l10n.group_server_waking,
  GroupTransientFailure(:final failure) => failureMessage(
    l10n,
    failure,
    supportEmail: AppContact.supportEmail,
  ),
};

/// Body text of the "group ended" screen, or `null` for no extra detail.
String? endedMessage(AppLocalizations l10n, GroupCloseReason? reason) =>
    switch (reason) {
      GroupCloseReason.completed => l10n.group_ended_completed,
      GroupCloseReason.hostLeft => l10n.group_host_left_title,
      GroupCloseReason.notEnoughMembers => l10n.group_ended_not_enough,
      GroupCloseReason.adminClosed || null => null,
    };
