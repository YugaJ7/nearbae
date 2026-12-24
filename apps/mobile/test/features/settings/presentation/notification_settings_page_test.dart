import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/settings/domain/account_settings.dart';
import 'package:nearbae/features/settings/domain/settings_repository.dart';
import 'package:nearbae/features/settings/presentation/cubit/notification_settings_cubit.dart';
import 'package:nearbae/features/settings/presentation/pages/notification_settings_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository;

const _settings = AccountSettings(
  nearbyOrders: true,
  requests: true,
  orderUpdates: true,
  messages: false,
  orderRuns: true,
  theme: 'system',
);

void main() {
  late _MockSettingsRepository repo;
  late NotificationSettingsCubit cubit;

  setUpAll(() => registerFallbackValue(_settings));

  setUp(() {
    repo = _MockSettingsRepository();
    when(() => repo.load()).thenAnswer((_) async => const Ok(_settings));
    cubit = NotificationSettingsCubit(repo);
  });

  tearDown(() => cubit.close());

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: NbTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: BlocProvider<NotificationSettingsCubit>.value(
          value: cubit,
          child: const NotificationSettingsPage(),
        ),
      ),
    );
    await tester.pump();
  }

  NbToggle toggle(WidgetTester tester, NotificationPreference preference) =>
      tester.widget<NbToggle>(find.byKey(ValueKey(preference)));

  testWidgets('shows the four v1 switches and undoes a failed change', (
    tester,
  ) async {
    await cubit.load();
    await pump(tester);

    expect(find.byType(NbToggle), findsNWidgets(4));
    expect(find.text('Order runs'), findsNothing);
    expect(toggle(tester, NotificationPreference.messages).value, isFalse);

    final save = Completer<Result<AccountSettings, AppFailure>>();
    when(() => repo.save(any())).thenAnswer((_) => save.future);
    await tester.tap(
      find.byKey(const ValueKey(NotificationPreference.messages)),
    );
    await tester.pump();
    expect(toggle(tester, NotificationPreference.messages).value, isTrue);

    save.complete(const Err(NetworkFailure()));
    await tester.pumpAndSettle();
    expect(toggle(tester, NotificationPreference.messages).value, isFalse);
    expect(find.text('No internet connection.'), findsOneWidget);
  });

  testWidgets('skeleton while loading, retry when offline', (tester) async {
    await pump(tester);
    expect(find.byType(NbSkeleton), findsWidgets);

    when(() => repo.load())
        .thenAnswer((_) async => const Err(NetworkFailure()));
    unawaited(cubit.load());
    await tester.pumpAndSettle();
    when(() => repo.load()).thenAnswer((_) async => const Ok(_settings));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(NbToggle), findsNWidgets(4));
  });

  testWidgets('no overflow at 360 px and 1.3x text', (tester) async {
    await cubit.load();
    await pump(tester, size: const Size(360, 640), textScale: 1.3);
    expect(tester.takeException(), isNull);
  });
}
