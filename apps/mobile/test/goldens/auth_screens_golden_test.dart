import 'package:nearbae/features/auth/presentation/pages/check_email_page.dart';
import 'package:nearbae/features/auth/presentation/pages/email_entry_page.dart';
import 'package:nearbae/features/auth/presentation/pages/link_confirm_email_page.dart';
import 'package:nearbae/features/auth/presentation/pages/link_invalid_page.dart';
import 'package:nearbae/features/auth/presentation/pages/sign_in_page.dart';

import '../helpers/golden_app.dart';

void _noop() {}
void _noopString(String _) {}

void main() {
  keyScreenTest(
    'Sign in',
    fileName: 'sizes_sign_in',
    builder: () => const SignInPage(onGoogle: _noop, onEmail: _noop),
  );

  mobileScreenGoldenTest(
    'SignInPage',
    fileName: 'sign_in_page',
    scenarios: {
      'default': () => const SignInPage(onGoogle: _noop, onEmail: _noop),
    },
  );

  mobileScreenGoldenTest(
    'EmailEntryPage',
    fileName: 'email_entry_page',
    scenarios: {'default': () => const EmailEntryPage(onSubmit: _noopString)},
  );

  mobileScreenGoldenTest(
    'CheckEmailPage',
    fileName: 'check_email_page',
    scenarios: {
      'default': () => const CheckEmailPage(
        email: 'asha@nearbae.in',
        onOpenMail: _noop,
        onResend: _noop,
        onChangeEmail: _noop,
      ),
    },
  );

  mobileScreenGoldenTest(
    'LinkInvalidPage',
    fileName: 'link_invalid_page',
    scenarios: {'default': () => const LinkInvalidPage(onSendNewLink: _noop)},
  );

  mobileScreenGoldenTest(
    'LinkConfirmEmailPage',
    fileName: 'link_confirm_email_page',
    scenarios: {
      'default': () => const LinkConfirmEmailPage(onSubmit: _noopString),
    },
  );
}
