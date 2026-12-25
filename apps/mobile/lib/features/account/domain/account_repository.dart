import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';

/// Operations on the whole account.
abstract interface class AccountRepository {
  /// Deletes the signed-in user's account. Also `Ok` when it was already gone.
  Future<Result<void, AppFailure>> deleteAccount();
}
