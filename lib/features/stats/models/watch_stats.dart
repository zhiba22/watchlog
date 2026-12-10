import 'package:flutter/foundation.dart' show immutable;
import 'package:watchlog/features/watchlist/models/watch_entry.dart';
import 'package:watchlog/features/watchlist/models/watch_status.dart';

/// Numbers about the user's watchlist, computed from its entries.
///
/// Every value is derived here and not in `build` (R16). Build one with
/// [WatchStats.fromEntries].
@immutable
class WatchStats {
  const WatchStats({
    required this.total,
    required this.countByStatus,
    required this.episodesWatched,
    required this.ratedCount,
    this.averageRating,
    this.topRatedShow,
  });

  factory WatchStats.fromEntries(List<WatchEntry> entries) {
    final counts = {for (final status in WatchStatus.values) status: 0};
    var episodes = 0;
    var ratingSum = 0.0;
    var rated = 0;
    WatchEntry? best;

    for (final entry in entries) {
      counts[entry.status] = (counts[entry.status] ?? 0) + 1;
      episodes += entry.episodesWatched;
      final rating = entry.rating;
      if (rating == null) continue;
      ratingSum += rating;
      rated += 1;
      final bestRating = best?.rating;
      // Strictly greater: on a tie the entry that came first stays on top.
      if (bestRating == null || rating > bestRating) best = entry;
    }

    return WatchStats(
      total: entries.length,
      countByStatus: Map.unmodifiable(counts),
      episodesWatched: episodes,
      ratedCount: rated,
      averageRating: rated == 0 ? null : ratingSum / rated,
      topRatedShow: best?.showName,
    );
  }

  /// Number of entries on the watchlist.
  final int total;

  /// How many entries are in each status. Every status has a key, even with 0.
  final Map<WatchStatus, int> countByStatus;

  /// Sum of watched episodes over all entries.
  final int episodesWatched;

  /// How many entries have a rating.
  final int ratedCount;

  /// Mean of the ratings that exist, or null when nothing is rated yet.
  final double? averageRating;

  /// Name of the show with the highest rating, or null when nothing is rated.
  final String? topRatedShow;

  int countOf(WatchStatus status) => countByStatus[status] ?? 0;

  bool get isEmpty => total == 0;

  /// Share of completed entries from 0.0 to 1.0; 0 for an empty list.
  double get completedShare {
    if (total == 0) return 0;
    return countOf(WatchStatus.completed) / total;
  }

  /// The average rating with one decimal, or "-" when nothing is rated.
  String get averageRatingLabel {
    final average = averageRating;
    return average == null ? '-' : average.toStringAsFixed(1);
  }
}
