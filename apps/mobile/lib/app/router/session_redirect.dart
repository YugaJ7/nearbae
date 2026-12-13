import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';

/// Routes accessible without an active backend session.
const Set<String> _publicRoutes = {
  AppRoutes.splash,
  AppRoutes.onboarding,
  AppRoutes.signIn,
  AppRoutes.signInEmail,
  AppRoutes.signInCheck,
  AppRoutes.signInLinkConfirm,
  AppRoutes.signInLinkInvalid,
  AppRoutes.legalTerms,
  AppRoutes.legalPrivacy,
};

/// Routes accessible while the user still needs to accept legal terms.
const Set<String> _legalGateRoutes = {
  AppRoutes.legalAccept,
  AppRoutes.legalTerms,
  AppRoutes.legalPrivacy,
};

/// Pure redirect function mapping the current [location], [session], and
/// [onboardingSeen] flag to the target route, or `null` to stay put.
String? sessionRedirect({
  required String location,
  required SessionState session,
  required bool onboardingSeen,
}) {
  return switch (session) {
    SessionUnknown() => location == AppRoutes.splash ? null : AppRoutes.splash,
    SessionSignedOut() || SessionFailed() || SessionStarting() =>
      _publicRoutes.contains(location) ? null : AppRoutes.signIn,
    SessionReady(:final onboarding) => _readyRedirect(
      location: location,
      needsLegal: onboarding.needsLegal,
      needsProfile: onboarding.needsProfile,
    ),
  };
}

String? _readyRedirect({
  required String location,
  required bool needsLegal,
  required bool needsProfile,
}) {
  if (needsLegal) {
    return _legalGateRoutes.contains(location) ? null : AppRoutes.legalAccept;
  }
  if (needsProfile) {
    return location == AppRoutes.profileSetup ? null : AppRoutes.profileSetup;
  }
  // Terms and Privacy stay readable for everyone (e.g. from settings).
  if (location == AppRoutes.legalTerms || location == AppRoutes.legalPrivacy) {
    return null;
  }
  if (_publicRoutes.contains(location) ||
      location == AppRoutes.legalAccept ||
      location == AppRoutes.profileSetup) {
    return AppRoutes.home;
  }
  return null;
}
