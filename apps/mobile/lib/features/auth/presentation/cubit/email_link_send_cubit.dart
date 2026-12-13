import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/auth/presentation/cubit/pending_email_cubit.dart';

/// State for sending or resending a passwordless email sign-in link.
@immutable
final class EmailLinkSendState {
  const new({
    this.isSending = false,
    this.sentEmail,
    this.sentCount = 0,
    this.failure,
  });

  /// Whether a send-link request is currently in flight.
  final bool isSending;

  /// Most recent email address a link was successfully sent to.
  final String? sentEmail;

  /// Incremented on each successful send so listeners can distinguish resends.
  final int sentCount;

  /// Failure from the most recent send attempt, if any.
  final AppFailure? failure;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmailLinkSendState &&
          isSending == other.isSending &&
          sentEmail == other.sentEmail &&
          sentCount == other.sentCount &&
          failure == other.failure);

  @override
  int get hashCode => Object.hash(isSending, sentEmail, sentCount, failure);
}

/// Sends passwordless sign-in links via [AuthRepository.sendEmailLink].
final class EmailLinkSendCubit extends Cubit<EmailLinkSendState> {
  new(
    this._authRepository, {
    this._pendingEmailCubit,
  }) : super(const EmailLinkSendState());

  final AuthRepository _authRepository;
  final PendingEmailCubit? _pendingEmailCubit;

  /// Sends a sign-in link to [email], ignoring duplicate calls while sending.
  Future<void> send(String email) async {
    if (state.isSending) return;
    emit(
      EmailLinkSendState(
        isSending: true,
        sentEmail: state.sentEmail,
        sentCount: state.sentCount,
      ),
    );
    final result = await _authRepository.sendEmailLink(email);
    switch (result) {
      case Ok<void, AppFailure>():
        _pendingEmailCubit?.save(email);
        emit(
          EmailLinkSendState(
            sentEmail: email,
            sentCount: state.sentCount + 1,
          ),
        );
      case Err<void, AppFailure>(:final error):
        emit(
          EmailLinkSendState(
            sentEmail: state.sentEmail,
            sentCount: state.sentCount,
            failure: error,
          ),
        );
    }
  }
}
