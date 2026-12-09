import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/app/app.dart';
import 'package:nearbae/app/router/app_router.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockStorage extends Mock implements Storage;

void main() {
  late Storage storage;
  late ThemeCubit themeCubit;
  late ServerStatusCubit serverStatusCubit;

  setUp(() async {
    await getIt.reset();
    storage = _MockStorage();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.delete(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    HydratedBloc.storage = storage;

    themeCubit = ThemeCubit();
    serverStatusCubit = ServerStatusCubit();
    getIt
      ..registerSingleton<ThemeCubit>(themeCubit)
      ..registerSingleton<ServerStatusCubit>(serverStatusCubit);
  });

  tearDown(() async {
    await themeCubit.close();
    await serverStatusCubit.close();
    await getIt.reset();
    HydratedBloc.storage = null;
  });

  testWidgets('default router starts on splash', (tester) async {
    await tester.pumpWidget(const NearbaeApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('builds with light and dark themes', (tester) async {
    final router = createAppRouter(initialLocation: AppRoutes.home);
    addTearDown(router.dispose);

    await tester.pumpWidget(NearbaeApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Nearbae is getting ready'), findsOneWidget);

    themeCubit.setMode(ThemeMode.light);
    await tester.pumpAndSettle();
    final lightScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(lightScaffold.backgroundColor, NbColors.light.bgCanvas);

    themeCubit.setMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    final darkScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(darkScaffold.backgroundColor, NbColors.dark.bgCanvas);
  });

  testWidgets('does not overflow at 360x640 with 1.3x text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final router = createAppRouter(initialLocation: AppRoutes.home);
    addTearDown(router.dispose);

    await tester.pumpWidget(NearbaeApp(router: router));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the connecting banner over the app while waking', (
    tester,
  ) async {
    final router = createAppRouter(initialLocation: AppRoutes.home);
    addTearDown(router.dispose);

    await tester.pumpWidget(NearbaeApp(router: router));
    await tester.pumpAndSettle();
    expect(find.text('Connecting to Nearbae…'), findsNothing);

    serverStatusCubit.serverSlow();
    await tester.pumpAndSettle();
    final text = tester.widget<Text>(find.text('Connecting to Nearbae…'));
    expect(text, isNotNull);
    final style = DefaultTextStyle.of(
      tester.element(find.text('Connecting to Nearbae…')),
    ).style;
    expect(style.decoration, isNot(TextDecoration.underline));

    serverStatusCubit.serverHealthy();
    await tester.pumpAndSettle();
    expect(find.text('Connecting to Nearbae…'), findsNothing);
  });
}
