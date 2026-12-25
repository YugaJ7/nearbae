import 'dart:async';

import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';

/// Mocked identity provider.
class MockAuthRepository extends Mock implements AuthRepository;

/// Mocked session API.
class MockSessionRepository extends Mock implements SessionRepository;

/// Account used by [SessionHarness].
const AuthAccount testAccount = AuthAccount(
  uid: 'uid-1',
  email: 'aman@example.com',
  emailVerified: true,
);

/// Signed-in user with a complete profile.
const SessionUser testUser = SessionUser(
  id: 'u1',
  email: 'aman@example.com',
  displayName: 'Aman Kumar',
  avatarColor: AvatarColorId.amber,
  gender: ProfileGender.preferNot,
  upiId: 'aman@upi',
  verified: true,
  feesSavedInr: 240,
  ordersPooled: 8,
);

/// A [SessionBloc] over mocks, signed in as its user once [start] completes.
class SessionHarness {
  /// Creates a [SessionHarness].
  new({SessionUser user = testUser}) {
    when(auth.accountChanges).thenAnswer((_) => _accounts.stream);
    when(() => auth.currentAccount).thenReturn(testAccount);
    when(auth.signOut).thenAnswer((_) async => _accounts.add(null));
    when(sessions.startSession).thenAnswer(
      (_) async => Ok(
        SessionStart(
          user: user,
          onboarding: const OnboardingStatus(
            needsLegal: false,
            needsProfile: false,
            needsCircle: false,
          ),
          isNewUser: false,
        ),
      ),
    );
    bloc = SessionBloc(authRepository: auth, sessionRepository: sessions)
      ..add(const SessionStarted());
  }

  final MockAuthRepository auth = MockAuthRepository();
  final MockSessionRepository sessions = MockSessionRepository();
  final StreamController<AuthAccount?> _accounts =
      StreamController<AuthAccount?>.broadcast();

  /// Bloc under the page being tested.
  late final SessionBloc bloc;

  /// Signs in and waits until the bloc has settled.
  Future<void> start() async {
    await Future<void>.delayed(Duration.zero);
    _accounts.add(testAccount);
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }

  /// Closes the bloc and its account stream. Not awaited: after a widget test
  /// its fake clock stands still, so the futures would never complete.
  void dispose() {
    unawaited(bloc.close());
    unawaited(_accounts.close());
  }
}
