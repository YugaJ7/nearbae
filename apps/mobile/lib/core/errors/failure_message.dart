import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/l10n/l10n.dart';

/// Maps an [AppFailure] to its localized user-facing message.
///
/// Server-supplied `message` strings are never shown to users; every known
/// error code resolves to a localized string from [l10n], and unknown codes
/// fall back to [AppLocalizations.error_unknown].
String failureMessage(
  AppLocalizations l10n,
  AppFailure failure, {
  required String supportEmail,
}) {
  return switch (failure) {
    NetworkFailure() => l10n.error_network,
    ServerUnavailableFailure() => l10n.error_server_waking,
    ApiFailure(:final code) => _apiFailureMessage(
      l10n,
      code,
      supportEmail: supportEmail,
    ),
    AuthFailure(:final reason) => switch (reason) {
      AuthFailureReason.invalidLink => l10n.auth_link_invalid_title,
      AuthFailureReason.throttled => l10n.error_throttled,
      AuthFailureReason.accountDisabled => l10n.error_account_suspended(
        supportEmail,
      ),
      AuthFailureReason.cancelled ||
      AuthFailureReason.unknown => l10n.error_unknown,
    },
    UnknownFailure() => l10n.error_unknown,
  };
}

String _apiFailureMessage(
  AppLocalizations l10n,
  String code, {
  required String supportEmail,
}) {
  return switch (code) {
    'UNAUTHENTICATED' => l10n.error_unauthenticated,
    'EMAIL_NOT_VERIFIED' => l10n.error_email_not_verified,
    'APP_CHECK_FAILED' => l10n.error_app_check_failed,
    'ACCOUNT_SUSPENDED' => l10n.error_account_suspended(supportEmail),
    'ACCOUNT_DELETED' => l10n.error_account_deleted,
    'LEGAL_ACCEPTANCE_REQUIRED' => l10n.error_legal_acceptance_required,
    'LEGAL_VERSION_OUTDATED' => l10n.error_legal_version_outdated,
    'AGE_CONFIRMATION_REQUIRED' => l10n.error_age_confirmation_required,
    'INVALID_UPI_ID' => l10n.error_invalid_upi_id,
    'CIRCLE_CODE_INVALID' => l10n.error_circle_code_invalid,
    'INVITE_ATTEMPTS_LOCKED' => l10n.error_invite_attempts_locked,
    'CIRCLE_ALREADY_MEMBER' => l10n.error_circle_already_member,
    'EMAIL_DOMAIN_NO_MATCH' => l10n.error_email_domain_no_match,
    'LAST_ADMIN' => l10n.error_last_admin,
    'NOT_CIRCLE_MEMBER' => l10n.error_not_circle_member,
    'VALIDATION_FAILED' => l10n.error_validation_failed,
    'THROTTLED' => l10n.error_throttled,
    'UPDATE_REQUIRED' => l10n.error_update_required,
    'INTENT_REQUIRED' => l10n.error_intent_required,
    'INTENT_ALREADY_ACTIVE' => l10n.error_intent_already_active,
    'INTENT_NOT_ACTIVE' => l10n.error_intent_not_active,
    'ONBOARDING_INCOMPLETE' => l10n.error_onboarding_incomplete,
    _ => l10n.error_unknown,
  };
}
