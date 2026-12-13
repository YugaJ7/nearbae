import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/features/auth/presentation/cubit/pending_email_cubit.dart';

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

  test('defaults to null when nothing is persisted', () async {
    final cubit = PendingEmailCubit();
    expect(cubit.state, isNull);
    await cubit.close();
  });

  test('save persists email and clear resets to null', () async {
    final cubit = PendingEmailCubit()..save('user@example.com');
    expect(cubit.state, 'user@example.com');
    expect(cubit.toJson('user@example.com'), {'email': 'user@example.com'});

    await cubit.clear();
    expect(cubit.state, isNull);
    expect(cubit.toJson(null), {'email': null});
    await cubit.close();
  });

  test(
    'fromJson restores valid string and rejects empty or wrong type',
    () async {
      final cubit = PendingEmailCubit();
      expect(cubit.fromJson({'email': 'a@b.com'}), 'a@b.com');
      expect(cubit.fromJson({'email': ''}), isNull);
      expect(cubit.fromJson({'email': 42}), isNull);
      expect(cubit.fromJson({}), isNull);
      await cubit.close();
    },
  );

  test('hydrates persisted email on creation', () async {
    when(() => storage.read('PendingEmailCubit'))
        .thenReturn({'email': 'saved@example.com'});

    final cubit = PendingEmailCubit();
    expect(cubit.state, 'saved@example.com');
    await cubit.close();
  });
}
