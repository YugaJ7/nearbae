import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/l10n/gen/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();
  const supportEmail = 'support@nearbae.in';

  group('failureMessage', () {
    test('maps NetworkFailure to error_network', () {
      expect(
        failureMessage(
          l10n,
          const NetworkFailure(),
          supportEmail: supportEmail,
        ),
        l10n.error_network,
      );
    });

    test('maps ServerUnavailableFailure to error_server_waking', () {
      expect(
        failureMessage(
          l10n,
          const ServerUnavailableFailure(),
          supportEmail: supportEmail,
        ),
        l10n.error_server_waking,
      );
    });

    test('maps UnknownFailure to error_unknown', () {
      expect(
        failureMessage(
          l10n,
          const UnknownFailure('boom'),
          supportEmail: supportEmail,
        ),
        l10n.error_unknown,
      );
    });

    final apiCases = <String, String>{
      'UNAUTHENTICATED': l10n.error_unauthenticated,
      'EMAIL_NOT_VERIFIED': l10n.error_email_not_verified,
      'APP_CHECK_FAILED': l10n.error_app_check_failed,
      'ACCOUNT_SUSPENDED': l10n.error_account_suspended(supportEmail),
      'ACCOUNT_DELETED': l10n.error_account_deleted,
      'LEGAL_ACCEPTANCE_REQUIRED': l10n.error_legal_acceptance_required,
      'LEGAL_VERSION_OUTDATED': l10n.error_legal_version_outdated,
      'AGE_CONFIRMATION_REQUIRED': l10n.error_age_confirmation_required,
      'INVALID_UPI_ID': l10n.error_invalid_upi_id,
      'CIRCLE_CODE_INVALID': l10n.error_circle_code_invalid,
      'INVITE_ATTEMPTS_LOCKED': l10n.error_invite_attempts_locked,
      'CIRCLE_ALREADY_MEMBER': l10n.error_circle_already_member,
      'EMAIL_DOMAIN_NO_MATCH': l10n.error_email_domain_no_match,
      'LAST_ADMIN': l10n.error_last_admin,
      'NOT_CIRCLE_MEMBER': l10n.error_not_circle_member,
      'VALIDATION_FAILED': l10n.error_validation_failed,
      'THROTTLED': l10n.error_throttled,
      'UPDATE_REQUIRED': l10n.error_update_required,
      'INTENT_REQUIRED': l10n.error_intent_required,
      'INTENT_ALREADY_ACTIVE': l10n.error_intent_already_active,
      'INTENT_NOT_ACTIVE': l10n.error_intent_not_active,
      'ONBOARDING_INCOMPLETE': l10n.error_onboarding_incomplete,
    };

    for (final entry in apiCases.entries) {
      test('maps ApiFailure(${entry.key})', () {
        final message = failureMessage(
          l10n,
          ApiFailure(statusCode: 400, code: entry.key),
          supportEmail: supportEmail,
        );
        expect(message, entry.value);
        if (entry.key == 'ACCOUNT_SUSPENDED') {
          expect(message, contains(supportEmail));
        }
      });
    }

    test('maps unknown ApiFailure code to error_unknown', () {
      expect(
        failureMessage(
          l10n,
          const ApiFailure(statusCode: 500, code: 'SOMETHING_UNEXPECTED'),
          supportEmail: supportEmail,
        ),
        l10n.error_unknown,
      );
    });
  });
}
