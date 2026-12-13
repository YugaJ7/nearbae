import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/app/app.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';

const _ready = SessionReady(
  user: SessionUser(id: 'u1', email: 'a@example.com', verified: true),
  onboarding: OnboardingStatus(
    needsLegal: false,
    needsProfile: false,
    needsCircle: false,
  ),
);

void main() {
  const signedOut = SessionSignedOut();

  test('real sign-outs clear the pending email', () {
    for (final previous in <SessionState>[
      _ready,
      const SessionStarting(),
      const SessionFailed(NetworkFailure()),
    ]) {
      expect(
        clearsPendingEmail(previous, signedOut),
        isTrue,
        reason: '$previous',
      );
    }
  });

  test('cold start and non-sign-out transitions keep it', () {
    expect(clearsPendingEmail(const SessionUnknown(), signedOut), isFalse);
    expect(clearsPendingEmail(signedOut, signedOut), isFalse);
    expect(clearsPendingEmail(signedOut, const SessionStarting()), isFalse);
    expect(clearsPendingEmail(const SessionStarting(), _ready), isFalse);
  });
}
