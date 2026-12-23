import 'package:hydrated_bloc/hydrated_bloc.dart';

/// Persists whether the user has already been prompted for notification
/// permission (`push_permission_prompted`).
///
/// Kept on sign-out, like `OnboardingStatusCubit`.
class PushPermissionStatusCubit extends HydratedCubit<bool> {
  /// Creates a [PushPermissionStatusCubit] defaulting to unprompted (`false`).
  new() : super(false);

  static const String _promptedKey = 'push_permission_prompted';

  /// Marks the notification permission rationale as having been shown.
  void markPrompted() => emit(true);

  @override
  bool? fromJson(Map<String, dynamic> json) {
    final raw = json[_promptedKey];
    if (raw is bool) return raw;
    return false;
  }

  @override
  Map<String, dynamic>? toJson(bool state) => <String, dynamic>{
    _promptedKey: state,
  };
}
