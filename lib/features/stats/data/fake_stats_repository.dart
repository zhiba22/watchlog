import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/features/stats/data/stats_repository.dart';
import 'package:watchlog/features/stats/models/watch_stats.dart';
import 'package:watchlog/features/watchlist/models/watch_status.dart';

/// Deterministic [StatsRepository] with fixed numbers, for tests (R7).
/// Set [failure] to make `load` throw it.
class FakeStatsRepository implements StatsRepository {
  FakeStatsRepository({
    WatchStats? stats,
    this.delay = Duration.zero,
  }) : _stats = stats ?? _defaultStats;

  final WatchStats _stats;
  final Duration delay;

  ApiException? failure;

  @override
  Future<WatchStats> load() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final error = failure;
    if (error != null) throw error;
    return _stats;
  }

  static final WatchStats _defaultStats = WatchStats(
    total: 5,
    countByStatus: Map.unmodifiable({
      WatchStatus.planned: 1,
      WatchStatus.watching: 2,
      WatchStatus.completed: 2,
      WatchStatus.dropped: 0,
    }),
    episodesWatched: 40,
    ratedCount: 3,
    averageRating: 8.5,
    topRatedShow: 'Fake Show 3',
  );
}
