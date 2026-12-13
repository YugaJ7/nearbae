import 'dart:async';

import 'package:bloc/bloc.dart';

/// Manages the resend cooldown countdown in whole seconds.
class ResendCooldownCubit extends Cubit<int> {
  /// Creates a [ResendCooldownCubit] with a [cooldown] duration (default 30 s)
  /// and an optional [ticker] stream factory for 1-second ticks.
  new({
    this.cooldown = const Duration(seconds: 30),
    Stream<int> Function()? ticker,
  }) : _ticker = ticker ?? _defaultTicker,
       super(0);

  /// Total cooldown duration before another resend is allowed.
  final Duration cooldown;

  final Stream<int> Function() _ticker;
  StreamSubscription<int>? _subscription;

  static Stream<int> _defaultTicker() =>
      Stream<int>.periodic(const Duration(seconds: 1), (tick) => tick);

  /// Whether the user can request a new email link right now.
  bool get canResend => state == 0;

  /// Starts or restarts the cooldown from [cooldown] seconds.
  void start() {
    unawaited(_subscription?.cancel());
    _subscription = null;

    final totalSeconds = cooldown.inSeconds;
    if (totalSeconds <= 0) {
      emit(0);
      return;
    }

    emit(totalSeconds);
    _subscription = _ticker().listen((_) {
      if (isClosed) return;
      final next = state - 1;
      if (next <= 0) {
        emit(0);
        unawaited(_subscription?.cancel());
        _subscription = null;
      } else {
        emit(next);
      }
    });
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    _subscription = null;
    await super.close();
  }
}
