sealed class Result<T, E> {
  const Result();
}

final class Success<T, E> extends Result<T, E> {
  final T data;

  const Success({required this.data});
}

final class Failure<T, E> extends Result<T, E> {
  final E error;

  const Failure({required this.error});
}
