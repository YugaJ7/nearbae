import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/app/app.dart';
import 'package:nearbae/app/router/app_router.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';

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

  testWidgets('NearbaeApp smoke test', (tester) async {
    final router = createAppRouter(initialLocation: AppRoutes.home);
    addTearDown(router.dispose);

    await tester.pumpWidget(NearbaeApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Nearbae is getting ready'), findsOneWidget);
  });
}
