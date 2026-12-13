// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';

part 'invite_cubit.freezed.dart';

/// States emitted by [InviteCubit].
@freezed
sealed class InviteState with _$InviteState {
  /// Before an invite link is requested.
  const factory InviteState.idle() = InviteIdle;

  /// Fetching the invite link from the repository.
  const factory InviteState.loading() = InviteLoading;

  /// Invite link loaded and ready to display or share.
  const factory InviteState.loaded(InviteLink link) = InviteLoaded;

  /// Fetching the invite link failed.
  const factory InviteState.failure(AppFailure failure) = InviteFailure;

  const InviteState._();

  /// Shareable URL when in [InviteLoaded], or `null` otherwise.
  String? get url => switch (this) {
    InviteLoaded(:final link) => link.url,
    _ => null,
  };
}

/// Loads the shareable invite link for a circle.
@injectable
final class InviteCubit extends Cubit<InviteState> {
  /// Creates an [InviteCubit].
  InviteCubit(this._circlesRepository) : super(const InviteState.idle());

  final CirclesRepository _circlesRepository;
  bool _isLoading = false;

  /// Fetches the invite link for [circleId].
  ///
  /// Drops concurrent calls while a load is already in flight.
  Future<void> load(String circleId) async {
    if (_isLoading) return;

    _isLoading = true;
    emit(const InviteState.loading());
    try {
      final result = await _circlesRepository.inviteLink(circleId);
      if (isClosed) return;
      switch (result) {
        case Ok<InviteLink, AppFailure>(:final value):
          emit(InviteState.loaded(value));
        case Err<InviteLink, AppFailure>(:final error):
          emit(InviteState.failure(error));
      }
    } finally {
      _isLoading = false;
    }
  }
}
