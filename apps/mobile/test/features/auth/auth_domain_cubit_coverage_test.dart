import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_form_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_send_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_link_state.dart';
import 'package:nearbae/features/auth/presentation/cubit/resend_cooldown_cubit.dart';
import 'package:nearbae/features/auth/presentation/cubit/sign_in_cubit.dart';

void main() {
  group('EmailLinkState equality & hashCode', () {
    test('unit states support equality and consistent hashCode', () {
      expect(const EmailLinkIdle(), equals(const EmailLinkIdle()));
      expect(
        const EmailLinkIdle().hashCode,
        equals(const EmailLinkIdle().hashCode),
      );
      expect(
        const EmailLinkSubmitting(),
        equals(const EmailLinkSubmitting()),
      );
      expect(
        const EmailLinkSubmitting().hashCode,
        equals(const EmailLinkSubmitting().hashCode),
      );
      expect(const EmailLinkSucceeded(), equals(const EmailLinkSucceeded()));
      expect(
        const EmailLinkSucceeded().hashCode,
        equals(const EmailLinkSucceeded().hashCode),
      );
      expect(const EmailLinkInvalid(), equals(const EmailLinkInvalid()));
      expect(
        const EmailLinkInvalid().hashCode,
        equals(const EmailLinkInvalid().hashCode),
      );
    });

    test('EmailLinkNeedsEmail supports equality and consistent hashCode', () {
      final link = Uri.parse('https://nearbae.app/link?oobCode=abc');
      final otherLink = Uri.parse('https://nearbae.app/link?oobCode=xyz');
      final a = EmailLinkNeedsEmail(link);
      final b = EmailLinkNeedsEmail(link);
      final c = EmailLinkNeedsEmail(otherLink);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });

    test('EmailLinkError supports equality and consistent hashCode', () {
      const a = EmailLinkError(NetworkFailure());
      const b = EmailLinkError(NetworkFailure());
      const c = EmailLinkError(AuthFailure(AuthFailureReason.cancelled));

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });

  group('AuthAccount and auth cubit state hashCodes', () {
    test('AuthAccount equality and hashCode', () {
      const a = AuthAccount(
        uid: 'u1',
        email: 'aditi@example.com',
        emailVerified: true,
      );
      const b = AuthAccount(
        uid: 'u1',
        email: 'aditi@example.com',
        emailVerified: true,
      );
      const c = AuthAccount(uid: 'u2', emailVerified: false);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });

    test('EmailFormState, EmailLinkSendState, and SignInState hashCode', () {
      const formA = EmailFormState(email: 'a@b.com', showError: true);
      const formB = EmailFormState(email: 'a@b.com', showError: true);
      expect(formA.hashCode, equals(formB.hashCode));

      const sendA = EmailLinkSendState(
        isSending: true,
        sentEmail: 'a@b.com',
        sentCount: 1,
      );
      const sendB = EmailLinkSendState(
        isSending: true,
        sentEmail: 'a@b.com',
        sentCount: 1,
      );
      expect(sendA.hashCode, equals(sendB.hashCode));

      const signInA = SignInState(isBusy: true, failure: NetworkFailure());
      const signInB = SignInState(isBusy: true, failure: NetworkFailure());
      expect(signInA.hashCode, equals(signInB.hashCode));
    });
  });

  group('ResendCooldownCubit edge cases', () {
    blocTest<ResendCooldownCubit, int>(
      'emits 0 immediately when cooldown duration is zero or negative',
      build: () => ResendCooldownCubit(cooldown: Duration.zero),
      act: (cubit) => cubit.start(),
      expect: () => [0],
    );
  });
}
