/// Route paths used by the Nearbae application router.
abstract final class AppRoutes {
  /// Splash screen route.
  static const String splash = '/splash';

  /// Three-page onboarding flow route.
  static const String onboarding = '/onboarding';

  /// Sign-in screen route.
  static const String signIn = '/sign-in';

  /// Email entry screen route for passwordless sign-in.
  static const String signInEmail = '/sign-in/email';

  /// Check-your-email confirmation route after sending a sign-in link.
  static const String signInCheck = '/sign-in/check';

  /// Confirm email address route when a link is opened on another device.
  static const String signInLinkConfirm = '/sign-in/link-confirm';

  /// Invalid or expired email sign-in link route.
  static const String signInLinkInvalid = '/sign-in/link-invalid';

  /// Legal terms & privacy acceptance gate route.
  static const String legalAccept = '/legal/accept';

  /// Offline Terms & Conditions viewer route.
  static const String legalTerms = '/legal/terms';

  /// Offline Privacy Policy viewer route.
  static const String legalPrivacy = '/legal/privacy';

  /// Profile setup onboarding gate route.
  static const String profileSetup = '/profile/setup';

  /// Choose or search a circle route.
  static const String circles = '/circles';

  /// Request (create) a new circle route.
  static const String circlesRequest = '/circles/request';

  /// Verify an invite code to join a circle route.
  static const String circlesVerify = '/circles/verify';

  /// Invite friends to a circle route template.
  static const String circlesInvite = '/circles/:circleId/invite';

  /// Device location setup route.
  static const String location = '/location';

  /// Builds the invite friends route path for [circleId] and optional [name].
  static String circlesInvitePath(String circleId, {String? name}) {
    final encodedId = Uri.encodeComponent(circleId);
    final path = '/circles/$encodedId/invite';
    if (name == null || name.isEmpty) return path;
    return Uri(
      path: path,
      queryParameters: <String, String>{'name': name},
    ).toString();
  }

  /// Home screen route.
  static const String home = '/';

  /// Nearby radar and neighbour list route.
  static const String nearby = '/nearby';

  /// Profile and settings tab route.
  static const String profile = '/profile';

  /// Incoming join request screen route template.
  static const String incomingRequest = '/requests/incoming/:requestId';

  /// Match celebration screen route template.
  static const String match = '/match/:groupId';

  /// Group order chat route template (Phase 6).
  static const String group = '/groups/:groupId';

  /// Rate-your-order screen for a rating prompt (ADR 0034 #6).
  static const String rating = '/ratings/:promptId';

  /// Order history screen (ADR 0034 #5).
  static const String orders = '/orders';

  /// Notification inbox screen.
  static const String notifications = '/notifications';

  /// Notification settings screen (push categories).
  static const String notificationSettings = '/settings/notifications';

  /// Edit profile screen.
  static const String profileEdit = '/profile/edit';

  /// List of blocked people.
  static const String blockedUsers = '/settings/blocked';

  /// Account deletion screen.
  static const String deleteAccount = '/account/delete';

  /// Shown instead of the app while the account is suspended.
  static const String accountSuspended = '/account/suspended';

  /// Help & safety screen.
  static const String help = '/help';

  /// Open-source project screen.
  static const String openSource = '/open-source';

  /// Shown instead of the app when this version is too old.
  static const String updateRequired = '/update-required';

  /// Notification permission rationale screen route.
  static const String pushPermission = '/notifications/permission';

  /// Debug/profile-only developer menu route.
  static const String devMenu = '/dev';
}
