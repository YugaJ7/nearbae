import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/auth/presentation/pages/check_email_page.dart';
import 'package:nearbae/features/auth/presentation/pages/email_entry_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

Widget _wrapEmailEntryPage({
  required ValueChanged<String> onSubmit,
  String? initialEmail,
  bool isSending = false,
  String? errorText,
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
    home: EmailEntryPage(
      onSubmit: onSubmit,
      initialEmail: initialEmail,
      isSending: isSending,
      errorText: errorText,
    ),
  );
}

Widget _wrapCheckEmailPage({
  required String email,
  required VoidCallback onOpenMail,
  required VoidCallback onResend,
  required VoidCallback onChangeEmail,
  bool noMailApp = false,
  bool resentNotice = false,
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
    home: CheckEmailPage(
      email: email,
      onOpenMail: onOpenMail,
      onResend: onResend,
      onChangeEmail: onChangeEmail,
      noMailApp: noMailApp,
      resentNotice: resentNotice,
    ),
  );
}

void main() {
  group('EmailEntryPage', () {
    testWidgets('shows validation error on invalid submit and never submits', (
      tester,
    ) async {
      final submitted = <String>[];

      await tester.pumpWidget(
        _wrapEmailEntryPage(onSubmit: submitted.add),
      );
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address.'), findsNothing);

      await tester.enterText(find.byType(NbInput), 'bad-email');
      await tester.tap(find.text('Send sign-in link'));
      await tester.pumpAndSettle();

      expect(submitted, isEmpty);
      expect(find.text('Enter a valid email address.'), findsOneWidget);
    });

    testWidgets('submits trimmed lowercased valid email via button and done', (
      tester,
    ) async {
      final submitted = <String>[];

      await tester.pumpWidget(
        _wrapEmailEntryPage(onSubmit: submitted.add),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(NbInput), '  Asha@Nearbae.IN  ');
      await tester.tap(find.text('Send sign-in link'));
      await tester.pumpAndSettle();

      expect(submitted, ['asha@nearbae.in']);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(submitted, ['asha@nearbae.in', 'asha@nearbae.in']);
    });

    testWidgets('prefills initialEmail, disables while sending, shows error', (
      tester,
    ) async {
      final submitted = <String>[];

      await tester.pumpWidget(
        _wrapEmailEntryPage(
          onSubmit: submitted.add,
          initialEmail: 'asha@nearbae.in',
          isSending: true,
          errorText: 'Server error',
        ),
      );
      await tester.pump();

      expect(find.text('asha@nearbae.in'), findsOneWidget);
      expect(find.text('Server error'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.byType(NbButton));
      await tester.pump();
      expect(submitted, isEmpty);
    });

    testWidgets('isSending disables keyboard done action submission', (
      tester,
    ) async {
      final submitted = <String>[];

      await tester.pumpWidget(
        _wrapEmailEntryPage(
          onSubmit: submitted.add,
          initialEmail: 'asha@nearbae.in',
        ),
      );
      await tester.pumpAndSettle();

      await tester.showKeyboard(find.byType(NbInput));
      await tester.pumpWidget(
        _wrapEmailEntryPage(
          onSubmit: submitted.add,
          initialEmail: 'asha@nearbae.in',
          isSending: true,
        ),
      );
      await tester.pump();

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(submitted, isEmpty);
    });

    testWidgets('meets header, button, and back target semantics', (
      tester,
    ) async {
      await tester.pumpWidget(_wrapEmailEntryPage(onSubmit: (_) {}));
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(EmailEntryPage)).l10n;

      final headerSemantics = tester.getSemantics(
        find.text(l10n.auth_email_title),
      );
      expect(headerSemantics.flagsCollection.isHeader, isTrue);

      expect(
        tester.getSize(find.byType(NbButton)).height,
        greaterThanOrEqualTo(48),
      );

      final backFinder = find.byType(NbIconButton);
      expect(find.bySemanticsLabel(l10n.common_back), findsOneWidget);
      final backSize = tester.getSize(backFinder);
      expect(backSize.width, greaterThanOrEqualTo(48));
      expect(backSize.height, greaterThanOrEqualTo(48));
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
            _wrapEmailEntryPage(
              onSubmit: (_) {},
              errorText: 'Enter a valid email address.',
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

  group('CheckEmailPage', () {
    testWidgets('fires open mail, change email, and enforces resend cooldown', (
      tester,
    ) async {
      var openMailTaps = 0;
      var resendTaps = 0;
      var changeEmailTaps = 0;

      await tester.pumpWidget(
        _wrapCheckEmailPage(
          email: 'asha@nearbae.in',
          onOpenMail: () => openMailTaps++,
          onResend: () => resendTaps++,
          onChangeEmail: () => changeEmailTaps++,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Check your email'), findsOneWidget);
      expect(
        find.text(
          'We sent a sign-in link to asha@nearbae.in. '
          'Open it on this phone to continue.',
        ),
        findsOneWidget,
      );
      expect(find.text('Resend in 30 s'), findsOneWidget);

      await tester.tap(find.text('Open mail app'));
      await tester.pump();
      expect(openMailTaps, 1);

      await tester.tap(find.text('Use a different email'));
      await tester.pump();
      expect(changeEmailTaps, 1);

      // Resend is disabled during cooldown.
      await tester.tap(find.text('Resend in 30 s'));
      await tester.pump();
      expect(resendTaps, 0);

      // Advance 30 seconds in 1-second steps (fake time via testWidgets).
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(seconds: 1));
      }

      expect(find.text('Resend link'), findsOneWidget);
      await tester.tap(find.text('Resend link'));
      await tester.pump();

      expect(resendTaps, 1);
      // Cooldown re-arms after resend.
      expect(find.text('Resend in 30 s'), findsOneWidget);
    });

    testWidgets('shows noMailApp message and resentNotice toast', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapCheckEmailPage(
          email: 'asha@nearbae.in',
          onOpenMail: () {},
          onResend: () {},
          onChangeEmail: () {},
          noMailApp: true,
          resentNotice: true,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('No email app found. Open your email to find the link.'),
        findsOneWidget,
      );
      expect(find.byType(NbToast), findsOneWidget);
      expect(find.text('New link sent.'), findsOneWidget);

      final l10n = tester.element(find.byType(CheckEmailPage)).l10n;
      final noMailSemantics = tester.getSemantics(
        find.text(l10n.auth_check_no_mail_app),
      );
      expect(noMailSemantics.flagsCollection.isLiveRegion, isTrue);
    });

    testWidgets(
      'meets header, button size, and live cooldown countdown semantics',
      (tester) async {
        var resendTaps = 0;

        await tester.pumpWidget(
          _wrapCheckEmailPage(
            email: 'asha@nearbae.in',
            onOpenMail: () {},
            onResend: () => resendTaps++,
            onChangeEmail: () {},
          ),
        );
        await tester.pumpAndSettle();

        final l10n = tester.element(find.byType(CheckEmailPage)).l10n;

        final headerSemantics = tester.getSemantics(
          find.text(l10n.auth_check_title),
        );
        expect(headerSemantics.flagsCollection.isHeader, isTrue);

        expect(
          tester
              .getSize(
                find.widgetWithText(NbButton, l10n.auth_check_open_mail),
              )
              .height,
          greaterThanOrEqualTo(48),
        );

        expect(find.text(l10n.auth_check_resend_in(30)), findsOneWidget);
        await tester.tap(find.text(l10n.auth_check_resend_in(30)));
        await tester.pump();
        expect(resendTaps, 0);

        await tester.pump(const Duration(seconds: 1));
        expect(find.text(l10n.auth_check_resend_in(29)), findsOneWidget);
      },
    );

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
            _wrapCheckEmailPage(
              email: 'asha@nearbae.in',
              onOpenMail: () {},
              onResend: () {},
              onChangeEmail: () {},
              noMailApp: true,
              resentNotice: true,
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
