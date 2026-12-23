// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/match/domain/match_group.dart';
import 'package:nearbae/features/match/domain/match_repository.dart';

part 'match_cubit.freezed.dart';

/// States emitted by [MatchCubit].
@freezed
sealed class MatchState with _$MatchState {
  /// Initial state before [MatchCubit.load] is called.
  const factory MatchState.initial() = MatchInitial;

  /// Loading the matched group details.
  const factory MatchState.loading() = MatchLoading;

  /// Matched group loaded and ready to display.
  const factory MatchState.loaded(MatchGroup group) = MatchLoaded;

  /// Failed to load the matched group.
  const factory MatchState.failure(AppFailure failure) = MatchFailure;
}

/// Loads the matched group snapshot for the match screen.
@injectable
final class MatchCubit extends Cubit<MatchState> {
  /// Creates a [MatchCubit].
  MatchCubit(this._repository) : super(const MatchState.initial());

  final MatchRepository _repository;

  /// Fetches the group snapshot for [groupId].
  Future<void> load(String groupId) async {
    emit(const MatchState.loading());
    final result = await _repository.getGroup(groupId);
    if (isClosed) return;
    switch (result) {
      // A group with no members can't be shown; treat it as a failed load.
      case Ok(:final value) when value.members.isEmpty:
        emit(const MatchState.failure(UnknownFailure()));
      case Ok(:final value):
        emit(MatchState.loaded(value));
      case Err(:final error):
        emit(MatchState.failure(error));
    }
  }
}
