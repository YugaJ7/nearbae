import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';

/// Repository for creating, listing, and responding to join requests.
abstract interface class RequestsRepository {
  /// Sends a 60-second join request to [toIntentId].
  Future<Result<JoinRequest, AppFailure>> sendRequest(String toIntentId);

  /// Lists currently pending requests in [direction].
  Future<Result<List<JoinRequest>, AppFailure>> listPending(
    RequestDirection direction,
  );

  /// Fetches a single request snapshot by [requestId].
  Future<Result<JoinRequest, AppFailure>> getRequest(String requestId);

  /// Accepts [requestId] and returns the resulting group id.
  Future<Result<RequestAcceptance, AppFailure>> acceptRequest(String requestId);

  /// Declines [requestId].
  Future<Result<JoinRequest, AppFailure>> declineRequest(String requestId);

  /// Cancels an outgoing [requestId].
  Future<Result<JoinRequest, AppFailure>> cancelRequest(String requestId);
}
