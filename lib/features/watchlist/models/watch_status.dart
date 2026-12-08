/// Where a show is on the user's list. `name` is what the server stores.
enum WatchStatus {
  planned('Planned'),
  watching('Watching'),
  completed('Completed'),
  dropped('Dropped');

  const WatchStatus(this.label);

  final String label;

  /// Null for a value the app does not know.
  static WatchStatus? tryParse(String raw) {
    for (final status in values) {
      if (status.name == raw) return status;
    }
    return null;
  }
}
