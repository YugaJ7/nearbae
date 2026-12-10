import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/legal/domain/legal_document.dart';
import 'package:nearbae/features/legal/presentation/pages/legal_acceptance_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

Widget _wrapAcceptancePage({
  required VoidCallback onAccepted,
  required ValueChanged<LegalDocument> onOpenDocument,
  bool isUpdate = false,
  ThemeData? theme,
}) {
  return MaterialApp(
    theme: theme ?? NbTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child!,
    ),
    home: LegalAcceptancePage(
      onAccepted: onAccepted,
      onOpenDocument: onOpenDocument,
      isUpdate: isUpdate,
    ),
  );
}

void main() {
  testWidgets(
    'continue button is disabled until both boxes are checked, then calls '
    'onAccepted once',
    (tester) async {
      var acceptCount = 0;

      await tester.pumpWidget(
        _wrapAcceptancePage(
          onAccepted: () => acceptCount++,
          onOpenDocument: (_) {},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Before you start'), findsOneWidget);

      await tester.tap(find.text('Agree and continue'));
      await tester.pump();
      expect(acceptCount, 0);

      await tester.tap(find.text('I’m 18 years or older'));
      await tester.pump();

      await tester.tap(find.text('Agree and continue'));
      await tester.pump();
      expect(acceptCount, 0);

      await tester.tap(find.byType(NbCheckbox).last);
      await tester.pump();

      await tester.tap(find.text('Agree and continue'));
      await tester.pump();
      expect(acceptCount, 1);
    },
  );

  testWidgets(
    'tapping Terms and Privacy Policy links opens documents without toggling '
    'checkbox',
    (tester) async {
      final opened = <LegalDocument>[];

      await tester.pumpWidget(
        _wrapAcceptancePage(
          onAccepted: () {},
          onOpenDocument: opened.add,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Terms'));
      await tester.pump();
      await tester.tap(find.text('Privacy Policy'));
      await tester.pump();

      expect(opened, [LegalDocument.terms, LegalDocument.privacy]);

      final termsCheckbox = tester.widget<NbCheckbox>(
        find.byType(NbCheckbox).last,
      );
      expect(termsCheckbox.value, isFalse);
    },
  );

  testWidgets('isUpdate shows updated-terms copy', (tester) async {
    await tester.pumpWidget(
      _wrapAcceptancePage(
        onAccepted: () {},
        onOpenDocument: (_) {},
        isUpdate: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('We’ve updated our terms'), findsOneWidget);
  });

  for (final entry in <String, ThemeData>{
    'light': NbTheme.light(),
    'dark': NbTheme.dark(),
  }.entries) {
    testWidgets(
      'does not overflow at 360x640 with 1.3x text scale (${entry.key})',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.pumpWidget(
          _wrapAcceptancePage(
            onAccepted: () {},
            onOpenDocument: (_) {},
            theme: entry.value,
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );
  }
}
