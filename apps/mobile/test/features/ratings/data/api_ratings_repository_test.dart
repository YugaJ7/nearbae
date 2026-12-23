import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/ratings/data/api_ratings_repository.dart';
import 'package:nearbae/features/ratings/data/ratings_mapper.dart';
import 'package:nearbae/features/ratings/domain/rating_prompt.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockMeClient extends Mock implements api.MeClient;

void main() {
  late _MockMeClient client;
  late ApiRatingsRepository repo;

  setUpAll(() {
    registerFallbackValue(const api.ObjectId('prompt-1'));
    registerFallbackValue(const api.RatingsRequest(ratings: []));
  });

  setUp(() {
    client = _MockMeClient();
    repo = ApiRatingsRepository.forTesting(client);
  });

  group('ratings_mapper', () {
    test('maps RatingPrompt and targets to domain', () {
      final apiPrompt = api.RatingPrompt(
        id: const api.ObjectId('prompt-1'),
        orderRef: 'order-1',
        platform: api.Platform.blinkit,
        closedAt: DateTime.utc(2026, 12, 18, 12),
        expiresAt: DateTime.utc(2026, 12, 19, 12),
        targets: [
          const api.RatingPromptTarget(
            userId: api.ObjectId('u-1'),
            firstName: 'Riya',
            avatar: api.Avatar(type: api.AvatarType.initial, value: 'teal'),
          ),
        ],
      );

      final domain = apiPrompt.toDomain();
      expect(domain.id, 'prompt-1');
      expect(domain.orderRef, 'order-1');
      expect(domain.platform, DeliveryPlatform.blinkit);
      expect(domain.targets, hasLength(1));
      expect(domain.targets.first.userId, 'u-1');
      expect(domain.targets.first.firstName, 'Riya');
      expect(domain.targets.first.avatarColor, AvatarColorId.teal);
    });

    test('maps MemberRatingInput tags only when positive', () {
      const positive = MemberRatingInput(
        toUserId: 'u-1',
        positive: true,
        tags: [RatingTag.paidOnTime, RatingTag.friendly],
      );
      final posApi = positive.toApi();
      expect(posApi.positive, isTrue);
      expect(posApi.tags, [api.RatingTag.paidOnTime, api.RatingTag.friendly]);

      const negative = MemberRatingInput(
        toUserId: 'u-2',
        positive: false,
        tags: [RatingTag.easyHandover],
      );
      final negApi = negative.toApi();
      expect(negApi.positive, isFalse);
      expect(negApi.tags, isNull);
    });
  });

  group('ApiRatingsRepository', () {
    test('listPrompts returns mapped prompts on success', () async {
      when(() => client.listRatingPrompts()).thenAnswer(
        (_) async => api.ListRatingPromptsResponse200(
          items: [
            api.RatingPrompt(
              id: const api.ObjectId('p-1'),
              orderRef: 'ord-1',
              platform: api.Platform.zepto,
              closedAt: DateTime.utc(2026, 12, 18, 12),
              expiresAt: DateTime.utc(2026, 12, 19, 12),
              targets: [
                const api.RatingPromptTarget(
                  userId: api.ObjectId('u-1'),
                  firstName: 'Aman',
                  avatar: api.Avatar(
                    type: api.AvatarType.initial,
                    value: 'amber',
                  ),
                ),
              ],
            ),
          ],
        ),
      );

      final result = await repo.listPrompts();
      expect(result, isA<Ok<List<RatingPrompt>, AppFailure>>());
      final items = (result as Ok<List<RatingPrompt>, AppFailure>).value;
      expect(items, hasLength(1));
      expect(items.first.platform, DeliveryPlatform.zepto);
    });

    test('submitRatings forwards request and maps DioException', () async {
      when(
        () => client.submitRatings(
          promptId: any(named: 'promptId'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async {});

      final ok = await repo.submitRatings(
        promptId: 'p-1',
        ratings: const [
          MemberRatingInput(
            toUserId: 'u-1',
            positive: true,
            tags: [RatingTag.easyHandover],
          ),
        ],
      );
      expect(ok, isA<Ok<void, AppFailure>>());

      when(
        () => client.submitRatings(
          promptId: any(named: 'promptId'),
          body: any(named: 'body'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/v1/me/rating-prompts/p-1'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/v1/me/rating-prompts/p-1'),
            statusCode: 404,
            data: {
              'error': {'code': 'NOT_FOUND', 'message': 'Gone'},
            },
          ),
        ),
      );

      final err = await repo.submitRatings(
        promptId: 'p-1',
        ratings: const [MemberRatingInput(toUserId: 'u-1', positive: false)],
      );
      expect(
        err,
        const Err<void, AppFailure>(
          ApiFailure(statusCode: 404, code: 'NOT_FOUND'),
        ),
      );
    });

    test('skipPrompt calls skipRatings and maps NetworkFailure', () async {
      when(() => client.skipRatings(promptId: any(named: 'promptId')))
          .thenAnswer((_) async {});

      final ok = await repo.skipPrompt('p-1');
      expect(ok, isA<Ok<void, AppFailure>>());

      when(() => client.skipRatings(promptId: any(named: 'promptId')))
          .thenThrow(
            DioException(
              requestOptions: RequestOptions(path: '/v1/me/rating-prompts/p-1'),
              type: DioExceptionType.connectionError,
            ),
          );

      final err = await repo.skipPrompt('p-1');
      expect(err, const Err<void, AppFailure>(NetworkFailure()));
    });
  });
}
