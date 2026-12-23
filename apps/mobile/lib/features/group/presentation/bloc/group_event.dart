// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

part of 'group_bloc.dart';

/// Events handled by [GroupBloc].
@Freezed(copyWith: false)
sealed class GroupEvent with _$GroupEvent {
  /// Loads [groupId] for [currentUserId] and subscribes to realtime updates.
  const factory GroupEvent.started({
    required String groupId,
    required String currentUserId,
  }) = GroupStarted;

  /// Refetches the group snapshot (e.g. on reconnect or pull-to-refresh).
  const factory GroupEvent.refreshed() = GroupRefreshed;

  /// Refetches the group snapshot when the app returns to the foreground.
  const factory GroupEvent.appResumed() = GroupAppResumed;

  /// Internal event dispatched for every realtime change to this group.
  const factory GroupEvent.realtimeReceived(GroupChange change) =
      GroupRealtimeReceived;

  /// Claims the host role in a `host_needed` or unlocked `open` group.
  const factory GroupEvent.becomeHost() = GroupBecomeHostRequested;

  /// Sets the public handover meeting point.
  const factory GroupEvent.setMeetingPoint({
    required String label,
    String? note,
  }) = GroupMeetingPointSet;

  /// Replaces the caller's item list and optional share override.
  const factory GroupEvent.saveItems({
    required List<GroupItem> items,
    int? shareInr,
  }) = GroupItemsSaved;

  /// Launches a UPI app to pay the host's pinned UPI ID.
  ///
  /// [payeeFallbackName] is shown as the payee when the host has no first
  /// name; [note] is the UPI transaction note. Both come from the ARB file.
  const factory GroupEvent.payUpi({
    required String payeeFallbackName,
    required String note,
  }) = GroupPayUpiRequested;

  /// Confirms the caller sent their UPI payment (`markPayment(upi)`).
  ///
  /// [hostId] and [amountInr] are who and how much the caller was asked
  /// about; the payment is not marked when either has changed since.
  const factory GroupEvent.confirmPaid({String? hostId, int? amountInr}) =
      GroupConfirmPaidRequested;

  /// Proposes paying the host in cash (`markPayment(cash)`).
  const factory GroupEvent.payCash() = GroupPayCashRequested;

  /// Host confirms [userId]'s UPI or cash payment.
  const factory GroupEvent.confirmPayment(String userId) =
      GroupPaymentConfirmed;

  /// Host rejects [userId]'s payment back to `pending`.
  const factory GroupEvent.rejectPayment(String userId) = GroupPaymentRejected;

  /// Host sends a payment reminder push to [userId].
  const factory GroupEvent.remindPayment(String userId) = GroupPaymentReminded;

  /// Host flags [userId]'s item as unavailable before ordering.
  const factory GroupEvent.markItemUnavailable(String userId) =
      GroupItemUnavailableMarked;

  /// Host marks the order as placed on the delivery platform.
  const factory GroupEvent.placeOrder() = GroupPlaceOrderRequested;

  /// Marks the caller's items as received.
  const factory GroupEvent.received() = GroupReceivedMarked;

  /// Leaves the group (allowed only before the order is placed).
  const factory GroupEvent.leave() = GroupLeaveRequested;

  /// Closes a hostless (`hostNeeded`) group.
  const factory GroupEvent.close() = GroupCloseRequested;

  /// Re-posts an intent for this group to find more members.
  const factory GroupEvent.findMore({String? landmark}) =
      GroupFindMoreRequested;

  /// Clears transient banners/prompts after the UI handles them.
  const factory GroupEvent.clearTransient() = GroupTransientCleared;
}
