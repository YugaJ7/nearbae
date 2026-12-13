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

  /// Home screen route.
  static const String home = '/';
}
