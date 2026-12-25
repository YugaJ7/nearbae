// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/safety/domain/report_reason.dart';
import 'package:nearbae/features/safety/domain/safety_repository.dart';

part 'report_cubit.freezed.dart';

/// What the sheet is sending right now.
enum ReportAction { report, block }

/// State of the "Report or block" sheet.
@freezed
abstract class ReportState with _$ReportState {
  /// Creates a [ReportState].
  const factory ReportState({
    ReportReason? reason,
    @Default('') String details,

    /// Set when Report was tapped without a reason.
    @Default(false) bool showReasonError,
    ReportAction? busy,

    /// The report was sent; the sheet then only offers to block.
    @Default(false) bool isReported,

    /// The person already had an open report from this user.
    @Default(false) bool wasAlreadyReported,

    /// Blocking succeeded; the sheet closes.
    @Default(false) bool isBlocked,
    AppFailure? failure,
  }) = _ReportState;
}

/// Reports and/or blocks one person.
final class ReportCubit extends Cubit<ReportState> {
  /// Creates a [ReportCubit] about [userId], reported in [groupId] if any.
  new({required this._repository, required this.userId, this.groupId})
    : super(const ReportState());

  final SafetyRepository _repository;

  /// Person the sheet is about.
  final String userId;

  /// Group both are in, if the sheet was opened there.
  final String? groupId;

  /// Picks why the person is reported.
  void selectReason(ReportReason reason) =>
      emit(state.copyWith(reason: reason, showReasonError: false));

  /// Updates the optional free text.
  void changeDetails(String details) => emit(state.copyWith(details: details));

  /// Sends the report.
  Future<void> report() async {
    final reason = state.reason;
    if (state.busy != null || state.isReported) return;
    if (reason == null) {
      emit(state.copyWith(showReasonError: true));
      return;
    }
    emit(state.copyWith(busy: ReportAction.report, failure: null));
    final details = state.details.trim();
    final result = await _repository.report(
      userId: userId,
      groupId: groupId,
      reason: reason,
      details: details.isEmpty ? null : details,
    );
    if (isClosed) return;
    emit(switch (result) {
      Ok() => state.copyWith(busy: null, isReported: true),
      Err(error: ApiFailure(code: 'REPORT_ALREADY_OPEN')) => state.copyWith(
        busy: null,
        isReported: true,
        wasAlreadyReported: true,
      ),
      Err(:final error) => state.copyWith(busy: null, failure: error),
    });
  }

  /// Blocks the person.
  Future<void> block() async {
    if (state.busy != null || state.isBlocked) return;
    emit(state.copyWith(busy: ReportAction.block, failure: null));
    final result = await _repository.block(userId);
    if (isClosed) return;
    emit(switch (result) {
      Ok() => state.copyWith(busy: null, isBlocked: true),
      Err(:final error) => state.copyWith(busy: null, failure: error),
    });
  }
}
