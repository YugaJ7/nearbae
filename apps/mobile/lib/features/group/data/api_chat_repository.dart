import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/features/group/data/group_mapper.dart';
import 'package:nearbae/features/group/domain/chat_message.dart';
import 'package:nearbae/features/group/domain/chat_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// [ChatRepository] backed by the generated [api.GroupsClient].
@LazySingleton(as: ChatRepository)
final class ApiChatRepository implements ChatRepository {
  /// Creates an [ApiChatRepository].
  new(api.NearbaeApiClient apiClient) : _client = apiClient.groups;

  /// Creates an [ApiChatRepository] for unit tests.
  @visibleForTesting
  new forTesting(this._client);

  final api.GroupsClient _client;

  @override
  Future<Result<ChatMessagePage, AppFailure>> listMessages(
    String groupId, {
    String? before,
  }) => _guard(() async {
    final response = await _client.listMessages(
      groupId: api.ObjectId(groupId),
      before: before,
    );
    return response.toDomain();
  });

  @override
  Future<Result<ChatMessage, AppFailure>> sendMessage(
    String groupId, {
    required String clientMessageId,
    required String body,
  }) => _guard(() async {
    final response = await _client.sendMessage(
      groupId: api.ObjectId(groupId),
      body: api.SendMessageRequest(
        clientMessageId: clientMessageId,
        body: body,
      ),
    );
    return response.toDomain();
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
