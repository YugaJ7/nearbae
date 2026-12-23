import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/ratings/domain/rating_prompt.dart';
import 'package:nearbae/features/ratings/domain/ratings_repository.dart';
import 'package:nearbae/features/ratings/presentation/cubit/rating_cubit.dart';
import 'package:nearbae/features/ratings/presentation/pages/rating_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../../../helpers/golden_app.dart';

class _GoldenRatingsRepo extends Mock implements RatingsRepository;

void main() {
  group('Ratings screen goldens', () {
    mobileScreenGoldenTest(
      'Rating page loaded',
      fileName: 'ratings_rating_loaded',
      scenarios: {
        'loaded': () {
          final repo = _GoldenRatingsRepo();
          when(repo.listPrompts).thenAnswer(
            (_) async => Ok([
              RatingPrompt(
                id: 'prompt-1',
                orderRef: 'order-1',
                platform: DeliveryPlatform.blinkit,
                closedAt: DateTime.utc(2026, 12, 18, 12),
                expiresAt: DateTime.utc(2026, 12, 19, 12),
                targets: const [
                  RatingTarget(userId: 'u-1', firstName: 'Riya M.'),
                ],
              ),
            ]),
          );
          final cubit = RatingCubit(repo);
          unawaited(
            cubit.load('prompt-1').then((_) {
              cubit
                ..setVote('u-1', NbRatingVote.up)
                ..toggleTag('u-1', RatingTag.easyHandover);
            }),
          );
          return RatingPage(promptId: 'prompt-1', cubit: cubit);
        },
      },
    );
  });
}
