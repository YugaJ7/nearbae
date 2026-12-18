import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/features/push_permission/presentation/cubit/push_permission_status_cubit.dart';
import 'package:nearbae/features/push_permission/presentation/pages/push_permission_page.dart';
import 'package:nearbae/l10n/gen/app_localizations.dart';
import 'package:nearbae/l10n/gen/app_localizations_en.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockStorage extends Mock implements Storage;

void main() {
  final l10n = AppLocalizationsEn();

  testWidgets('renders copy and wires Allow / Not now callbacks', (
    tester,
  ) async {
    var allowed = false;
    var deferred = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: NbTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PushPermissionPage(
          onAllow: () => allowed = true,
          onNotNow: () => deferred = true,
        ),
      ),
    );

    expect(find.text(l10n.push_permission_title), findsOneWidget);
    expect(find.text(l10n.push_permission_body), findsOneWidget);
    expect(find.text(l10n.push_permission_allow), findsOneWidget);
    expect(find.text(l10n.push_permission_not_now), findsOneWidget);

    await tester.tap(find.text(l10n.push_permission_allow));
    expect(allowed, isTrue);

    await tester.tap(find.text(l10n.push_permission_not_now));
    expect(deferred, isTrue);
  });

  group('PushPermissionStatusCubit', () {
    late Storage storage;

    setUp(() {
      storage = _MockStorage();
      when(() => storage.read(any())).thenReturn(null);
      when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
      HydratedBloc.storage = storage;
    });

    test('defaults to false and persists true on markPrompted', () {
      final cubit = PushPermissionStatusCubit();
      expect(cubit.state, isFalse);

      cubit.markPrompted();
      expect(cubit.state, isTrue);
      expect(cubit.toJson(true), <String, dynamic>{
        'push_permission_prompted': true,
      });
      expect(
        cubit.fromJson(<String, dynamic>{'push_permission_prompted': true}),
        isTrue,
      );
      expect(cubit.fromJson(<String, dynamic>{}), isFalse);
    });
  });
}
