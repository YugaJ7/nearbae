// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/account/domain/account_repository.dart';

part 'delete_account_cubit.freezed.dart';

/// States emitted by [DeleteAccountCubit].
@freezed
sealed class DeleteAccountState with _$DeleteAccountState {
  /// Nothing sent yet.
  const factory DeleteAccountState.idle() = DeleteAccountIdle;

  /// The deletion is being sent.
  const factory DeleteAccountState.deleting() = DeleteAccountDeleting;

  /// The account is gone; the app signs out.
  const factory DeleteAccountState.deleted() = DeleteAccountDeleted;

  /// The deletion failed; the account still exists.
  const factory DeleteAccountState.failed(AppFailure failure) =
      DeleteAccountFailed;
}

/// Deletes the account once the user has confirmed.
@injectable
final class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  /// Creates a [DeleteAccountCubit].
  DeleteAccountCubit(this._repository) : super(const DeleteAccountState.idle());

  final AccountRepository _repository;

  /// Sends the deletion.
  Future<void> delete() async {
    if (state is DeleteAccountDeleting || state is DeleteAccountDeleted) return;
    emit(const DeleteAccountState.deleting());
    final result = await _repository.deleteAccount();
    if (isClosed) return;
    emit(switch (result) {
      Ok() => const DeleteAccountState.deleted(),
      Err(:final error) => DeleteAccountState.failed(error),
    });
  }
}
