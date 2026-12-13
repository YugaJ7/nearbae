import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/features/circles/presentation/cubit/pending_invite_cubit.dart';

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

  group('parseJoinCode', () {
    test('accepts valid 8-char Crockford Base32 code and uppercases it', () {
      final uri = Uri.parse('https://nearbae-in.web.app/join/ab23cd45');
      expect(PendingInviteCubit.parseJoinCode(uri), 'AB23CD45');
    });

    test('rejects wrong host, scheme, path, length, or excluded chars', () {
      for (final raw in [
        'http://nearbae-in.web.app/join/AB23CD45',
        'https://evil.example/join/AB23CD45',
        'https://nearbae-in.web.app/invite/AB23CD45',
        'https://nearbae-in.web.app/join/AB23CD45/extra',
        'https://nearbae-in.web.app/join/SHORT',
        'https://nearbae-in.web.app/join/TOOLONGCODE',
        'https://nearbae-in.web.app/join/AB23ILOU',
      ]) {
        expect(
          PendingInviteCubit.parseJoinCode(Uri.parse(raw)),
          isNull,
          reason: raw,
        );
      }
    });
  });

  group('PendingInviteCubit', () {
    test(
      'save stores valid normalized code and ignores invalid code',
      () async {
        final cubit = PendingInviteCubit();
        addTearDown(cubit.close);

        expect(cubit.state, isNull);
        expect(cubit.save('invalid'), isFalse);
        expect(cubit.state, isNull);

        expect(cubit.save('  ab23cd45 '), isTrue);
        expect(cubit.state, 'AB23CD45');
      },
    );

    test('handleUri stores valid join link and ignores others', () async {
      final cubit = PendingInviteCubit();
      addTearDown(cubit.close);

      expect(
        cubit.handleUri(
          Uri.parse('https://nearbae-in.firebaseapp.com/__/auth/links?oob=1'),
        ),
        isFalse,
      );
      expect(cubit.state, isNull);

      expect(
        cubit.handleUri(Uri.parse('https://nearbae-in.web.app/join/ab23cd45')),
        isTrue,
      );
      expect(cubit.state, 'AB23CD45');
    });

    test('clear resets state to null and clears storage', () async {
      final cubit = PendingInviteCubit();
      addTearDown(cubit.close);

      cubit.save('AB23CD45');
      expect(cubit.state, 'AB23CD45');

      await cubit.clear();
      expect(cubit.state, isNull);
      verify(() => storage.delete(any())).called(1);
    });

    test('hydrates valid persisted code and rejects invalid JSON', () async {
      when(() => storage.read('PendingInviteCubit'))
          .thenReturn(<String, dynamic>{'code': 'ab23cd45'});
      final valid = PendingInviteCubit();
      addTearDown(valid.close);
      expect(valid.state, 'AB23CD45');

      when(() => storage.read('PendingInviteCubit'))
          .thenReturn(<String, dynamic>{'code': 'NOT_VALID'});
      final invalid = PendingInviteCubit();
      addTearDown(invalid.close);
      expect(invalid.state, isNull);
    });
  });
}
