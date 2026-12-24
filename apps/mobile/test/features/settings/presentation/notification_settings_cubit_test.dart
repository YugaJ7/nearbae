import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/settings/domain/account_settings.dart';
import 'package:nearbae/features/settings/domain/settings_repository.dart';
import 'package:nearbae/features/settings/presentation/cubit/notification_settings_cubit.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository;

const _allOn = AccountSettings(
  nearbyOrders: true,
  requests: true,
  orderUpdates: true,
  messages: true,
  orderRuns: true,
  theme: 'system',
);

void main() {
  late _MockSettingsRepository repo;
  late NotificationSettingsCubit cubit;

  setUpAll(() => registerFallbackValue(_allOn));

  setUp(() async {
    repo = _MockSettingsRepository();
    when(() => repo.load()).thenAnswer((_) async => const Ok(_allOn));
    cubit = NotificationSettingsCubit(repo);
    await cubit.load();
  });

  tearDown(() => cubit.close());

  AccountSettings shown() =>
      (cubit.state as NotificationSettingsLoaded).settings;

  test('switches at once and saves the whole object', () async {
    when(() => repo.save(any())).thenAnswer((_) async => const Ok(_allOn));

    final done = cubit.setPreference(
      NotificationPreference.messages,
      isOn: false,
    );
    expect(shown().messages, isFalse);
    await done;

    verify(() => repo.save(_allOn.copyWith(messages: false))).called(1);
    expect(shown().messages, isFalse);
  });

  test(
    'quick taps save one at a time and end on the latest switches',
    () async {
      final first = Completer<Result<AccountSettings, AppFailure>>();
      final saved = <AccountSettings>[];
      when(() => repo.save(any())).thenAnswer((invocation) {
        saved.add(invocation.positionalArguments.single as AccountSettings);
        return saved.length == 1
            ? first.future
            : Future.syncValue(const Ok(_allOn));
      });

      final done = cubit.setPreference(
        NotificationPreference.requests,
        isOn: false,
      );
      unawaited(
        cubit.setPreference(NotificationPreference.messages, isOn: false),
      );
      expect(saved, hasLength(1));
      first.complete(const Ok(_allOn));
      await done;

      expect(saved, [
        _allOn.copyWith(requests: false),
        _allOn.copyWith(requests: false, messages: false),
      ]);
    },
  );

  test('a failed save goes back to the stored value and says so', () async {
    when(() => repo.save(any()))
        .thenAnswer((_) async => const Err(NetworkFailure()));

    await cubit.setPreference(NotificationPreference.requests, isOn: false);

    final state = cubit.state as NotificationSettingsLoaded;
    expect(state.settings, _allOn);
    expect(state.saveFailure, isA<NetworkFailure>());
  });

  test('maps offline and error', () async {
    when(() => repo.load())
        .thenAnswer((_) async => const Err(NetworkFailure()));
    await cubit.load();
    expect(cubit.state, const NotificationSettingsState.offline());

    when(() => repo.load())
        .thenAnswer((_) async => const Err(ServerUnavailableFailure()));
    await cubit.load();
    expect(cubit.state, isA<NotificationSettingsError>());
  });

  test('a change made during a save is sent after the screen closes', () async {
    final first = Completer<Result<AccountSettings, AppFailure>>();
    final saved = <AccountSettings>[];
    when(() => repo.save(any())).thenAnswer((invocation) {
      saved.add(invocation.positionalArguments.single as AccountSettings);
      return saved.length == 1
          ? first.future
          : Future.syncValue(const Ok(_allOn));
    });

    unawaited(
      cubit.setPreference(NotificationPreference.requests, isOn: false),
    );
    unawaited(
      cubit.setPreference(NotificationPreference.messages, isOn: false),
    );
    await cubit.close();
    first.complete(const Ok(_allOn));
    await pumpEventQueue();

    expect(saved.last, _allOn.copyWith(requests: false, messages: false));
  });

  test('after a failed save it shows what the server really stored', () async {
    final stored = _allOn.copyWith(requests: false);
    when(() => repo.save(any()))
        .thenAnswer((_) async => const Err(NetworkFailure()));
    when(() => repo.load()).thenAnswer((_) async => Ok(stored));
    final failures = <AppFailure>[];
    final sub = cubit.stream.listen((state) {
      if (state case NotificationSettingsLoaded(:final saveFailure?)) {
        failures.add(saveFailure);
      }
    });

    await cubit.setPreference(NotificationPreference.requests, isOn: false);
    await pumpEventQueue();

    expect(shown(), stored);
    expect(failures, hasLength(1));
    await sub.cancel();
  });
}
