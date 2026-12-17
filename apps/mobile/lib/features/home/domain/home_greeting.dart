/// Time-of-day period for the Home screen greeting.
enum GreetingPeriod {
  /// 05:00 through 11:59 local time.
  morning,

  /// 12:00 through 16:59 local time.
  afternoon,

  /// 17:00 through 04:59 local time.
  evening,
}

/// Returns the [GreetingPeriod] for [now]'s local hour.
GreetingPeriod greetingPeriodFor(DateTime now) {
  final hour = now.toLocal().hour;
  if (hour >= 5 && hour < 12) return GreetingPeriod.morning;
  if (hour >= 12 && hour < 17) return GreetingPeriod.afternoon;
  return GreetingPeriod.evening;
}

/// Extracts the first whitespace-separated word of [displayName], or [fallback]
/// when [displayName] is null or blank.
String greetingFirstName(String? displayName, {required String fallback}) {
  final trimmed = displayName?.trim() ?? '';
  if (trimmed.isEmpty) return fallback;
  return trimmed.split(RegExp(r'\s+')).first;
}
