// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

part of 'group_bloc.dart';

/// In-flight user-initiated action in [GroupReady].
enum GroupBusyAction {
  becomeHost,
  setMeetingPoint,
  saveItems,
  payUpi,
  confirmPaid,
  payCash,
  confirmPayment,
  rejectPayment,
  remindPayment,
  markItemUnavailable,
  placeOrder,
  received,
  leave,
  close,
  findMore,
}

/// Prompt shown to a joiner after attempting to pay via UPI.
@freezed
sealed class GroupPaymentPrompt with _$GroupPaymentPrompt {
  /// A UPI app was launched; ask the user whether the payment went through.
  const factory GroupPaymentPrompt.awaitingPaymentConfirmation() =
      GroupAwaitingPaymentConfirmation;

  /// No UPI app was found; show manual copy fallback for [upiId] and
  /// [amountInr].
  const factory GroupPaymentPrompt.upiFallback({
    required String upiId,
    required int amountInr,
  }) = GroupUpiFallback;
}

/// One-shot localized message key emitted on [GroupReady.transientMessage].
@freezed
sealed class GroupTransientMessage with _$GroupTransientMessage {
  const factory GroupTransientMessage.paymentsNotSettled() =
      GroupTransientPaymentsNotSettled;
  const factory GroupTransientMessage.itemsMissing() =
      GroupTransientItemsMissing;
  const factory GroupTransientMessage.hostChangeLocked() =
      GroupTransientHostChangeLocked;
  const factory GroupTransientMessage.shareRequired() =
      GroupTransientShareRequired;
  const factory GroupTransientMessage.hostHasNoUpi({String? hostName}) =
      GroupTransientHostHasNoUpi;
  const factory GroupTransientMessage.remindTooSoon() =
      GroupTransientRemindTooSoon;
  const factory GroupTransientMessage.leaveNotAllowed() =
      GroupTransientLeaveNotAllowed;
  const factory GroupTransientMessage.reminderSent() =
      GroupTransientReminderSent;
  const factory GroupTransientMessage.findMorePosted() =
      GroupTransientFindMorePosted;
  const factory GroupTransientMessage.locationRequired() =
      GroupTransientLocationRequired;
  const factory GroupTransientMessage.paymentChanged() =
      GroupTransientPaymentChanged;
  const factory GroupTransientMessage.memberGone() = GroupTransientMemberGone;
  const factory GroupTransientMessage.offline() = GroupTransientOffline;
  const factory GroupTransientMessage.serverWaking() =
      GroupTransientServerWaking;
  const factory GroupTransientMessage.failure(AppFailure failure) =
      GroupTransientFailure;
}

/// State of [GroupBloc].
@freezed
sealed class GroupState with _$GroupState {
  /// Initial snapshot load is in progress.
  const factory GroupState.loading() = GroupLoading;

  /// Group snapshot is loaded and ready for interaction.
  const factory GroupState.ready({
    required Group group,
    required GroupMember? me,
    GroupBusyAction? busyAction,
    GroupTransientMessage? transientMessage,
    GroupPaymentPrompt? paymentPrompt,
  }) = GroupReady;

  /// Initial load failed due to no network connectivity.
  const factory GroupState.offline() = GroupOffline;

  /// Initial load timed out while the server is waking up.
  const factory GroupState.serverWaking() = GroupServerWaking;

  /// Initial load failed with an unmapped error.
  const factory GroupState.error(AppFailure failure) = GroupError;

  /// The group has closed/ended (or returned 404). Terminal: only a new
  /// [GroupEvent.started] leaves it.
  ///
  /// [left] is `true` when the current user left on their own; the group may
  /// still be running for the others.
  const factory GroupState.ended({
    GroupCloseReason? closeReason,
    String? ratingPromptId,
    @Default(false) bool left,
  }) = GroupEnded;
}
