import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/ratings/domain/rating_prompt.dart';
import 'package:nearbae/features/ratings/domain/ratings_repository.dart';
import 'package:nearbae/features/ratings/presentation/cubit/rating_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockRatingsRepository extends Mock implements RatingsRepository;

RatingPrompt _samplePrompt({String id = 'prompt-1'}) => RatingPrompt(
  id: id,
  orderRef: 'order-1',
  platform: DeliveryPlatform.blinkit,
  closedAt: DateTime.utc(2026, 12, 18, 12),
  expiresAt: DateTime.utc(2026, 12, 19, 12),
  targets: const [
    RatingTarget(userId: 'u-1', firstName: 'Riya'),
    RatingTarget(userId: 'u-2', firstName: 'Aman'),
  ],
);

void main() {
  late _MockRatingsRepository repo;
  late RatingCubit cubit;

  setUp(() {
    repo = _MockRatingsRepository();
    cubit = RatingCubit(repo);
  });

  tearDown(() async {
    await cubit.close();
  });

  test('load finds prompt by id and emits loaded', () async {
    when(() => repo.listPrompts()).thenAnswer(
      (_) async => Ok([_samplePrompt(id: 'other'), _samplePrompt(id: 'p-1')]),
    );

    await cubit.load('p-1');

    expect(cubit.state, isA<RatingLoaded>());
    final loaded = cubit.state as RatingLoaded;
    expect(loaded.prompt.id, 'p-1');
    expect(loaded.votes, isEmpty);
    expect(loaded.tags, isEmpty);
  });

  test('load emits expired when prompt is missing or 404', () async {
    when(() => repo.listPrompts())
        .thenAnswer((_) async => Ok([_samplePrompt(id: 'other')]));

    await cubit.load('p-1');
    expect(cubit.state, const RatingState.expired());

    when(() => repo.listPrompts()).thenAnswer(
      (_) async => const Err(ApiFailure(statusCode: 404, code: 'NOT_FOUND')),
    );

    await cubit.load('p-1');
    expect(cubit.state, const RatingState.expired());
  });

  test('load emits failure on non-404 error', () async {
    when(() => repo.listPrompts())
        .thenAnswer((_) async => const Err(NetworkFailure()));

    await cubit.load('p-1');
    expect(cubit.state, const RatingState.failure(NetworkFailure()));
  });

  test(
    'tags are only allowed when thumbs up and cleared on thumbs down',
    () async {
      when(() => repo.listPrompts())
          .thenAnswer((_) async => Ok([_samplePrompt()]));
      await cubit.load('prompt-1');

      // Before voting, toggleTag does nothing.
      cubit.toggleTag('u-1', RatingTag.friendly);
      expect((cubit.state as RatingLoaded).tags, isEmpty);

      // Vote up -> toggleTag adds and removes.
      cubit
        ..setVote('u-1', NbRatingVote.up)
        ..toggleTag('u-1', RatingTag.friendly)
        ..toggleTag('u-1', RatingTag.paidOnTime);
      expect((cubit.state as RatingLoaded).tags['u-1'], {
        RatingTag.friendly,
        RatingTag.paidOnTime,
      });

      cubit.toggleTag('u-1', RatingTag.friendly);
      expect((cubit.state as RatingLoaded).tags['u-1'], {RatingTag.paidOnTime});

      // Vote down -> clears tags for u-1.
      cubit.setVote('u-1', NbRatingVote.down);
      expect((cubit.state as RatingLoaded).tags['u-1'], isNull);

      // toggleTag while voted down does nothing.
      cubit.toggleTag('u-1', RatingTag.easyHandover);
      expect((cubit.state as RatingLoaded).tags, isEmpty);
    },
  );

  test('submit is droppable and emits submitted on success', () async {
    when(() => repo.listPrompts())
        .thenAnswer((_) async => Ok([_samplePrompt()]));
    final completer = Completer<Result<void, AppFailure>>();
    when(
      () => repo.submitRatings(
        promptId: 'prompt-1',
        ratings: any(named: 'ratings'),
      ),
    ).thenAnswer((_) => completer.future);

    await cubit.load('prompt-1');
    // Cannot submit without any votes.
    await cubit.submit();
    verifyNever(
      () => repo.submitRatings(
        promptId: any(named: 'promptId'),
        ratings: any(named: 'ratings'),
      ),
    );

    cubit
      ..setVote('u-1', NbRatingVote.up)
      ..toggleTag('u-1', RatingTag.paidOnTime);

    final f1 = cubit.submit();
    final f2 = cubit.submit();
    expect((cubit.state as RatingLoaded).isSubmitting, isTrue);

    completer.complete(const Ok(null));
    await Future.wait([f1, f2]);

    verify(
      () => repo.submitRatings(
        promptId: 'prompt-1',
        ratings: [
          const MemberRatingInput(
            toUserId: 'u-1',
            positive: true,
            tags: [RatingTag.paidOnTime],
          ),
        ],
      ),
    ).called(1);
    expect(cubit.state, const RatingState.submitted());
  });

  test(
    'submit maps 404 to expired and other errors to actionFailure',
    () async {
      when(() => repo.listPrompts())
          .thenAnswer((_) async => Ok([_samplePrompt()]));
      await cubit.load('prompt-1');
      cubit.setVote('u-1', NbRatingVote.down);

      when(
        () => repo.submitRatings(
          promptId: 'prompt-1',
          ratings: any(named: 'ratings'),
        ),
      ).thenAnswer((_) async => const Err(NetworkFailure()));

      await cubit.submit();
      final afterNetErr = cubit.state as RatingLoaded;
      expect(afterNetErr.isSubmitting, isFalse);
      expect(afterNetErr.actionFailure, const NetworkFailure());

      when(
        () => repo.submitRatings(
          promptId: 'prompt-1',
          ratings: any(named: 'ratings'),
        ),
      ).thenAnswer(
        (_) async => const Err(ApiFailure(statusCode: 404, code: 'NOT_FOUND')),
      );

      await cubit.submit();
      expect(cubit.state, const RatingState.expired());
    },
  );

  test('skip emits skipped or expired on 404', () async {
    when(() => repo.listPrompts())
        .thenAnswer((_) async => Ok([_samplePrompt()]));
    when(() => repo.skipPrompt('prompt-1'))
        .thenAnswer((_) async => const Ok(null));

    await cubit.load('prompt-1');
    await cubit.skip();
    expect(cubit.state, const RatingState.skipped());

    await cubit.load('prompt-1');
    when(() => repo.skipPrompt('prompt-1')).thenAnswer(
      (_) async => const Err(ApiFailure(statusCode: 404, code: 'NOT_FOUND')),
    );
    await cubit.skip();
    expect(cubit.state, const RatingState.expired());
  });
}
