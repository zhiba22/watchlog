import 'package:watchlog/features/stats/models/watch_stats.dart';

/// Statistics about the user's watchlist. Throws only `ApiException`
/// subclasses.
abstract interface class StatsRepository {
  Future<WatchStats> load();
}
