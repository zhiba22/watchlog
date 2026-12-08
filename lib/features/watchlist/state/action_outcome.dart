/// What happened to a create / update / delete request.
enum ActionOutcome {
  /// The server accepted it and the list shows the server's answer.
  done,

  /// The show is already on the watchlist; no request was sent.
  duplicate,

  /// The request failed; see `WatchlistNotifier.actionError`.
  failed,

  /// Another request is still in flight; this one was ignored (a double tap).
  busy,
}
