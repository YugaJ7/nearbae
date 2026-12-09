/// Canonical analytics event names from SPEC §19.
///
/// All names are snake_case and within Firebase's 40-character limit.
abstract final class AnalyticsEvents {
  static const String onboardingCompleted = 'onboarding_completed';
  static const String signIn = 'sign_in';
  static const String circleJoined = 'circle_joined';
  static const String intentPosted = 'intent_posted';
  static const String intentRenewed = 'intent_renewed';
  static const String nearbyEmptyShown = 'nearby_empty_shown';
  static const String requestSent = 'request_sent';
  static const String requestAccepted = 'request_accepted';
  static const String requestDeclined = 'request_declined';
  static const String requestExpired = 'request_expired';
  static const String matchCreated = 'match_created';
  static const String paymentMarked = 'payment_marked';
  static const String orderPlaced = 'order_placed';
  static const String orderCompleted = 'order_completed';
  static const String runCreated = 'run_created';
  static const String runJoined = 'run_joined';
  static const String ratingSubmitted = 'rating_submitted';
  static const String reportSubmitted = 'report_submitted';
  static const String themeChanged = 'theme_changed';
  static const String accountDeleted = 'account_deleted';

  /// Every defined event name, useful for validation in tests.
  static const List<String> all = <String>[
    onboardingCompleted,
    signIn,
    circleJoined,
    intentPosted,
    intentRenewed,
    nearbyEmptyShown,
    requestSent,
    requestAccepted,
    requestDeclined,
    requestExpired,
    matchCreated,
    paymentMarked,
    orderPlaced,
    orderCompleted,
    runCreated,
    runJoined,
    ratingSubmitted,
    reportSubmitted,
    themeChanged,
    accountDeleted,
  ];
}
