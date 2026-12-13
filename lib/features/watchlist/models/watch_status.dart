enum WatchStatus {
  planned('Planned'),
  watching('Watching'),
  completed('Completed'),
  dropped('Dropped');

  const WatchStatus(this.label);

  final String label;

  static WatchStatus? tryParse(String raw) {
    for (final status in values) {
      if (status.name == raw) return status;
    }
    return null;
  }
}
