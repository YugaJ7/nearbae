// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/presentation/cubit/join_circle_cubit.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/settings/domain/settings_repository.dart';

part 'women_only_cubit.freezed.dart';

/// State for the women-only radar toggle and invite-code join flow.
@freezed
abstract class WomenOnlyState with _$WomenOnlyState {
  /// Creates a [WomenOnlyState].
  const factory WomenOnlyState({
    @Default(false) bool radarEnabled,
    @Default(false) bool canToggleRadar,
    @Default(false) bool isToggling,
    AppFailure? radarFailure,
    @Default(JoinCircleState.idle()) JoinCircleState joinState,
  }) = _WomenOnlyState;
}

/// Coordinates the women-only radar setting and joining a women-only circle
/// by invite code (delegating join logic to [JoinCircleCubit]).
@injectable
final class WomenOnlyCubit extends Cubit<WomenOnlyState> {
  /// Creates a [WomenOnlyCubit].
  ///
  /// The radar toggle is enabled only when [gender] is [ProfileGender.female].
  WomenOnlyCubit(
    this._settingsRepository,
    CirclesRepository circlesRepository, {
    @factoryParam required ProfileGender gender,
    @factoryParam bool? initialRadar,
  }) : _joinCubit = JoinCircleCubit(circlesRepository),
       super(
         WomenOnlyState(
           radarEnabled: initialRadar ?? false,
           canToggleRadar: gender == ProfileGender.female,
         ),
       ) {
    _joinSubscription = _joinCubit.stream.listen((joinState) {
      if (!isClosed) {
        emit(state.copyWith(joinState: joinState));
      }
    });
  }

  final SettingsRepository _settingsRepository;
  final JoinCircleCubit _joinCubit;
  StreamSubscription<JoinCircleState>? _joinSubscription;
  bool _isToggling = false;

  /// Updates `womenOnlyRadar`. Ignored unless [WomenOnlyState.canToggleRadar]
  /// is `true` or when another toggle request is already in flight.
  Future<void> toggleRadar({required bool enabled}) async {
    if (!state.canToggleRadar || _isToggling) return;

    _isToggling = true;
    emit(state.copyWith(isToggling: true, radarFailure: null));
    try {
      final result = await _settingsRepository.setWomenOnlyRadar(enabled);
      if (isClosed) return;
      switch (result) {
        case Ok<bool, AppFailure>(:final value):
          emit(
            state.copyWith(
              radarEnabled: value,
              isToggling: false,
              radarFailure: null,
            ),
          );
        case Err<bool, AppFailure>(:final error):
          emit(state.copyWith(isToggling: false, radarFailure: error));
      }
    } finally {
      _isToggling = false;
    }
  }

  /// Previews a women-only circle by invite [code].
  Future<void> previewCode(String code) => _joinCubit.preview(code);

  /// Joins a women-only circle [circleId] using its invite [code].
  Future<void> joinCircle(String circleId, String code) =>
      _joinCubit.join(circleId, code);

  /// Resets the nested invite-code join flow back to idle.
  void resetJoin() => _joinCubit.reset();

  @override
  Future<void> close() async {
    await _joinSubscription?.cancel();
    await _joinCubit.close();
    await super.close();
  }
}
