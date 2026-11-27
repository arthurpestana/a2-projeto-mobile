sealed class UiState<T> {
  const UiState();
}

class Loading<T> extends UiState<T> {
  const Loading();
}

class Success<T> extends UiState<T> {
  const Success(this.data);

  final T data;
}

class Empty<T> extends UiState<T> {
  const Empty(this.reason);

  final String reason;
}

class Error<T> extends UiState<T> {
  const Error(this.message);

  final String message;
}
