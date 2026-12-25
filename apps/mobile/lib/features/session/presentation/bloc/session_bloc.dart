import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';

/// Backend error codes that require signing out of Firebase while keeping the
/// session in [SessionFailed] so the sign-in screen can display the error.
const Set<String> _signOutErrorCodes = {
  'UNAUTHENTICATED',
  'ACCOUNT_DELETED',
  'EMAIL_NOT_VERIFIED',
  'FORBIDDEN',
};

/// Global Bloc coordinating Firebase account state, backend session startup,
/// and onboarding completion gates (legal acceptance and profile setup).
final class SessionBloc extends Bloc<SessionEvent, SessionState> {
  new({required this._authRepository, required this._sessionRepository})
    : super(const SessionUnknown()) {
    on<SessionStarted>(_onStarted);
    // In order: a sign-out during a start is applied after that start.
    on<SessionAccountChanged>(_onAccountChanged, transformer: sequential());
    on<SessionRetryRequested>(_onRetryRequested, transformer: droppable());
    on<SessionLegalAccepted>(_onLegalAccepted, transformer: droppable());
    on<SessionProfileSubmitted>(_onProfileSubmitted, transformer: droppable());
    on<SessionRefreshRequested>(_onRefreshRequested, transformer: droppable());
    on<SessionSuspended>(_onSuspended);
    on<SessionSignOutRequested>(_onSignOutRequested, transformer: droppable());
  }

  final AuthRepository _authRepository;
  final SessionRepository _sessionRepository;

  StreamSubscription<AuthAccount?>? _accountSubscription;
  bool _keepFailedOnSignOut = false;
  String? _sessionUid;

  Future<void> _onStarted(
    SessionStarted event,
    Emitter<SessionState> emit,
  ) async {
    await _accountSubscription?.cancel();
    _accountSubscription = _authRepository.accountChanges().listen(
      (account) => add(SessionAccountChanged(account)),
    );
  }

  Future<void> _onAccountChanged(
    SessionAccountChanged event,
    Emitter<SessionState> emit,
  ) async {
    if (event.account == null) {
      _sessionUid = null;
      if (_keepFailedOnSignOut && state is SessionFailed) {
        _keepFailedOnSignOut = false;
        return;
      }
      _keepFailedOnSignOut = false;
      emit(const SessionSignedOut());
      return;
    }

    // Same user again (e.g. a re-emitted auth state): keep the session.
    if (_sessionUid == event.account!.uid &&
        (state is SessionReady || state is SessionStarting)) {
      return;
    }
    _keepFailedOnSignOut = false;
    _sessionUid = event.account!.uid;
    await _startSession(emit);
  }

  Future<void> _onRetryRequested(
    SessionRetryRequested event,
    Emitter<SessionState> emit,
  ) async {
    final account = _authRepository.currentAccount;
    if (account == null) {
      _keepFailedOnSignOut = false;
      emit(const SessionSignedOut());
      return;
    }

    // Only a failed start of this same account needs a retry: any other
    // sign-in arrives as a SessionAccountChanged.
    if (state is! SessionFailed || _sessionUid != account.uid) return;

    _keepFailedOnSignOut = false;
    await _startSession(emit);
  }

  Future<void> _startSession(Emitter<SessionState> emit) async {
    emit(const SessionStarting());
    final uid = _sessionUid;
    final result = await _sessionRepository.startSession();
    // Signed out or switched account meanwhile: this result is stale.
    if (_sessionUid != uid) return;
    switch (result) {
      case Ok<SessionStart, AppFailure>(:final value):
        emit(SessionReady(user: value.user, onboarding: value.onboarding));
      case Err<SessionStart, AppFailure>(:final error):
        final shouldSignOut =
            error is ApiFailure && _signOutErrorCodes.contains(error.code);
        emit(SessionFailed(error));
        if (shouldSignOut) {
          _keepFailedOnSignOut = true;
          await _authRepository.signOut();
        }
    }
  }

  Future<void> _onLegalAccepted(
    SessionLegalAccepted event,
    Emitter<SessionState> emit,
  ) async {
    final current = state;
    if (current is! SessionReady) return;

    emit(current.copyWith(isSubmitting: true, clearActionFailure: true));
    final versionsResult = await _sessionRepository.fetchLegalVersions();
    final afterVersions = _stillReady(current.user.id);
    if (afterVersions == null) return;
    switch (versionsResult) {
      case Err<({String terms, String privacy}), AppFailure>(:final error):
        emit(afterVersions.copyWith(isSubmitting: false, actionFailure: error));
        return;
      case Ok<({String terms, String privacy}), AppFailure>(:final value):
        final acceptResult = await _sessionRepository.acceptLegal(
          termsVersion: value.terms,
          privacyVersion: value.privacy,
        );
        final latest = _stillReady(current.user.id);
        if (latest == null) return;
        switch (acceptResult) {
          case Ok<SessionUser, AppFailure>(:final value):
            emit(
              latest.copyWith(
                user: value,
                onboarding: OnboardingStatus(
                  needsLegal: false,
                  needsProfile: latest.onboarding.needsProfile,
                  needsCircle: latest.onboarding.needsCircle,
                ),
                isSubmitting: false,
                clearActionFailure: true,
              ),
            );
          case Err<SessionUser, AppFailure>(:final error):
            emit(latest.copyWith(isSubmitting: false, actionFailure: error));
        }
    }
  }

  Future<void> _onProfileSubmitted(
    SessionProfileSubmitted event,
    Emitter<SessionState> emit,
  ) async {
    final current = state;
    if (current is! SessionReady) return;

    emit(current.copyWith(isSubmitting: true, clearActionFailure: true));
    final result = await _sessionRepository.updateProfile(event.draft);
    final latest = _stillReady(current.user.id);
    if (latest == null) return;
    switch (result) {
      case Ok<SessionUser, AppFailure>(:final value):
        emit(
          latest.copyWith(
            user: value,
            onboarding: OnboardingStatus(
              needsLegal: latest.onboarding.needsLegal,
              needsProfile: false,
              needsCircle: latest.onboarding.needsCircle,
            ),
            isSubmitting: false,
            clearActionFailure: true,
          ),
        );
      case Err<SessionUser, AppFailure>(:final error):
        emit(latest.copyWith(isSubmitting: false, actionFailure: error));
    }
  }

  /// The Ready state of [userId] if it is still current after an await, so a
  /// late response can't revive a session that was signed out meanwhile.
  SessionReady? _stillReady(String userId) {
    final latest = state;
    return latest is SessionReady && latest.user.id == userId ? latest : null;
  }

  Future<void> _onRefreshRequested(
    SessionRefreshRequested event,
    Emitter<SessionState> emit,
  ) async {
    try {
      final current = state;
      if (current is! SessionReady) return;

      final result = await _sessionRepository.fetchMe();
      final latest = _stillReady(current.user.id);
      if (latest == null) return;
      switch (result) {
        case Ok<SessionUser, AppFailure>(:final value):
          emit(
            latest.copyWith(
              user: value,
              onboarding: OnboardingStatus(
                needsLegal: latest.onboarding.needsLegal,
                needsProfile: latest.onboarding.needsProfile,
                needsCircle: !value.verified,
              ),
            ),
          );
        case Err<SessionUser, AppFailure>(
          error: SessionFailed.suspendedFailure,
        ):
          emit(const SessionFailed(SessionFailed.suspendedFailure));
        case Err<SessionUser, AppFailure>(:final ApiFailure error)
            when error.isUnauthenticated:
          // Refused with a fresh token too: the sign-in or the account is gone.
          emit(SessionFailed(error));
          _keepFailedOnSignOut = true;
          await _authRepository.signOut();
        case Err<SessionUser, AppFailure>():
          // Keep the current SessionReady state on transient refresh errors.
          return;
      }
    } finally {
      final completer = event.completer;
      if (completer != null && !completer.isCompleted) {
        completer.complete();
      }
    }
  }

  void _onSuspended(SessionSuspended event, Emitter<SessionState> emit) {
    if (state is! SessionReady) return;
    emit(const SessionFailed(SessionFailed.suspendedFailure));
  }

  Future<void> _onSignOutRequested(
    SessionSignOutRequested event,
    Emitter<SessionState> emit,
  ) async {
    _keepFailedOnSignOut = false;
    await _authRepository.signOut();
  }

  @override
  Future<void> close() async {
    await _accountSubscription?.cancel();
    await super.close();
  }
}
