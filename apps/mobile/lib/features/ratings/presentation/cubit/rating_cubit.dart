// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/ratings/domain/rating_prompt.dart';
import 'package:nearbae/features/ratings/domain/ratings_repository.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

part 'rating_cubit.freezed.dart';

/// States emitted by [RatingCubit].
@freezed
sealed class RatingState with _$RatingState {
  /// Before [RatingCubit.load] starts.
  const factory RatingState.initial() = RatingInitial;

  /// Loading the open rating prompts.
  const factory RatingState.loading() = RatingLoading;

  /// Prompt is open and ready for member votes and optional tags.
  const factory RatingState.loaded({
    required RatingPrompt prompt,
    required Map<String, NbRatingVote> votes,
    required Map<String, Set<RatingTag>> tags,
    @Default(false) bool isSubmitting,
    AppFailure? actionFailure,
  }) = RatingLoaded;

  /// Ratings were submitted successfully.
  const factory RatingState.submitted() = RatingSubmitted;

  /// Prompt was skipped successfully.
  const factory RatingState.skipped() = RatingSkipped;

  /// Prompt no longer exists (expired or already acted on).
  const factory RatingState.expired() = RatingExpired;

  /// Failed to load the rating prompt.
  const factory RatingState.failure(AppFailure failure) = RatingFailure;
}

/// Manages the post-order rating screen: loads the prompt by ID, tracks
/// per-member thumbs and positive-only tags, and performs droppable submit/skip.
@injectable
final class RatingCubit extends Cubit<RatingState> {
  /// Creates a [RatingCubit].
  RatingCubit(this._repository) : super(const RatingState.initial());

  final RatingsRepository _repository;

  /// Loads [promptId] from the open rating prompts list.
  Future<void> load(String promptId) async {
    emit(const RatingState.loading());

    final result = await _repository.listPrompts();
    if (isClosed) return;

    switch (result) {
      case Ok(:final value):
        RatingPrompt? match;
        for (final item in value) {
          if (item.id == promptId) {
            match = item;
            break;
          }
        }
        if (match == null || match.targets.isEmpty) {
          emit(const RatingState.expired());
          return;
        }
        emit(
          RatingState.loaded(prompt: match, votes: const {}, tags: const {}),
        );
      case Err(:final error):
        if (_isExpiredError(error)) {
          emit(const RatingState.expired());
        } else {
          emit(RatingState.failure(error));
        }
    }
  }

  /// Sets [vote] for [userId], clearing any selected tags when voting down.
  void setVote(String userId, NbRatingVote vote) {
    final current = state;
    if (current is! RatingLoaded || current.isSubmitting) return;

    final nextVotes = Map<String, NbRatingVote>.of(current.votes)
      ..[userId] = vote;
    final nextTags = Map<String, Set<RatingTag>>.of(current.tags);
    if (vote == NbRatingVote.down) {
      nextTags.remove(userId);
    }

    emit(
      current.copyWith(votes: nextVotes, tags: nextTags, actionFailure: null),
    );
  }

  /// Toggles [tag] for [userId] when their vote is [NbRatingVote.up].
  void toggleTag(String userId, RatingTag tag) {
    final current = state;
    if (current is! RatingLoaded || current.isSubmitting) return;
    if (current.votes[userId] != NbRatingVote.up) return;

    final currentForUser = Set<RatingTag>.of(
      current.tags[userId] ?? const <RatingTag>{},
    );
    if (!currentForUser.add(tag)) {
      currentForUser.remove(tag);
    }

    final nextTags = Map<String, Set<RatingTag>>.of(current.tags);
    if (currentForUser.isEmpty) {
      nextTags.remove(userId);
    } else {
      nextTags[userId] = currentForUser;
    }

    emit(current.copyWith(tags: nextTags, actionFailure: null));
  }

  /// Submits all selected member ratings (droppable while submitting).
  Future<void> submit() async {
    final current = state;
    if (current is! RatingLoaded ||
        current.isSubmitting ||
        current.votes.isEmpty) {
      return;
    }

    emit(current.copyWith(isSubmitting: true, actionFailure: null));

    final ratings = <MemberRatingInput>[
      for (final entry in current.votes.entries)
        MemberRatingInput(
          toUserId: entry.key,
          positive: entry.value == NbRatingVote.up,
          tags: entry.value == NbRatingVote.up
              ? (current.tags[entry.key]?.toList() ?? const [])
              : const [],
        ),
    ];

    final result = await _repository.submitRatings(
      promptId: current.prompt.id,
      ratings: ratings,
    );
    if (isClosed) return;

    switch (result) {
      case Ok():
        emit(const RatingState.submitted());
      case Err(:final error):
        if (_isExpiredError(error)) {
          emit(const RatingState.expired());
        } else if (state case final RatingLoaded latest) {
          emit(latest.copyWith(isSubmitting: false, actionFailure: error));
        }
    }
  }

  /// Skips and deletes the open rating prompt (droppable while submitting).
  Future<void> skip() async {
    final current = state;
    if (current is! RatingLoaded || current.isSubmitting) return;

    emit(current.copyWith(isSubmitting: true, actionFailure: null));

    final result = await _repository.skipPrompt(current.prompt.id);
    if (isClosed) return;

    switch (result) {
      case Ok():
        emit(const RatingState.skipped());
      case Err(:final error):
        if (_isExpiredError(error)) {
          emit(const RatingState.expired());
        } else if (state case final RatingLoaded latest) {
          emit(latest.copyWith(isSubmitting: false, actionFailure: error));
        }
    }
  }

  static bool _isExpiredError(AppFailure failure) =>
      failure is ApiFailure &&
      (failure.statusCode == 404 ||
          failure.code == 'NOT_FOUND' ||
          failure.code == 'RATING_NOT_ALLOWED');
}
