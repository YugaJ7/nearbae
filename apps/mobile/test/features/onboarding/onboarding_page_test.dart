import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

Widget _wrapOnboarding({required VoidCallback onFinished}) {
  return MaterialApp(
    theme: NbTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child!,
    ),
    home: OnboardingPage(onFinished: onFinished),
  );
}

void main() {
  testWidgets('navigates through 3 pages and completes on final CTA', (
    tester,
  ) async {
    var finished = false;
    await tester.pumpWidget(_wrapOnboarding(onFinished: () => finished = true));
    await tester.pumpAndSettle();

    expect(find.text('Skip the delivery fee.'), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(
      find.bySemanticsLabel('A receipt with an extra item added'),
      findsOneWidget,
    );

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Find someone nearby.'), findsOneWidget);
    expect(find.text('2 / 3'), findsOneWidget);
    expect(
      find.bySemanticsLabel('A map showing you and two neighbours close by'),
      findsOneWidget,
    );

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Pool orders safely.'), findsOneWidget);
    expect(find.text('3 / 3'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    expect(find.text('Continue to sign in'), findsOneWidget);
    expect(find.bySemanticsLabel('A shield with a check mark'), findsOneWidget);

    await tester.tap(find.text('Continue to sign in'));
    await tester.pump();
    expect(finished, isTrue);
  });

  testWidgets('Skip on page 1 calls onFinished', (tester) async {
    var finished = false;
    await tester.pumpWidget(_wrapOnboarding(onFinished: () => finished = true));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pump();
    expect(finished, isTrue);
  });

  testWidgets('swiping left advances page', (tester) async {
    await tester.pumpWidget(_wrapOnboarding(onFinished: () {}));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();

    expect(find.text('2 / 3'), findsOneWidget);
    expect(find.text('Find someone nearby.'), findsOneWidget);
  });

  testWidgets('system back on page 2 returns to page 1', (tester) async {
    await tester.pumpWidget(_wrapOnboarding(onFinished: () {}));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.text('Skip the delivery fee.'), findsOneWidget);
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

    await tester.pumpWidget(_wrapOnboarding(onFinished: () {}));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
