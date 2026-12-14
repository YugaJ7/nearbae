// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';

part 'join_circle_cubit.freezed.dart';

final RegExp _crockfordInviteCode = RegExp(r'^[0-9A-HJKMNP-TV-Z]{8}$');

/// Trims and uppercases an invite code for validation and submission.
String normalizeInviteCode(String raw) => raw.trim().toUpperCase();

/// Returns whether [raw] is a valid 8-character Crockford Base32 invite code
/// after trimming and uppercasing.
bool isValidInviteCode(String raw) =>
    _crockfordInviteCode.hasMatch(normalizeInviteCode(raw));

/// States emitted by [JoinCircleCubit].
@freezed
sealed class JoinCircleState with _$JoinCircleState {
  /// Initial state before any preview or join request.
  const factory JoinCircleState.idle() = JoinCircleIdle;

  /// Client-side validation failed before calling the repository.
  const factory JoinCircleState.invalidCode() = JoinCircleInvalidCode;

  /// A preview or join call is currently in flight.
  const factory JoinCircleState.loading() = JoinCircleLoading;

  /// Invite code resolved to a previewable [circle].
  const factory JoinCircleState.previewed({
    required Circle circle,
    required String code,
  }) = JoinCirclePreviewed;

  /// User successfully joined [circle].
  const factory JoinCircleState.joined(MyCircle circle) = JoinCircleJoined;

  /// Too many invalid invite attempts (`INVITE_ATTEMPTS_LOCKED`).
  const factory JoinCircleState.locked(AppFailure failure) = JoinCircleLocked;

  /// Preview or join failed with another [AppFailure].
  const factory JoinCircleState.failure(AppFailure failure) = JoinCircleFailure;
}

/// Handles invite code validation, circle preview, and joining a circle.
@injectable
final class JoinCircleCubit extends Cubit<JoinCircleState> {
  /// Creates a [JoinCircleCubit].
  JoinCircleCubit(this._circlesRepository)
    : super(const JoinCircleState.idle());

  final CirclesRepository _circlesRepository;
  bool _inFlight = false;

  /// Previews a circle from an invite [code].
  ///
  /// Drops concurrent calls while another preview/join request is running.
  Future<void> preview(String code) async {
    if (_inFlight) return;

    final normalized = normalizeInviteCode(code);
    if (!isValidInviteCode(normalized)) {
      emit(const JoinCircleState.invalidCode());
      return;
    }

    _inFlight = true;
    emit(const JoinCircleState.loading());
    try {
      final result = await _circlesRepository.preview(normalized);
      if (isClosed) return;
      switch (result) {
        case Ok<Circle, AppFailure>(:final value):
          emit(JoinCircleState.previewed(circle: value, code: normalized));
        case Err<Circle, AppFailure>(:final error):
          _emitFailure(error);
      }
    } finally {
      _inFlight = false;
    }
  }

  /// Joins [circleId] using its invite [code].
  ///
  /// Drops concurrent calls while another preview/join request is running.
  Future<void> join(String circleId, String code) async {
    if (_inFlight) return;

    final normalized = normalizeInviteCode(code);
    if (!isValidInviteCode(normalized)) {
      emit(const JoinCircleState.invalidCode());
      return;
    }

    _inFlight = true;
    emit(const JoinCircleState.loading());
    try {
      final result = await _circlesRepository.join(circleId, normalized);
      if (isClosed) return;
      switch (result) {
        case Ok<MyCircle, AppFailure>(:final value):
          emit(JoinCircleState.joined(value));
        case Err<MyCircle, AppFailure>(:final error):
          _emitFailure(error);
      }
    } finally {
      _inFlight = false;
    }
  }

  /// Resets back to [JoinCircleIdle] when no request is in flight.
  void reset() {
    if (_inFlight) return;
    emit(const JoinCircleState.idle());
  }

  void _emitFailure(AppFailure error) {
    if (error is ApiFailure && error.code == 'INVITE_ATTEMPTS_LOCKED') {
      emit(JoinCircleState.locked(error));
      return;
    }
    emit(JoinCircleState.failure(error));
  }
}
