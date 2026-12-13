import 'package:watchlog/features/watchlist/models/watch_entry.dart';
import 'package:watchlog/features/watchlist/models/watch_status.dart';

int _nextShowId = 1;

WatchEntry buildEntry(
  WatchStatus status, {
  int watched = 0,
  double? rating,
  String? name,
}) {
  final showId = _nextShowId++;
  return WatchEntry(
    showId: showId,
    showName: name ?? 'Show $showId',
    status: status,
    episodesWatched: watched,
    rating: rating,
    platform: 'Netflix',
    startedAt: DateTime(2026, 12),
  );
}
