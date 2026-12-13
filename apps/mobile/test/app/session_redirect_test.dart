import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/app/router/session_redirect.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';

const _user = SessionUser(id: 'u1', email: 'a@example.com', verified: true);

const _publicLocations = <String>[
  AppRoutes.splash,
  AppRoutes.onboarding,
  AppRoutes.signIn,
  AppRoutes.signInEmail,
  AppRoutes.signInCheck,
  AppRoutes.signInLinkConfirm,
  AppRoutes.signInLinkInvalid,
  AppRoutes.legalTerms,
  AppRoutes.legalPrivacy,
];

const _privateLocations = <String>[
  AppRoutes.home,
  AppRoutes.legalAccept,
  AppRoutes.profileSetup,
];

void main() {
  group('SessionUnknown', () {
    test('stays on splash', () {
      expect(
        sessionRedirect(
          location: AppRoutes.splash,
          session: const SessionUnknown(),
          onboardingSeen: false,
        ),
        isNull,
      );
    });

    for (final loc in [
      ..._publicLocations.where((l) => l != AppRoutes.splash),
      ..._privateLocations,
    ]) {
      test('redirects $loc to splash', () {
        expect(
          sessionRedirect(
            location: loc,
            session: const SessionUnknown(),
            onboardingSeen: true,
          ),
          AppRoutes.splash,
        );
      });
    }
  });

  for (final (label, state) in <(String, SessionState)>[
    ('SessionSignedOut', const SessionSignedOut()),
    ('SessionStarting', const SessionStarting()),
    ('SessionFailed', const SessionFailed(NetworkFailure())),
  ]) {
    group(label, () {
      for (final loc in _publicLocations) {
        test('allows public location $loc', () {
          expect(
            sessionRedirect(
              location: loc,
              session: state,
              onboardingSeen: false,
            ),
            isNull,
          );
        });
      }

      for (final loc in _privateLocations) {
        test('redirects private location $loc to signIn', () {
          expect(
            sessionRedirect(
              location: loc,
              session: state,
              onboardingSeen: true,
            ),
            AppRoutes.signIn,
          );
        });
      }
    });
  }

  group('SessionReady', () {
    const needsLegal = SessionReady(
      user: _user,
      onboarding: OnboardingStatus(
        needsLegal: true,
        needsProfile: true,
        needsCircle: true,
      ),
    );

    const needsProfile = SessionReady(
      user: _user,
      onboarding: OnboardingStatus(
        needsLegal: false,
        needsProfile: true,
        needsCircle: true,
      ),
    );

    const readyHome = SessionReady(
      user: _user,
      onboarding: OnboardingStatus(
        needsLegal: false,
        needsProfile: false,
        needsCircle: false,
      ),
    );

    test('needsLegal allows legalAccept, legalTerms, legalPrivacy', () {
      for (final loc in [
        AppRoutes.legalAccept,
        AppRoutes.legalTerms,
        AppRoutes.legalPrivacy,
      ]) {
        expect(
          sessionRedirect(
            location: loc,
            session: needsLegal,
            onboardingSeen: true,
          ),
          isNull,
        );
      }
    });

    test('needsLegal redirects all other routes to legalAccept', () {
      for (final loc in [
        AppRoutes.splash,
        AppRoutes.onboarding,
        AppRoutes.signIn,
        AppRoutes.signInEmail,
        AppRoutes.signInCheck,
        AppRoutes.signInLinkConfirm,
        AppRoutes.signInLinkInvalid,
        AppRoutes.profileSetup,
        AppRoutes.home,
      ]) {
        expect(
          sessionRedirect(
            location: loc,
            session: needsLegal,
            onboardingSeen: true,
          ),
          AppRoutes.legalAccept,
        );
      }
    });

    test('needsProfile allows profileSetup only', () {
      expect(
        sessionRedirect(
          location: AppRoutes.profileSetup,
          session: needsProfile,
          onboardingSeen: true,
        ),
        isNull,
      );
      for (final loc in [
        ..._publicLocations,
        AppRoutes.legalAccept,
        AppRoutes.home,
      ]) {
        expect(
          sessionRedirect(
            location: loc,
            session: needsProfile,
            onboardingSeen: true,
          ),
          AppRoutes.profileSetup,
        );
      }
    });

    test(
      'fully onboarded redirects auth pages, legalAccept, profileSetup home',
      () {
        for (final loc in [
          ..._publicLocations.where(
            (l) => l != AppRoutes.legalTerms && l != AppRoutes.legalPrivacy,
          ),
          AppRoutes.legalAccept,
          AppRoutes.profileSetup,
        ]) {
          expect(
            sessionRedirect(
              location: loc,
              session: readyHome,
              onboardingSeen: true,
            ),
            AppRoutes.home,
          );
        }
      },
    );

    test('fully onboarded allows home and other private routes', () {
      expect(
        sessionRedirect(
          location: AppRoutes.home,
          session: readyHome,
          onboardingSeen: true,
        ),
        isNull,
      );
      expect(
        sessionRedirect(
          location: '/circles/123',
          session: readyHome,
          onboardingSeen: true,
        ),
        isNull,
      );
    });
  });

  test('a fully onboarded user can still open Terms and Privacy', () {
    for (final location in [AppRoutes.legalTerms, AppRoutes.legalPrivacy]) {
      expect(
        sessionRedirect(
          location: location,
          session: const SessionReady(
            user: _user,
            onboarding: OnboardingStatus(
              needsLegal: false,
              needsProfile: false,
              needsCircle: false,
            ),
          ),
          onboardingSeen: true,
        ),
        isNull,
      );
    }
  });
}
