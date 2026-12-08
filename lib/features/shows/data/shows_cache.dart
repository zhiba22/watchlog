import 'package:watchlog/features/shows/data/cached_shows.dart';
import 'package:watchlog/features/shows/models/show.dart';

/// Where the last good list of shows is kept between runs (R30).
abstract interface class ShowsCache {
  /// Null when nothing has been saved yet or the saved data is unreadable.
  Future<CachedShows?> read();

  Future<void> write(List<Show> shows);
}
