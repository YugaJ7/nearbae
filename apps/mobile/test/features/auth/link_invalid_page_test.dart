import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/auth/presentation/pages/link_invalid_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

Widget _wrapPage({
  required VoidCallback onSendNewLink,
  ThemeData? theme,
  TextScaler? textScaler,
}) {
  return MaterialApp(
    theme: theme ?? NbTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: true,
        textScaler: textScaler,
      ),
      child: child!,
    ),
    home: LinkInvalidPage(onSendNewLink: onSendNewLink),
  );
}

void main() {
  testWidgets('primary button uses ScreenScaffold bottom margin', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrapPage(onSendNewLink: () {}));
    await tester.pumpAndSettle();

    final scaffold = tester.widget<ScreenScaffold>(find.byType(ScreenScaffold));
    expect(scaffold.bottomActions, isA<NbButton>());

    final stateScreen = tester.widget<StateScreen>(find.byType(StateScreen));
    expect(stateScreen.primaryLabel, isNull);

    final buttonBottom = tester.getBottomRight(find.byType(NbButton)).dy;
    final screenBottom = tester.getBottomRight(find.byType(LinkInvalidPage)).dy;
    expect(screenBottom - buttonBottom, NbSpacing.lg);
  });

  testWidgets('calls onSendNewLink when tapped in light and dark themes', (
    tester,
  ) async {
    for (final theme in [NbTheme.light(), NbTheme.dark()]) {
      var taps = 0;
      await tester.pumpWidget(
        _wrapPage(onSendNewLink: () => taps++, theme: theme),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Send a new link'));
      await tester.pump();
      expect(taps, 1);
      expect(tester.takeException(), isNull);
    }
  });
}
