import 'package:watchlog/features/shows/data/cached_shows.dart';
import 'package:watchlog/features/shows/data/shows_cache.dart';
import 'package:watchlog/features/shows/models/show.dart';

/// [ShowsCache] in memory, for tests and for `USE_FAKES`.
class MemoryShowsCache implements ShowsCache {
  MemoryShowsCache({DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  CachedShows? _value;

  @override
  Future<CachedShows?> read() async => _value;

  @override
  Future<void> write(List<Show> shows) async {
    _value = CachedShows(shows: List.unmodifiable(shows), savedAt: _clock());
  }
}
