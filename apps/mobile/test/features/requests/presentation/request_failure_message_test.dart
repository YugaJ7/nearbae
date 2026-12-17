import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/requests/presentation/request_failure_message.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  test('maps every request error code to its localized ARB message', () {
    expect(
      requestFailureMessage(
        l10n,
        const ApiFailure(statusCode: 400, code: 'REQUEST_LIMIT_REACHED'),
      ),
      l10n.requests_error_limit,
    );
    expect(
      requestFailureMessage(
        l10n,
        const ApiFailure(
          statusCode: 429,
          code: 'REQUEST_RATE_LIMITED',
          details: {'retryAfterS': 125},
        ),
      ),
      l10n.requests_error_rate(3),
    );
    expect(
      requestFailureMessage(
        l10n,
        const ApiFailure(statusCode: 404, code: 'TARGET_NOT_AVAILABLE'),
      ),
      l10n.requests_error_not_available,
    );
    expect(
      requestFailureMessage(
        l10n,
        const ApiFailure(statusCode: 409, code: 'ALREADY_IN_GROUP'),
      ),
      l10n.requests_error_in_group,
    );
    expect(
      requestFailureMessage(
        l10n,
        const ApiFailure(statusCode: 409, code: 'GROUP_FULL'),
      ),
      l10n.requests_error_group_full,
    );
    expect(
      requestFailureMessage(
        l10n,
        const ApiFailure(statusCode: 409, code: 'REQUEST_EXPIRED'),
      ),
      l10n.requests_error_expired,
    );
    expect(
      requestFailureMessage(
        l10n,
        const ApiFailure(statusCode: 409, code: 'REQUEST_NOT_PENDING'),
      ),
      l10n.requests_error_expired,
    );
    expect(
      requestFailureMessage(
        l10n,
        const ApiFailure(statusCode: 409, code: 'REQUEST_ALREADY_PENDING'),
      ),
      l10n.requests_error_already_pending,
    );
    expect(
      requestFailureMessage(l10n, const NetworkFailure()),
      l10n.error_network,
    );
  });
}
