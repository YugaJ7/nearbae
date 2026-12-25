import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/safety/data/api_safety_repository.dart';
import 'package:nearbae/features/safety/domain/blocked_user.dart';
import 'package:nearbae/features/safety/domain/report_reason.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockSafetyClient extends Mock implements api.SafetyClient;

const _id = '65a1f0c2e4b0a1b2c3d4e5f7';

void main() {
  late _MockSafetyClient client;
  late ApiSafetyRepository repo;

  setUpAll(() {
    registerFallbackValue(const api.BlockRequest(userId: api.ObjectId(_id)));
    registerFallbackValue(const api.ObjectId(_id));
    registerFallbackValue(Options());
    registerFallbackValue(
      const api.ReportRequest(
        targetUserId: api.ObjectId(_id),
        reason: api.ReportReason.spam,
      ),
    );
  });

  setUp(() {
    client = _MockSafetyClient();
    repo = ApiSafetyRepository.forTesting(client);
  });

  test('maps blocked people', () async {
    when(client.listBlocks).thenAnswer(
      (_) async => api.ListBlocksResponse200.fromJson({
        'items': [
          {
            'user': {
              'id': _id,
              'name': 'Neha',
              'avatar': {'type': 'initial', 'value': 'teal'},
              'verifiedCircleName': null,
              'ratingUp': 3,
              'ratingDown': 0,
              'ordersPooled': 2,
            },
            'createdAt': '2026-12-24T10:00:00.000Z',
          },
        ],
      }),
    );

    final result = await repo.blockedUsers();

    expect((result as Ok<List<BlockedUser>, AppFailure>).value, const [
      BlockedUser(id: _id, name: 'Neha', avatarColor: AvatarColorId.teal),
    ]);
  });

  test('sends every report reason under its contract name', () async {
    when(() => client.reportUser(body: any(named: 'body'))).thenAnswer(
      (_) async => const api.ReportCreated(
        id: api.ObjectId(_id),
        status: api.ReportStatus.open,
      ),
    );

    for (final reason in ReportReason.values) {
      await repo.report(userId: _id, reason: reason, details: 'x');
    }

    final sent = verify(
      () => client.reportUser(body: captureAny(named: 'body')),
    ).captured.cast<api.ReportRequest>();
    expect(sent.map((body) => body.reason.toJson()), [
      'harassment',
      'unsafe_behaviour',
      'no_show',
      'payment_issue',
      'fake_profile',
      'underage',
      'spam',
      'other',
    ]);
    expect(sent.first.groupId, isNull);
    expect(sent.first.alsoBlock, isFalse);
  });

  test('block and unblock map failures', () async {
    final offline = DioException.connectionError(
      requestOptions: RequestOptions(),
      reason: 'offline',
    );
    when(
      () => client.blockUser(
        body: any(named: 'body'),
        options: any(named: 'options'),
      ),
    ).thenThrow(offline);
    when(
      () => client.unblockUser(
        userId: any(named: 'userId'),
        options: any(named: 'options'),
      ),
    ).thenAnswer((_) async {});

    expect(
      await repo.block(_id),
      isA<Err<void, AppFailure>>().having(
        (e) => e.error,
        'error',
        const NetworkFailure(),
      ),
    );
    expect(await repo.unblock(_id), isA<Ok<void, AppFailure>>());
  });
}
