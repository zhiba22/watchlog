import 'package:watchlog/features/shows/data/cached_shows.dart';
import 'package:watchlog/features/shows/models/show.dart';

abstract interface class ShowsCache {
  Future<CachedShows?> read();

  Future<void> write(List<Show> shows);
}
