import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/auth/presentation/pages/link_confirm_email_page.dart';
import 'package:nearbae/features/auth/presentation/pages/link_invalid_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

Widget _wrapLinkInvalidPage({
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

Widget _wrapLinkConfirmEmailPage({
  required ValueChanged<String> onSubmit,
  bool isBusy = false,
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
    home: LinkConfirmEmailPage(
      onSubmit: onSubmit,
      isBusy: isBusy,
    ),
  );
}

void main() {
  group('LinkInvalidPage', () {
    testWidgets('renders StateScreen and fires onSendNewLink on tap', (
      tester,
    ) async {
      var sendTaps = 0;

      await tester.pumpWidget(
        _wrapLinkInvalidPage(onSendNewLink: () => sendTaps++),
      );
      await tester.pumpAndSettle();

      expect(find.byType(StateScreen), findsOneWidget);
      expect(find.text('Link expired or invalid'), findsOneWidget);
      expect(
        find.text(
          'Sign-in links work once and expire after a while. '
          'Ask for a new one.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Send a new link'));
      await tester.pump();
      expect(sendTaps, 1);
    });

    testWidgets('meets primary button size and title header semantics', (
      tester,
    ) async {
      await tester.pumpWidget(_wrapLinkInvalidPage(onSendNewLink: () {}));
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(LinkInvalidPage)).l10n;

      expect(
        tester.getSize(find.byType(NbButton)).height,
        greaterThanOrEqualTo(48),
      );

      final titleSemantics = tester.getSemantics(
        find.text(l10n.auth_link_invalid_title),
      );
      expect(titleSemantics.flagsCollection.isHeader, isTrue);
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
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            _wrapLinkInvalidPage(
              onSendNewLink: () {},
              theme: entry.value,
              textScaler: const TextScaler.linear(1.3),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('LinkConfirmEmailPage', () {
    testWidgets(
      'validates email before calling onSubmit with normalized value',
      (tester) async {
      final submitted = <String>[];

      await tester.pumpWidget(
        _wrapLinkConfirmEmailPage(onSubmit: submitted.add),
      );
      await tester.pumpAndSettle();

      expect(find.text('Confirm your email'), findsOneWidget);
      expect(
        find.text(
          'This link was opened on a different device. '
          'Enter the email you used to request it.',
        ),
        findsOneWidget,
      );

      await tester.enterText(find.byType(NbInput), 'invalid');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(submitted, isEmpty);
      expect(find.text('Enter a valid email address.'), findsOneWidget);

      await tester.enterText(
        find.byType(NbInput),
        '  User@Example.COM ',
      );
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(submitted, ['user@example.com']);
    });

    testWidgets('isBusy disables submit and shows loading spinner', (
      tester,
    ) async {
      final submitted = <String>[];

      await tester.pumpWidget(
        _wrapLinkConfirmEmailPage(
          onSubmit: submitted.add,
          isBusy: true,
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(NbButton));
      await tester.pump();
      expect(submitted, isEmpty);
    });

    testWidgets('meets header and button tap target semantics', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapLinkConfirmEmailPage(onSubmit: (_) {}),
      );
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(LinkConfirmEmailPage)).l10n;

      final headerSemantics = tester.getSemantics(
        find.text(l10n.auth_link_confirm_title),
      );
      expect(headerSemantics.flagsCollection.isHeader, isTrue);

      expect(
        tester.getSize(find.byType(NbButton)).height,
        greaterThanOrEqualTo(48),
      );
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
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            _wrapLinkConfirmEmailPage(
              onSubmit: (_) {},
              theme: entry.value,
              textScaler: const TextScaler.linear(1.3),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
