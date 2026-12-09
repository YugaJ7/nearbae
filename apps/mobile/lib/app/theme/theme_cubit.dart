import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart';

/// Persists the user's [ThemeMode] preference across restarts (ADR 0013).
@lazySingleton
class ThemeCubit extends HydratedCubit<ThemeMode> {
  new() : super(ThemeMode.system);

  static const String _modeKey = 'mode';

  /// Updates the active [ThemeMode].
  void setMode(ThemeMode mode) => emit(mode);

  @override
  ThemeMode? fromJson(Map<String, dynamic> json) {
    final raw = json[_modeKey];
    if (raw is! String) return null;
    for (final mode in ThemeMode.values) {
      if (mode.name == raw) return mode;
    }
    return null;
  }

  @override
  Map<String, dynamic>? toJson(ThemeMode state) => <String, dynamic>{
    _modeKey: state.name,
  };
}
