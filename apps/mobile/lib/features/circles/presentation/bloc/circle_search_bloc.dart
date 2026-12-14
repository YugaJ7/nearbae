// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';

part 'circle_search_bloc.freezed.dart';

/// Events handled by [CircleSearchBloc].
@freezed
sealed class CircleSearchEvent with _$CircleSearchEvent {
  /// Loads the user's circles and an initial search near [near] (if provided).
  const factory CircleSearchEvent.started({GeoPoint? near}) =
      CircleSearchStarted;

  /// Updates the text search query (debounced and restartable).
  const factory CircleSearchEvent.queryChanged(String query) =
      CircleSearchQueryChanged;
}

/// States emitted by [CircleSearchBloc].
@freezed
sealed class CircleSearchState with _$CircleSearchState {
  /// Before any search has been triggered.
  const factory CircleSearchState.idle() = CircleSearchIdle;

  /// A search or initial load is in flight.
  const factory CircleSearchState.loading() = CircleSearchLoading;

  /// Search completed with one or more matching circles.
  const factory CircleSearchState.results({
    required List<Circle> items,
    required Set<String> myCircleIds,
  }) = CircleSearchResults;

  /// Search completed with no matching circles.
  const factory CircleSearchState.empty({required Set<String> myCircleIds}) =
      CircleSearchEmpty;

  /// Loading user circles or searching failed.
  const factory CircleSearchState.failure(AppFailure failure) =
      CircleSearchFailure;
}

EventTransformer<CircleSearchEvent> _searchTransformer(Duration duration) {
  return (events, mapper) {
    final transformed = events.transform(
      StreamTransformer<CircleSearchEvent, CircleSearchEvent>.fromBind((
        source,
      ) {
        Timer? timer;
        StreamSubscription<CircleSearchEvent>? subscription;
        late StreamController<CircleSearchEvent> controller;

        controller = StreamController<CircleSearchEvent>(
          onListen: () {
            subscription = source.listen(
              (event) {
                timer?.cancel();
                switch (event) {
                  case CircleSearchStarted():
                    if (!controller.isClosed) {
                      controller.add(event);
                    }
                  case CircleSearchQueryChanged():
                    timer = Timer(duration, () {
                      if (!controller.isClosed) {
                        controller.add(event);
                      }
                    });
                }
              },
              onError: controller.addError,
              onDone: () {
                timer?.cancel();
                unawaited(controller.close());
              },
            );
          },
          onCancel: () {
            timer?.cancel();
            return subscription?.cancel();
          },
        );

        return controller.stream;
      }),
    );
    return restartable<CircleSearchEvent>()(transformed, mapper);
  };
}

/// Searches circles and tracks which ones the signed-in user already joined.
@injectable
final class CircleSearchBloc
    extends Bloc<CircleSearchEvent, CircleSearchState> {
  /// Creates a [CircleSearchBloc].
  CircleSearchBloc(this._circlesRepository)
    : super(const CircleSearchState.idle()) {
    on<CircleSearchEvent>(
      _onEvent,
      transformer: _searchTransformer(searchDebounce),
    );
  }

  /// Debounce duration applied to [CircleSearchQueryChanged] events.
  static const Duration searchDebounce = Duration(milliseconds: 300);

  final CirclesRepository _circlesRepository;
  GeoPoint? _near;
  String? _lastQuery;
  Set<String> _myCircleIds = const <String>{};

  Future<void> _onEvent(
    CircleSearchEvent event,
    Emitter<CircleSearchState> emit,
  ) => switch (event) {
    CircleSearchStarted() => _onStarted(event, emit),
    CircleSearchQueryChanged() => _onQueryChanged(event, emit),
  };

  Future<void> _onStarted(
    CircleSearchStarted event,
    Emitter<CircleSearchState> emit,
  ) async {
    _near = event.near;
    emit(const CircleSearchState.loading());

    final mineFuture = _circlesRepository.mine();
    final searchFuture = _circlesRepository.search(
      query: _lastQuery,
      near: _near,
    );

    final mineResult = await mineFuture;
    final searchResult = await searchFuture;
    if (emit.isDone) return;

    switch (mineResult) {
      case Ok<List<MyCircle>, AppFailure>(:final value):
        _myCircleIds = {for (final item in value) item.circle.id};
      case Err<List<MyCircle>, AppFailure>(:final error):
        emit(CircleSearchState.failure(error));
        return;
    }

    _emitSearchResult(searchResult, emit);
  }

  Future<void> _onQueryChanged(
    CircleSearchQueryChanged event,
    Emitter<CircleSearchState> emit,
  ) async {
    final trimmed = event.query.trim();
    _lastQuery = trimmed.isEmpty ? null : trimmed;

    emit(const CircleSearchState.loading());
    final searchResult = await _circlesRepository.search(
      query: _lastQuery,
      near: _near,
    );
    if (emit.isDone) return;

    _emitSearchResult(searchResult, emit);
  }

  void _emitSearchResult(
    Result<List<Circle>, AppFailure> result,
    Emitter<CircleSearchState> emit,
  ) {
    switch (result) {
      case Ok<List<Circle>, AppFailure>(:final value):
        if (value.isEmpty) {
          emit(CircleSearchState.empty(myCircleIds: _myCircleIds));
        } else {
          emit(
            CircleSearchState.results(items: value, myCircleIds: _myCircleIds),
          );
        }
      case Err<List<Circle>, AppFailure>(:final error):
        emit(CircleSearchState.failure(error));
    }
  }
}
