import 'package:hydrated_bloc/hydrated_bloc.dart';

/// Persists whether the user has completed or skipped onboarding.
///
/// Kept on sign-out (ADR 0028 item 8).
class OnboardingStatusCubit extends HydratedCubit<bool> {
  /// Creates an [OnboardingStatusCubit] defaulting to unseen (`false`).
  new() : super(false);

  static const String _seenKey = 'seen';

  /// Marks onboarding as seen.
  void markSeen() => emit(true);

  @override
  bool? fromJson(Map<String, dynamic> json) {
    final raw = json[_seenKey];
    if (raw is bool) return raw;
    return false;
  }

  @override
  Map<String, dynamic>? toJson(bool state) => <String, dynamic>{
    _seenKey: state,
  };
}
