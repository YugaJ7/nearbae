// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/settings/domain/account_settings.dart';
import 'package:nearbae/features/settings/domain/settings_repository.dart';

part 'notification_settings_cubit.freezed.dart';

/// States emitted by [NotificationSettingsCubit].
@freezed
sealed class NotificationSettingsState with _$NotificationSettingsState {
  /// Loading the settings (renders skeleton rows).
  const factory NotificationSettingsState.loading() =
      NotificationSettingsLoading;

  /// Settings shown; [saveFailure] is set when the last change was undone.
  const factory NotificationSettingsState.loaded({
    required AccountSettings settings,
    AppFailure? saveFailure,
  }) = NotificationSettingsLoaded;

  /// Load failed due to no connectivity.
  const factory NotificationSettingsState.offline() =
      NotificationSettingsOffline;

  /// Load failed with a non-network error.
  const factory NotificationSettingsState.error(AppFailure failure) =
      NotificationSettingsError;
}

/// Loads the push switches and saves each change right away.
///
/// A switch moves at once. Saves run one at a time and always send the latest
/// switches, so quick taps cannot overwrite each other. A change made during a
/// save is still sent when the screen closes. A failed save goes back to what
/// the server last stored.
@injectable
final class NotificationSettingsCubit extends Cubit<NotificationSettingsState> {
  /// Creates a [NotificationSettingsCubit].
  NotificationSettingsCubit(this._repository)
    : super(const NotificationSettingsState.loading());

  final SettingsRepository _repository;
  AccountSettings? _saved;
  bool _isSaving = false;

  /// Loads the current settings.
  Future<void> load() async {
    emit(const NotificationSettingsState.loading());
    final result = await _repository.load();
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        _saved = value;
        emit(NotificationSettingsState.loaded(settings: value));
      case Err(:final error):
        emit(
          error is NetworkFailure
              ? const NotificationSettingsState.offline()
              : NotificationSettingsState.error(error),
        );
    }
  }

  /// Switches [preference] and saves it.
  Future<void> setPreference(
    NotificationPreference preference, {
    required bool isOn,
  }) async {
    final current = state;
    if (current is! NotificationSettingsLoaded) return;
    emit(
      NotificationSettingsState.loaded(
        settings: current.settings.withPreference(preference, isOn: isOn),
      ),
    );
    if (_isSaving) return;
    _isSaving = true;
    await _saveUntilCurrent();
    _isSaving = false;
  }

  Future<void> _saveUntilCurrent() async {
    while (true) {
      final current = state;
      final saved = _saved;
      if (current is! NotificationSettingsLoaded ||
          saved == null ||
          current.settings == saved) {
        return;
      }
      final target = current.settings;
      final result = await _repository.save(target);
      switch (result) {
        case Ok():
          _saved = target;
        case Err(:final error):
          if (isClosed) return;
          emit(
            NotificationSettingsState.loaded(
              settings: saved,
              saveFailure: error,
            ),
          );
          await _reloadSaved(saved);
          if (isClosed) return;
      }
    }
  }

  /// A failed save may still have reached the server (a lost answer), so ask
  /// what it stored. Keeps [shown] when that fails too.
  Future<void> _reloadSaved(AccountSettings shown) async {
    final result = await _repository.load();
    if (isClosed) return;
    if (result case Ok(:final value)) {
      _saved = value;
      final current = state;
      final isUntouched =
          current is NotificationSettingsLoaded && current.settings == shown;
      if (isUntouched && value != shown) {
        emit(NotificationSettingsState.loaded(settings: value));
      }
    }
  }
}
