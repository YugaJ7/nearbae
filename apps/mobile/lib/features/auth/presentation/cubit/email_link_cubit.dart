import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_state.dart';
import 'package:nearbae/features/auth/presentation/cubit/pending_email_cubit.dart';

export 'package:nearbae/features/auth/presentation/cubit/email_link_state.dart';

/// Handles incoming passwordless email sign-in links (ADR 0007 / 0028).
///
/// Drops concurrent submissions while a sign-in request is in flight.
/// Never logs email addresses or link URIs.
final class EmailLinkCubit extends Cubit<EmailLinkState> {
  new({
    required this._authRepository,
    required this._pendingEmailCubit,
  }) : super(const EmailLinkIdle());

  final AuthRepository _authRepository;
  final PendingEmailCubit _pendingEmailCubit;

  Uri? _pendingLink;

  /// Processes an incoming deep [link].
  ///
  /// Non-auth links are ignored. Concurrent calls while submitting are dropped.
  Future<void> handle(Uri link) async {
    if (state is EmailLinkSubmitting) return;
    if (!_authRepository.isEmailSignInLink(link)) return;

    final email = _pendingEmailCubit.state;
    if (email == null || email.isEmpty) {
      _pendingLink = link;
      emit(EmailLinkNeedsEmail(link));
      return;
    }

    await _completeSignIn(email: email, link: link);
  }

  /// Completes sign-in for the stored link using the user-provided [email].
  ///
  /// Does nothing if no link is waiting for confirmation or while submitting.
  Future<void> confirmEmail(String email) async {
    if (state is EmailLinkSubmitting) return;
    final link = _pendingLink;
    if (link == null) return;

    await _completeSignIn(email: email, link: link);
  }

  Future<void> _completeSignIn({
    required String email,
    required Uri link,
  }) async {
    emit(const EmailLinkSubmitting());
    final result = await _authRepository.signInWithEmailLink(
      email: email,
      link: link,
    );
    switch (result) {
      case Ok<void, AppFailure>():
        _pendingLink = null;
        unawaited(_pendingEmailCubit.clear());
        emit(const EmailLinkSucceeded());
      case Err<void, AppFailure>(
        error: AuthFailure(reason: AuthFailureReason.invalidLink),
      ):
        _pendingLink = null;
        emit(const EmailLinkInvalid());
      case Err<void, AppFailure>(:final error):
        emit(EmailLinkError(error));
    }
  }
}
