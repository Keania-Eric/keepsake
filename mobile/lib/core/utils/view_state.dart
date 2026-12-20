/// Async screen content: every screen states its loading, empty, error and
/// data UI explicitly by switching on this.
sealed class ViewState<T> {
  const ViewState();
}

final class Loading<T> extends ViewState<T> {
  const Loading();
}

final class Empty<T> extends ViewState<T> {
  const Empty();
}

final class Failed<T> extends ViewState<T> {
  const Failed(this.message);
  final String message;
}

final class Ready<T> extends ViewState<T> {
  const Ready(this.data);
  final T data;
}
