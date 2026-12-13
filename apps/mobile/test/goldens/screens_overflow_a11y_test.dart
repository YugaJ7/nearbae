import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/features/auth/presentation/pages/check_email_page.dart';
import 'package:nearbae/features/auth/presentation/pages/email_entry_page.dart';
import 'package:nearbae/features/auth/presentation/pages/link_confirm_email_page.dart';
import 'package:nearbae/features/auth/presentation/pages/link_invalid_page.dart';
import 'package:nearbae/features/auth/presentation/pages/sign_in_page.dart';
import 'package:nearbae/features/legal/domain/legal_document.dart';
import 'package:nearbae/features/legal/presentation/pages/legal_acceptance_page.dart';
import 'package:nearbae/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:nearbae/features/onboarding/presentation/pages/splash_page.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/profile/presentation/pages/profile_setup_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden_app.dart';

void _noop() {}
void _noopString(String _) {}
void _noopDoc(LegalDocument _) {}
void _noopDraft(ProfileDraft _) {}

void main() {
  final pages = <(String, Widget Function(), bool)>[
    (
      'SignInPage',
      () => const SignInPage(onGoogle: _noop, onEmail: _noop),
      true,
    ),
    (
      'EmailEntryPage',
      () => const EmailEntryPage(onSubmit: _noopString),
      true,
    ),
    (
      'CheckEmailPage',
      () => const CheckEmailPage(
        email: 'asha@nearbae.in',
        onOpenMail: _noop,
        onResend: _noop,
        onChangeEmail: _noop,
      ),
      true,
    ),
    (
      'LinkInvalidPage',
      () => const LinkInvalidPage(onSendNewLink: _noop),
      true,
    ),
    (
      'LinkConfirmEmailPage',
      () => const LinkConfirmEmailPage(onSubmit: _noopString),
      true,
    ),
    (
      'LegalAcceptancePage',
      () => const LegalAcceptancePage(
        onAccepted: _noop,
        onOpenDocument: _noopDoc,
      ),
      true,
    ),
    (
      'ProfileSetupPage',
      () => const ProfileSetupPage(onSubmit: _noopDraft),
      true,
    ),
    (
      'SplashPage',
      () => const SplashPage(onGetStarted: _noop),
      false,
    ),
    (
      'OnboardingPage',
      () => const OnboardingPage(onFinished: _noop),
      true,
    ),
  ];

  group('Phase 2 pages overflow at 360x640 with 1.3x text scale', () {
    for (final (name, builder, settle) in pages) {
      for (final (themeName, theme) in [
        ('light', NbTheme.light()),
        ('dark', NbTheme.dark()),
      ]) {
        testWidgets('$name ($themeName)', (tester) async {
          tester.view.physicalSize = const Size(360, 640);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            GoldenScreenApp(
              theme: theme,
              textScaler: const TextScaler.linear(1.3),
              child: builder(),
            ),
          );
          if (settle) {
            await tester.pumpAndSettle();
          } else {
            await tester.pump();
          }

          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
