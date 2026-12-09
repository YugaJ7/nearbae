import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/onboarding/presentation/pages/splash_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

Widget _wrapSplash({
  required VoidCallback onGetStarted,
  ThemeData? theme,
  bool disableAnimations = true,
}) {
  return MaterialApp(
    theme: theme ?? NbTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: disableAnimations,
      ),
      child: child!,
    ),
    home: SplashPage(onGetStarted: onGetStarted),
  );
}

void main() {
  testWidgets('shows app title, tagline, and Get started button', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(_wrapSplash(onGetStarted: () => tapped = true));
    await tester.pumpAndSettle();

    expect(find.text('Nearbae'), findsOneWidget);
    expect(
      find.text('Your ₹50 craving, without the ₹30 fee.'),
      findsOneWidget,
    );
    expect(find.text('Get started'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pump();
    expect(tapped, isTrue);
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

    await tester.pumpWidget(_wrapSplash(onGetStarted: () {}));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('builds cleanly in light and dark themes', (tester) async {
    await tester.pumpWidget(
      _wrapSplash(onGetStarted: () {}, theme: NbTheme.light()),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      NbColors.light.bgCanvas,
    );

    await tester.pumpWidget(
      _wrapSplash(onGetStarted: () {}, theme: NbTheme.dark()),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      NbColors.dark.bgCanvas,
    );
  });
}
