import 'package:meta/meta.dart';

/// Outcome of a repository call (SPEC §8.4): [Ok] or [Err].
@immutable
sealed class Result<T, E> {
  const new();

  bool get isOk => this is Ok<T, E>;

  /// Runs [onOk] or [onErr] and returns its value.
  R fold<R>(R Function(T value) onOk, R Function(E error) onErr) =>
      switch (this) {
        Ok(:final value) => onOk(value),
        Err(:final error) => onErr(error),
      };

  /// Transforms the success value, keeping errors as they are.
  Result<R, E> map<R>(R Function(T value) transform) => switch (this) {
    Ok(:final value) => Ok(transform(value)),
    Err(:final error) => Err(error),
  };
}

final class Ok<T, E> extends Result<T, E> {
  const new(this.value);

  final T value;

  @override
  bool operator ==(Object other) => other is Ok<T, E> && other.value == value;

  @override
  int get hashCode => Object.hash(Ok, value);
}

final class Err<T, E> extends Result<T, E> {
  const new(this.error);

  final E error;

  @override
  bool operator ==(Object other) => other is Err<T, E> && other.error == error;

  @override
  int get hashCode => Object.hash(Err, error);
}
