import 'package:watchlog/features/stats/data/stats_repository.dart';
import 'package:watchlog/features/stats/models/watch_stats.dart';
import 'package:watchlog/features/watchlist/data/watchlist_repository.dart';

/// [StatsRepository] that has no server of its own: it reads the whole
/// watchlist through a [WatchlistRepository] and computes the numbers.
///
/// Give it the fake watchlist repository and it works offline too, so the
/// same class serves both the real app and `USE_FAKES=true`. Errors of the
/// watchlist repository pass through unchanged.
class WatchlistStatsRepository implements StatsRepository {
  WatchlistStatsRepository(this._watchlist);

  final WatchlistRepository _watchlist;

  @override
  Future<WatchStats> load() async {
    final entries = await _watchlist.getAll();
    return WatchStats.fromEntries(entries);
  }
}
