import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/app/router/session_redirect.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';

const _verifiedUser = SessionUser(
  id: 'u1',
  email: 'a@example.com',
  verified: true,
);

const _unverifiedUser = SessionUser(
  id: 'u2',
  email: 'b@example.com',
  verified: false,
);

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

const _circleLocations = <String>[
  AppRoutes.circles,
  AppRoutes.circlesRequest,
  AppRoutes.circlesVerify,
  '/circles/c1/invite',
];

const _privateLocations = <String>[
  AppRoutes.home,
  AppRoutes.legalAccept,
  AppRoutes.profileSetup,
  AppRoutes.location,
  ..._circleLocations,
];

const _suspended = SessionFailed(SessionFailed.suspendedFailure);

const _doneOnboarding = OnboardingStatus(
  needsLegal: false,
  needsProfile: false,
  needsCircle: false,
);

void main() {
  group('Suspended and outdated', () {
    String? redirect(
      String location,
      SessionState session, {
      bool updateRequired = false,
    }) => resolveOnboardingRedirect(
      location: location,
      session: session,
      onboardingSeen: true,
      hasLocation: true,
      updateRequired: updateRequired,
    );

    test('a suspended user only gets the few allowed screens', () {
      for (final open in [
        AppRoutes.accountSuspended,
        AppRoutes.deleteAccount,
        AppRoutes.legalTerms,
        AppRoutes.legalPrivacy,
      ]) {
        expect(redirect(open, _suspended), isNull, reason: open);
      }
      for (final closed in [
        AppRoutes.home,
        AppRoutes.signIn,
        AppRoutes.profileEdit,
      ]) {
        expect(
          redirect(closed, _suspended),
          AppRoutes.accountSuspended,
          reason: closed,
        );
      }
    });

    test(
      'an old version only shows the update screen, whatever the session',
      () {
        for (final session in const <SessionState>[
          SessionSignedOut(),
          _suspended,
          SessionReady(user: _verifiedUser, onboarding: _doneOnboarding),
        ]) {
          expect(
            redirect(AppRoutes.home, session, updateRequired: true),
            AppRoutes.updateRequired,
          );
          expect(
            redirect(AppRoutes.updateRequired, session, updateRequired: true),
            isNull,
          );
        }
      },
    );

    test('a ready session leaves both screens but opens the settings ones', () {
      const ready = SessionReady(
        user: _verifiedUser,
        onboarding: _doneOnboarding,
      );
      expect(redirect(AppRoutes.accountSuspended, ready), AppRoutes.home);
      expect(redirect(AppRoutes.updateRequired, ready), AppRoutes.home);
      for (final open in [
        AppRoutes.profileEdit,
        AppRoutes.blockedUsers,
        AppRoutes.deleteAccount,
        AppRoutes.help,
        AppRoutes.openSource,
      ]) {
        expect(redirect(open, ready), isNull, reason: open);
      }
    });
  });

  group('SessionUnknown', () {
    test('stays on splash', () {
      expect(
        resolveOnboardingRedirect(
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
          resolveOnboardingRedirect(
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
            resolveOnboardingRedirect(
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
            resolveOnboardingRedirect(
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
      user: _unverifiedUser,
      onboarding: OnboardingStatus(
        needsLegal: true,
        needsProfile: true,
        needsCircle: true,
      ),
    );

    const needsProfile = SessionReady(
      user: _unverifiedUser,
      onboarding: OnboardingStatus(
        needsLegal: false,
        needsProfile: true,
        needsCircle: true,
      ),
    );

    const readyUnverified = SessionReady(
      user: _unverifiedUser,
      onboarding: OnboardingStatus(
        needsLegal: false,
        needsProfile: false,
        needsCircle: true,
      ),
    );

    const readyVerified = SessionReady(
      user: _verifiedUser,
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
          resolveOnboardingRedirect(
            location: loc,
            session: needsLegal,
            onboardingSeen: true,
            circlesEnabled: true,
            pendingInviteCode: 'ABCD2345',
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
        AppRoutes.location,
        ..._circleLocations,
        AppRoutes.home,
      ]) {
        expect(
          resolveOnboardingRedirect(
            location: loc,
            session: needsLegal,
            onboardingSeen: true,
            circlesEnabled: true,
            pendingInviteCode: 'ABCD2345',
          ),
          AppRoutes.legalAccept,
        );
      }
    });

    test('needsProfile allows profileSetup only (wins over invite)', () {
      expect(
        resolveOnboardingRedirect(
          location: AppRoutes.profileSetup,
          session: needsProfile,
          onboardingSeen: true,
          circlesEnabled: true,
          pendingInviteCode: 'ABCD2345',
        ),
        isNull,
      );
      for (final loc in [
        ..._publicLocations,
        AppRoutes.legalAccept,
        AppRoutes.location,
        ..._circleLocations,
        AppRoutes.home,
      ]) {
        expect(
          resolveOnboardingRedirect(
            location: loc,
            session: needsProfile,
            onboardingSeen: true,
            circlesEnabled: true,
            pendingInviteCode: 'ABCD2345',
          ),
          AppRoutes.profileSetup,
        );
      }
    });

    test('circles OFF skips circle step and sends to location then home', () {
      expect(
        resolveOnboardingRedirect(
          location: AppRoutes.location,
          session: readyUnverified,
          onboardingSeen: true,
        ),
        isNull,
      );

      for (final loc in [
        AppRoutes.home,
        ..._circleLocations,
        AppRoutes.profileSetup,
      ]) {
        expect(
          resolveOnboardingRedirect(
            location: loc,
            session: readyUnverified,
            onboardingSeen: true,
          ),
          AppRoutes.location,
          reason: 'circles OFF without location sends $loc to /location',
        );
      }

      for (final loc in [..._circleLocations, AppRoutes.profileSetup]) {
        expect(
          resolveOnboardingRedirect(
            location: loc,
            session: readyUnverified,
            onboardingSeen: true,
            hasLocation: true,
          ),
          AppRoutes.home,
          reason: 'circles OFF with location sends $loc to /',
        );
      }
    });

    test(
      'circles OFF ignores pending invite code and goes to location/home',
      () {
        expect(
          resolveOnboardingRedirect(
            location: AppRoutes.home,
            session: readyUnverified,
            onboardingSeen: true,
            pendingInviteCode: 'ABCD2345',
          ),
          AppRoutes.location,
        );
        expect(
          resolveOnboardingRedirect(
            location: AppRoutes.circlesVerify,
            session: readyUnverified,
            onboardingSeen: true,
            hasLocation: true,
            pendingInviteCode: 'ABCD2345',
          ),
          AppRoutes.home,
        );
        expect(
          resolveOnboardingRedirect(
            location: AppRoutes.home,
            session: readyUnverified,
            onboardingSeen: true,
            locationSkipped: true,
            pendingInviteCode: 'ABCD2345',
          ),
          isNull,
        );
      },
    );

    test(
      'pending invite wins over circle and location steps when circles ON',
      () {
        for (final session in [readyUnverified, readyVerified]) {
          for (final circleSkipped in [false, true]) {
            for (final hasLocation in [false, true]) {
              expect(
                resolveOnboardingRedirect(
                  location: AppRoutes.circlesVerify,
                  session: session,
                  onboardingSeen: true,
                  circlesEnabled: true,
                  circleSkipped: circleSkipped,
                  hasLocation: hasLocation,
                  pendingInviteCode: 'ABCD2345',
                ),
                isNull,
                reason: 'no loop when already on /circles/verify',
              );

              for (final loc in [
                AppRoutes.home,
                AppRoutes.circles,
                AppRoutes.circlesRequest,
                AppRoutes.location,
                AppRoutes.signIn,
              ]) {
                expect(
                  resolveOnboardingRedirect(
                    location: loc,
                    session: session,
                    onboardingSeen: true,
                    circlesEnabled: true,
                    circleSkipped: circleSkipped,
                    hasLocation: hasLocation,
                    pendingInviteCode: 'ABCD2345',
                  ),
                  '/circles/verify?code=ABCD2345',
                  reason:
                      'loc=$loc verified=${session.user.verified} '
                      'skipped=$circleSkipped hasLocation=$hasLocation',
                );
              }

              for (final legalDoc in [
                AppRoutes.legalTerms,
                AppRoutes.legalPrivacy,
              ]) {
                expect(
                  resolveOnboardingRedirect(
                    location: legalDoc,
                    session: session,
                    onboardingSeen: true,
                    circlesEnabled: true,
                    circleSkipped: circleSkipped,
                    hasLocation: hasLocation,
                    pendingInviteCode: 'ABCD2345',
                  ),
                  isNull,
                );
              }
            }
          }
        }
      },
    );

    test('circles ON: unverified and not skipped redirects to /circles', () {
      for (final hasLocation in [false, true]) {
        for (final loc in [
          ..._publicLocations.where(
            (l) => l != AppRoutes.legalTerms && l != AppRoutes.legalPrivacy,
          ),
          AppRoutes.legalAccept,
          AppRoutes.profileSetup,
          AppRoutes.location,
          AppRoutes.home,
        ]) {
          expect(
            resolveOnboardingRedirect(
              location: loc,
              session: readyUnverified,
              onboardingSeen: true,
              circlesEnabled: true,
              hasLocation: hasLocation,
            ),
            AppRoutes.circles,
            reason: 'loc=$loc hasLocation=$hasLocation',
          );
        }

        for (final loc in _circleLocations) {
          expect(
            resolveOnboardingRedirect(
              location: loc,
              session: readyUnverified,
              onboardingSeen: true,
              circlesEnabled: true,
              hasLocation: hasLocation,
            ),
            isNull,
            reason: 'circle route $loc must stay reachable',
          );
        }
      }
    });

    test('skipped or verified without location redirects to /location', () {
      for (final (session, skipped) in [
        (readyUnverified, true),
        (readyVerified, false),
        (readyVerified, true),
      ]) {
        expect(
          resolveOnboardingRedirect(
            location: AppRoutes.location,
            session: session,
            onboardingSeen: true,
            circlesEnabled: true,
            circleSkipped: skipped,
          ),
          isNull,
          reason: 'no loop on /location',
        );

        for (final loc in [
          ..._publicLocations.where(
            (l) => l != AppRoutes.legalTerms && l != AppRoutes.legalPrivacy,
          ),
          AppRoutes.legalAccept,
          AppRoutes.profileSetup,
          AppRoutes.home,
        ]) {
          expect(
            resolveOnboardingRedirect(
              location: loc,
              session: session,
              onboardingSeen: true,
              circlesEnabled: true,
              circleSkipped: skipped,
            ),
            AppRoutes.location,
            reason: 'loc=$loc verified=${session.user.verified} skip=$skipped',
          );
        }

        // Circle routes stay reachable when circles ON (e.g. invite page).
        for (final loc in _circleLocations) {
          expect(
            resolveOnboardingRedirect(
              location: loc,
              session: session,
              onboardingSeen: true,
              circlesEnabled: true,
              circleSkipped: skipped,
            ),
            isNull,
            reason: 'circle route $loc stays reachable without location',
          );
        }
      }
    });

    test(
      'skipped or verified with location redirects auth/legal/profile home',
      () {
        for (final (session, skipped) in [
          (readyUnverified, true),
          (readyVerified, false),
          (readyVerified, true),
        ]) {
          for (final loc in [
            ..._publicLocations.where(
              (l) => l != AppRoutes.legalTerms && l != AppRoutes.legalPrivacy,
            ),
            AppRoutes.legalAccept,
            AppRoutes.profileSetup,
          ]) {
            expect(
              resolveOnboardingRedirect(
                location: loc,
                session: session,
                onboardingSeen: true,
                circlesEnabled: true,
                circleSkipped: skipped,
                hasLocation: true,
              ),
              AppRoutes.home,
            );
          }
        }
      },
    );

    test('locationSkipped allows home and redirects auth/legal/profile home '
        'without trapping on /location', () {
      for (final (session, circleSkipped) in [
        (readyUnverified, true),
        (readyVerified, false),
        (readyVerified, true),
      ]) {
        expect(
          resolveOnboardingRedirect(
            location: AppRoutes.home,
            session: session,
            onboardingSeen: true,
            circlesEnabled: true,
            circleSkipped: circleSkipped,
            locationSkipped: true,
          ),
          isNull,
        );
        expect(
          resolveOnboardingRedirect(
            location: AppRoutes.location,
            session: session,
            onboardingSeen: true,
            circlesEnabled: true,
            circleSkipped: circleSkipped,
            locationSkipped: true,
          ),
          isNull,
        );
        for (final loc in [
          ..._publicLocations.where(
            (l) => l != AppRoutes.legalTerms && l != AppRoutes.legalPrivacy,
          ),
          AppRoutes.legalAccept,
          AppRoutes.profileSetup,
        ]) {
          expect(
            resolveOnboardingRedirect(
              location: loc,
              session: session,
              onboardingSeen: true,
              circlesEnabled: true,
              circleSkipped: circleSkipped,
              locationSkipped: true,
            ),
            AppRoutes.home,
          );
        }
      }
    });

    test('Terms and Privacy stay readable for everyone', () {
      for (final circlesEnabled in [false, true]) {
        for (final session in [
          const SessionSignedOut(),
          needsLegal,
          readyUnverified,
          readyVerified,
        ]) {
          for (final loc in [AppRoutes.legalTerms, AppRoutes.legalPrivacy]) {
            expect(
              resolveOnboardingRedirect(
                location: loc,
                session: session,
                onboardingSeen: true,
                circlesEnabled: circlesEnabled,
              ),
              isNull,
              reason:
                  'loc=$loc circles=$circlesEnabled '
                  'session=${session.runtimeType}',
            );
          }
        }
      }
    });

    test('fully onboarded keeps home, circle routes, location, and legal docs '
        'reachable without loops', () {
      for (final loc in [
        AppRoutes.home,
        AppRoutes.location,
        ..._circleLocations,
        AppRoutes.legalTerms,
        AppRoutes.legalPrivacy,
      ]) {
        expect(
          resolveOnboardingRedirect(
            location: loc,
            session: readyVerified,
            onboardingSeen: true,
            circlesEnabled: true,
            hasLocation: true,
          ),
          isNull,
          reason: 'loc=$loc should stay reachable',
        );
      }
    });
  });
}
