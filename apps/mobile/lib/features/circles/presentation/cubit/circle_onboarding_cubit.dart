// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:injectable/injectable.dart';

part 'circle_onboarding_cubit.freezed.dart';

/// Persisted state for whether the user skipped the circle onboarding step.
@freezed
abstract class CircleOnboardingState with _$CircleOnboardingState {
  /// Creates a [CircleOnboardingState].
  const factory CircleOnboardingState({@Default(false) bool skipped}) =
      _CircleOnboardingState;
}

/// Persists on device whether the user skipped circle selection during
/// onboarding (ADR 0030).
@injectable
final class CircleOnboardingCubit extends HydratedCubit<CircleOnboardingState> {
  /// Creates a [CircleOnboardingCubit] defaulting to `skipped: false`.
  CircleOnboardingCubit() : super(const CircleOnboardingState());

  static const String _skippedKey = 'skipped';

  /// Whether the circle onboarding step has been skipped.
  bool get skipped => state.skipped;

  /// Marks the circle onboarding step as skipped.
  void skip() => emit(const CircleOnboardingState(skipped: true));

  /// Clears the skipped flag.
  void reset() => emit(const CircleOnboardingState());

  @override
  CircleOnboardingState? fromJson(Map<String, dynamic> json) {
    final raw = json[_skippedKey];
    if (raw is bool) return CircleOnboardingState(skipped: raw);
    return const CircleOnboardingState();
  }

  @override
  Map<String, dynamic>? toJson(CircleOnboardingState state) =>
      <String, dynamic>{_skippedKey: state.skipped};
}
