import 'dart:math' as math;

import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';

/// Maps a request-flow [AppFailure] to its localized user-facing message.
///
/// Handles request-specific API error codes and delegates all other failures
/// to [failureMessage].
String requestFailureMessage(
  AppLocalizations l10n,
  AppFailure failure, {
  String supportEmail = AppContact.supportEmail,
}) {
  if (failure case ApiFailure(:final code, :final details)) {
    switch (code) {
      case 'REQUEST_LIMIT_REACHED':
        return l10n.requests_error_limit;
      case 'REQUEST_RATE_LIMITED':
        final retryAfterS = details['retryAfterS'];
        final seconds = retryAfterS is num ? retryAfterS.toDouble() : 60.0;
        final minutes = math.max(1, (seconds / 60).ceil());
        return l10n.requests_error_rate(minutes);
      case 'TARGET_NOT_AVAILABLE':
        return l10n.requests_error_not_available;
      case 'ALREADY_IN_GROUP':
        return l10n.requests_error_in_group;
      case 'GROUP_FULL':
        return l10n.requests_error_group_full;
      case 'REQUEST_EXPIRED':
      case 'REQUEST_NOT_PENDING':
        return l10n.requests_error_expired;
      case 'REQUEST_ALREADY_PENDING':
        return l10n.requests_error_already_pending;
    }
  }
  return failureMessage(l10n, failure, supportEmail: supportEmail);
}
