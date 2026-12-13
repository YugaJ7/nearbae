@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void main() {
  group('NbConfirmDialog behaviour', () {
    testWidgets('show returns true when confirm is tapped', (tester) async {
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: NbTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => NbButton(
                label: 'Open',
                onPressed: () async {
                  result = await NbConfirmDialog.show(
                    context,
                    title: 'Log out?',
                    message: 'You will need to sign in again.',
                    cancelLabel: 'Cancel',
                    confirmLabel: 'Log out',
                    destructive: true,
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byType(NbConfirmDialog), findsOneWidget);
      expect(find.text('Log out?'), findsOneWidget);
      expect(find.text('You will need to sign in again.'), findsOneWidget);

      final buttons = find.descendant(
        of: find.byType(NbConfirmDialog),
        matching: find.byType(NbButton),
      );
      expect(buttons, findsNWidgets(2));
      for (final element in buttons.evaluate()) {
        expect(
          tester.getSize(find.byWidget(element.widget)).height,
          greaterThanOrEqualTo(NbSizes.minTapTarget),
        );
      }

      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();

      expect(find.byType(NbConfirmDialog), findsNothing);
      expect(result, isTrue);
    });

    testWidgets('show returns false when cancel is tapped', (tester) async {
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: NbTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => NbButton(
                label: 'Open',
                onPressed: () async {
                  result = await NbConfirmDialog.show(
                    context,
                    title: 'Leave page?',
                    message: 'Unsaved changes will be lost.',
                    cancelLabel: 'Stay',
                    confirmLabel: 'Leave',
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Stay'));
      await tester.pumpAndSettle();

      expect(find.byType(NbConfirmDialog), findsNothing);
      expect(result, isFalse);
    });
  });

  group('NbSnackBar behaviour', () {
    testWidgets('show replaces the current snack bar with tokenized styling', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: NbTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  NbButton(
                    label: 'First',
                    onPressed: () => NbSnackBar.show(context, 'First message'),
                  ),
                  NbButton(
                    label: 'Second',
                    onPressed: () => NbSnackBar.show(context, 'Second message'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('First'));
      await tester.pumpAndSettle();
      expect(find.text('First message'), findsOneWidget);

      await tester.tap(find.text('Second'));
      await tester.pumpAndSettle();
      expect(find.text('First message'), findsNothing);
      expect(find.text('Second message'), findsOneWidget);

      final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(snackBar.behavior, SnackBarBehavior.floating);
      expect(snackBar.backgroundColor, NbColors.light.bgInverse);
    });
  });

  group('NbConfirmDialog and NbSnackBar goldens', () {
    nbGoldenTest(
      'NbConfirmDialog',
      fileName: 'dialog_confirm',
      scenarios: {
        'default': () => const NbConfirmDialog(
          title: 'Leave page?',
          message: 'Unsaved changes will be lost.',
          cancelLabel: 'Stay',
          confirmLabel: 'Leave',
        ),
        'destructive': () => const NbConfirmDialog(
          title: 'Log out?',
          message: 'You will need to sign in again.',
          cancelLabel: 'Cancel',
          confirmLabel: 'Log out',
          destructive: true,
        ),
      },
    );

    nbGoldenTest(
      'NbSnackBar',
      fileName: 'molecule_snack_bar',
      scenarios: {
        'default': () => Builder(
          builder: (context) {
            final snackBar = NbSnackBar.build(
              context,
              message: 'Could not open your mail app.',
            );
            return DecoratedBox(
              decoration: BoxDecoration(
                color: snackBar.backgroundColor,
                borderRadius: NbRadius.all(NbRadius.lg),
              ),
              child: Padding(
                padding: snackBar.padding ?? EdgeInsets.zero,
                child: snackBar.content,
              ),
            );
          },
        ),
      },
    );
  });
}
