import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/auth/presentation/pages/sign_in_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

Widget _wrapSignInPage({
  required VoidCallback onGoogle,
  required VoidCallback onEmail,
  bool isBusy = false,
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
    home: SignInPage(
      onGoogle: onGoogle,
      onEmail: onEmail,
      isBusy: isBusy,
      errorText: errorText,
    ),
  );
}

void main() {
  group('SignInPage', () {
    testWidgets('renders logo, copy, buttons, and fires callbacks on tap', (
      tester,
    ) async {
      var googleTaps = 0;
      var emailTaps = 0;

      await tester.pumpWidget(
        _wrapSignInPage(
          onGoogle: () => googleTaps++,
          onEmail: () => emailTaps++,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NbLogo), findsOneWidget);
      expect(find.text('Sign in to Nearbae'), findsOneWidget);
      expect(
        find.text(
          'Use your Google account or get a sign-in link by email. '
          'No password needed.',
        ),
        findsOneWidget,
      );
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Continue with email'), findsOneWidget);
      expect(
        find.text('Nearbae is only for people aged 18 or older.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Continue with Google'));
      await tester.pump();
      await tester.tap(find.text('Continue with email'));
      await tester.pump();

      expect(googleTaps, 1);
      expect(emailTaps, 1);
    });

    testWidgets('isBusy disables buttons and shows live-region status', (
      tester,
    ) async {
      var googleTaps = 0;
      var emailTaps = 0;

      await tester.pumpWidget(
        _wrapSignInPage(
          onGoogle: () => googleTaps++,
          onEmail: () => emailTaps++,
          isBusy: true,
        ),
      );
      await tester.pump();

      expect(find.text('Signing you in…'), findsOneWidget);
      final semantics = tester.getSemantics(find.text('Signing you in…'));
      expect(semantics.flagsCollection.isLiveRegion, isTrue);

      await tester.tap(find.text('Continue with Google'));
      await tester.pump();
      await tester.tap(find.text('Continue with email'));
      await tester.pump();

      expect(googleTaps, 0);
      expect(emailTaps, 0);
    });

    testWidgets('displays errorText when provided', (tester) async {
      await tester.pumpWidget(
        _wrapSignInPage(
          onGoogle: () {},
          onEmail: () {},
          errorText: 'Couldn’t sign in with Google. Please try again.',
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Couldn’t sign in with Google. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('meets tap target and header semantics', (tester) async {
      await tester.pumpWidget(
        _wrapSignInPage(onGoogle: () {}, onEmail: () {}),
      );
      await tester.pumpAndSettle();

      final headerSemantics = tester.getSemantics(
        find.text('Sign in to Nearbae'),
      );
      expect(headerSemantics.flagsCollection.isHeader, isTrue);

      expect(
        tester.getSize(find.byType(NbGoogleButton)).height,
        greaterThanOrEqualTo(48),
      );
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
            _wrapSignInPage(
              onGoogle: () {},
              onEmail: () {},
              errorText: 'Couldn’t sign in with Google. Please try again.',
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
