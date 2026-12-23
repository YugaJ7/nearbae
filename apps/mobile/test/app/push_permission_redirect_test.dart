import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/app/router/session_redirect.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';

const _user = SessionUser(id: 'u1', email: 'a@example.com', verified: true);

const _completeOnboarding = OnboardingStatus(
  needsLegal: false,
  needsProfile: false,
  needsCircle: false,
);

void main() {
  test('redirects to /notifications/permission once onboarding is complete and unprompted', () {
    const session = SessionReady(user: _user, onboarding: _completeOnboarding);

    expect(
      resolveOnboardingRedirect(
        location: AppRoutes.home,
        session: session,
        onboardingSeen: true,
        hasLocation: true,
        pushPermissionPrompted: false,
      ),
      AppRoutes.pushPermission,
    );

    expect(
      resolveOnboardingRedirect(
        location: AppRoutes.pushPermission,
        session: session,
        onboardingSeen: true,
        hasLocation: true,
        pushPermissionPrompted: false,
      ),
      isNull,
    );
  });

  test('redirects away from /notifications/permission once prompted', () {
    const session = SessionReady(user: _user, onboarding: _completeOnboarding);

    expect(
      resolveOnboardingRedirect(
        location: AppRoutes.pushPermission,
        session: session,
        onboardingSeen: true,
        hasLocation: true,
      ),
      AppRoutes.home,
    );
  });

  test(
    'completes earlier onboarding gates before /notifications/permission',
    () {
      const session = SessionReady(
        user: _user,
        onboarding: _completeOnboarding,
      );

      expect(
        resolveOnboardingRedirect(
          location: AppRoutes.home,
          session: session,
          onboardingSeen: true,
          pushPermissionPrompted: false,
        ),
        AppRoutes.location,
      );
    },
  );
}
