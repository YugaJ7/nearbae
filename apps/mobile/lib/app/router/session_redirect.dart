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

/// Exact circle routes accessible during circle onboarding and afterwards.
const Set<String> _circleRoutes = {
  AppRoutes.circles,
  AppRoutes.circlesRequest,
  AppRoutes.circlesVerify,
};

/// Routes a suspended user can still open.
const Set<String> _suspendedRoutes = {
  AppRoutes.accountSuspended,
  AppRoutes.deleteAccount,
  AppRoutes.legalTerms,
  AppRoutes.legalPrivacy,
};

bool _isCircleRoute(String location) {
  if (_circleRoutes.contains(location)) return true;
  if (!location.startsWith('/circles/') || !location.endsWith('/invite')) {
    return false;
  }
  final segments = location.split('/');
  return segments.length == 4 && segments[2].isNotEmpty;
}

/// Pure redirect function mapping the current [location], [session],
/// [onboardingSeen], [circlesEnabled], [circleSkipped], [hasLocation],
/// [locationSkipped], [pendingInviteCode], [pushPermissionPrompted], and
/// [updateRequired] to the target route, or `null` to stay put.
String? resolveOnboardingRedirect({
  required String location,
  required SessionState session,
  required bool onboardingSeen,
  bool circlesEnabled = false,
  bool circleSkipped = false,
  bool hasLocation = false,
  bool locationSkipped = false,
  String? pendingInviteCode,
  bool pushPermissionPrompted = true,
  bool updateRequired = false,
}) {
  // Wins over everything: no other screen can load data any more.
  if (updateRequired) {
    return location == AppRoutes.updateRequired
        ? null
        : AppRoutes.updateRequired;
  }
  return switch (session) {
    SessionUnknown() => location == AppRoutes.splash ? null : AppRoutes.splash,
    SessionFailed(isSuspended: true) =>
      _suspendedRoutes.contains(location) ? null : AppRoutes.accountSuspended,
    SessionSignedOut() || SessionFailed() || SessionStarting() =>
      _publicRoutes.contains(location) ? null : AppRoutes.signIn,
    SessionReady(:final user, :final onboarding) => _readyRedirect(
      location: location,
      needsLegal: onboarding.needsLegal,
      needsProfile: onboarding.needsProfile,
      isVerified: user.verified,
      circlesEnabled: circlesEnabled,
      circleSkipped: circleSkipped,
      hasLocation: hasLocation,
      locationSkipped: locationSkipped,
      pendingInviteCode: pendingInviteCode,
      pushPermissionPrompted: pushPermissionPrompted,
    ),
  };
}

String? _readyRedirect({
  required String location,
  required bool needsLegal,
  required bool needsProfile,
  required bool isVerified,
  required bool circlesEnabled,
  required bool circleSkipped,
  required bool hasLocation,
  required bool locationSkipped,
  required String? pendingInviteCode,
  required bool pushPermissionPrompted,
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
  if (circlesEnabled) {
    // A pending invite code wins over the circle step after legal and profile.
    if (pendingInviteCode != null && pendingInviteCode.isNotEmpty) {
      if (location == AppRoutes.circlesVerify) return null;
      return Uri(
        path: AppRoutes.circlesVerify,
        queryParameters: <String, String>{'code': pendingInviteCode},
      ).toString();
    }
    // Circle onboarding gate (skippable).
    if (!isVerified && !circleSkipped) {
      return _isCircleRoute(location) ? null : AppRoutes.circles;
    }
  }
  // Location onboarding gate (skippable; circle routes stay reachable when
  // circles are enabled, e.g. invite page right after creating a circle).
  if (!hasLocation && !locationSkipped) {
    if (location == AppRoutes.location ||
        (circlesEnabled && _isCircleRoute(location))) {
      return null;
    }
    return AppRoutes.location;
  }
  if (!pushPermissionPrompted) {
    return location == AppRoutes.pushPermission
        ? null
        : AppRoutes.pushPermission;
  }
  if (_publicRoutes.contains(location) ||
      location == AppRoutes.legalAccept ||
      location == AppRoutes.profileSetup ||
      location == AppRoutes.pushPermission ||
      location == AppRoutes.accountSuspended ||
      location == AppRoutes.updateRequired ||
      (!circlesEnabled && _isCircleRoute(location))) {
    return AppRoutes.home;
  }
  return null;
}
