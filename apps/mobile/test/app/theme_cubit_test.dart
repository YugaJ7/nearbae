import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';

class _MockStorage extends Mock implements Storage;

void main() {
  late Storage storage;

  setUp(() {
    storage = _MockStorage();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.delete(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    HydratedBloc.storage = storage;
  });

  tearDown(() {
    HydratedBloc.storage = null;
  });

  test('defaults to ThemeMode.system', () {
    expect(ThemeCubit().state, ThemeMode.system);
  });

  blocTest<ThemeCubit, ThemeMode>(
    'setMode emits the selected ThemeMode',
    build: ThemeCubit.new,
    act: (cubit) => cubit
      ..setMode(ThemeMode.light)
      ..setMode(ThemeMode.dark)
      ..setMode(ThemeMode.system),
    expect: () => const [ThemeMode.light, ThemeMode.dark, ThemeMode.system],
  );

  test('toJson / fromJson round-trips every ThemeMode', () {
    final cubit = ThemeCubit();
    for (final mode in ThemeMode.values) {
      final json = cubit.toJson(mode);
      expect(json, isNotNull);
      expect(cubit.fromJson(json!), mode);
    }
  });

  test('fromJson returns null on missing or invalid values', () {
    final cubit = ThemeCubit();
    expect(cubit.fromJson(<String, dynamic>{}), isNull);
    expect(cubit.fromJson(<String, dynamic>{'mode': 42}), isNull);
    expect(cubit.fromJson(<String, dynamic>{'mode': 'sepia'}), isNull);
  });
}
