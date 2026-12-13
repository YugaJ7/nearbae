import 'package:flutter_bloc/flutter_bloc.dart';

/// Manages the active page index (`0..2`) in the onboarding flow.
class OnboardingCubit extends Cubit<int> {
  /// Creates an [OnboardingCubit] starting on the first slide (`0`).
  new() : super(0);

  /// Total number of onboarding slides.
  static const int pageCount = 3;

  /// Whether the current slide is the final onboarding page.
  bool get isLast => state >= pageCount - 1;

  /// Advances to the next slide, stopping at the last page.
  void next() {
    if (!isLast) emit(state + 1);
  }

  /// Returns to the previous slide, stopping at the first page.
  void previous() {
    if (state > 0) emit(state - 1);
  }

  /// Jumps directly to [index], clamped to `0..pageCount - 1`.
  void goTo(int index) => emit(index.clamp(0, pageCount - 1));
}
