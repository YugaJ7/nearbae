import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/features/orders/data/orders_mapper.dart';
import 'package:nearbae/features/orders/domain/order_history_entry.dart';
import 'package:nearbae/features/orders/domain/orders_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// [OrdersRepository] backed by the generated [api.MeClient].
@LazySingleton(as: OrdersRepository)
final class ApiOrdersRepository implements OrdersRepository {
  /// Creates an [ApiOrdersRepository].
  new(api.NearbaeApiClient apiClient) : _client = apiClient.me;

  /// Creates an [ApiOrdersRepository] for unit tests.
  @visibleForTesting
  new forTesting(this._client);

  final api.MeClient _client;

  @override
  Future<Result<OrderHistoryPageData, AppFailure>> listOrders({
    String? before,
    int? limit,
  }) => _guard(() async {
    final page = await _client.listMyOrders(before: before, limit: limit);
    return page.toDomain();
  });

  Future<Result<T, AppFailure>> _guard<T>(Future<T> Function() run) async {
    try {
      return Ok(await run());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    } on FormatException catch (e) {
      return Err(UnknownFailure(e));
    }
  }
}
