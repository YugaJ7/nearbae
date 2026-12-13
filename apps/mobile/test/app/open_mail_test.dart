import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_router.dart';
import 'package:nearbae/core/platform/mail_app_launcher.dart';
import 'package:nearbae/l10n/gen/app_localizations.dart';

Future<void> _pump(WidgetTester tester, OpenMailApp openMail) =>
    tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => openMailOrExplain(context, openMail),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('opens the mail app without a message', (tester) async {
    var calls = 0;
    await _pump(tester, () async {
      calls++;
      return true;
    });

    await tester.tap(find.text('open'));
    await tester.pump();

    expect(calls, 1);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('explains when no mail app exists', (tester) async {
    await _pump(tester, () async => false);

    await tester.tap(find.text('open'));
    await tester.pump();

    expect(
      find.text('No email app found. Open your email to find the link.'),
      findsOneWidget,
    );
  });
}
