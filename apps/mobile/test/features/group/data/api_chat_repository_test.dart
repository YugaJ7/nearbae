import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/group/data/api_chat_repository.dart';
import 'package:nearbae/features/group/domain/chat_message.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockGroupsClient extends Mock implements api.GroupsClient;

void main() {
  late _MockGroupsClient client;
  late ApiChatRepository repo;

  setUpAll(() {
    registerFallbackValue(const api.ObjectId('fallback'));
    registerFallbackValue(
      const api.SendMessageRequest(clientMessageId: 'c1', body: 'hi'),
    );
  });

  setUp(() {
    client = _MockGroupsClient();
    repo = ApiChatRepository.forTesting(client);
  });

  test('listMessages maps paged messages and passes before cursor', () async {
    final createdAt = DateTime.utc(2026, 12, 18, 12);
    when(
      () => client.listMessages(
        groupId: const api.ObjectId('grp-1'),
        before: 'cur-1',
      ),
    ).thenAnswer(
      (_) async => api.MessagePage(
        items: [
          api.Message(
            id: const api.ObjectId('m1'),
            groupId: const api.ObjectId('grp-1'),
            senderId: const api.ObjectId('u1'),
            clientMessageId: 'cm-1',
            type: api.MessageType.text,
            body: 'At the gate',
            createdAt: createdAt,
          ),
        ],
        nextBefore: const api.Cursor('cur-2'),
      ),
    );

    final result = await repo.listMessages('grp-1', before: 'cur-1');
    expect(result, isA<Ok<ChatMessagePage, AppFailure>>());
    final page = (result as Ok<ChatMessagePage, AppFailure>).value;
    expect(page.nextBefore, 'cur-2');
    expect(page.items.single.body, 'At the gate');
  });

  test('sendMessage passes SendMessageRequest and maps Message', () async {
    final createdAt = DateTime.utc(2026, 12, 18, 12, 1);
    when(
      () => client.sendMessage(
        groupId: const api.ObjectId('grp-1'),
        body: any(named: 'body'),
      ),
    ).thenAnswer(
      (_) async => api.Message(
        id: const api.ObjectId('m2'),
        groupId: const api.ObjectId('grp-1'),
        senderId: const api.ObjectId('u1'),
        clientMessageId: 'cm-2',
        type: api.MessageType.text,
        body: 'Coming',
        createdAt: createdAt,
      ),
    );

    final result = await repo.sendMessage(
      'grp-1',
      clientMessageId: 'cm-2',
      body: 'Coming',
    );
    expect(result, isA<Ok<ChatMessage, AppFailure>>());
    expect((result as Ok<ChatMessage, AppFailure>).value.id, 'm2');
    verify(
      () => client.sendMessage(
        groupId: const api.ObjectId('grp-1'),
        body: const api.SendMessageRequest(
          clientMessageId: 'cm-2',
          body: 'Coming',
        ),
      ),
    ).called(1);
  });

  test('maps DioException and FormatException to AppFailure', () async {
    when(() => client.listMessages(groupId: const api.ObjectId('grp-1')))
        .thenThrow(
          DioException(
            requestOptions: RequestOptions(path: '/v1/groups/grp-1/messages'),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: RequestOptions(path: '/v1/groups/grp-1/messages'),
              statusCode: 429,
              data: {
                'error': {'code': 'RATE_LIMITED'},
              },
            ),
          ),
        );

    final apiErr = await repo.listMessages('grp-1');
    expect(
      (apiErr as Err<ChatMessagePage, AppFailure>).error,
      const ApiFailure(statusCode: 429, code: 'RATE_LIMITED'),
    );

    when(
      () => client.sendMessage(
        groupId: const api.ObjectId('grp-1'),
        body: any(named: 'body'),
      ),
    ).thenThrow(const FormatException('invalid'));

    final fmtErr = await repo.sendMessage(
      'grp-1',
      clientMessageId: 'cm-3',
      body: 'Hi',
    );
    expect(
      (fmtErr as Err<ChatMessage, AppFailure>).error,
      isA<UnknownFailure>(),
    );
  });
}
