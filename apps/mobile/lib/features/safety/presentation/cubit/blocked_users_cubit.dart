// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/safety/domain/blocked_user.dart';
import 'package:nearbae/features/safety/domain/safety_repository.dart';

part 'blocked_users_cubit.freezed.dart';

/// States emitted by [BlockedUsersCubit].
@freezed
sealed class BlockedUsersState with _$BlockedUsersState {
  /// Loading the list (renders skeleton rows).
  const factory BlockedUsersState.loading() = BlockedUsersLoading;

  /// List shown. [unblocking] holds the ids being unblocked right now;
  /// [lastUnblocked] and [actionFailure] describe the last finished unblock.
  const factory BlockedUsersState.loaded({
    required List<BlockedUser> users,
    @Default(<String>{}) Set<String> unblocking,
    BlockedUser? lastUnblocked,
    AppFailure? actionFailure,
  }) = BlockedUsersLoaded;

  /// Load failed due to no connectivity.
  const factory BlockedUsersState.offline() = BlockedUsersOffline;

  /// Load failed with a non-network error.
  const factory BlockedUsersState.error(AppFailure failure) = BlockedUsersError;
}

/// Lists blocked people and unblocks them.
@injectable
final class BlockedUsersCubit extends Cubit<BlockedUsersState> {
  /// Creates a [BlockedUsersCubit].
  BlockedUsersCubit(this._repository)
    : super(const BlockedUsersState.loading());

  final SafetyRepository _repository;

  /// Loads the list.
  Future<void> load() async {
    emit(const BlockedUsersState.loading());
    final result = await _repository.blockedUsers();
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => BlockedUsersState.loaded(users: value),
      Err(error: NetworkFailure()) => const BlockedUsersState.offline(),
      Err(:final error) => BlockedUsersState.error(error),
    });
  }

  /// Unblocks [user]; the row goes away once the server confirms.
  Future<void> unblock(BlockedUser user) async {
    final current = state;
    if (current is! BlockedUsersLoaded ||
        current.unblocking.contains(user.id)) {
      return;
    }
    emit(
      BlockedUsersState.loaded(
        users: current.users,
        unblocking: {...current.unblocking, user.id},
      ),
    );
    final result = await _repository.unblock(user.id);
    final latest = state;
    if (isClosed || latest is! BlockedUsersLoaded) return;
    final unblocking = {...latest.unblocking}..remove(user.id);
    emit(switch (result) {
      Ok() => BlockedUsersState.loaded(
        users: [
          for (final other in latest.users)
            if (other.id != user.id) other,
        ],
        unblocking: unblocking,
        lastUnblocked: user,
      ),
      Err(:final error) => BlockedUsersState.loaded(
        users: latest.users,
        unblocking: unblocking,
        actionFailure: error,
      ),
    });
  }
}
