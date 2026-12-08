import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/features/shows/data/shows_page.dart';
import 'package:watchlog/features/shows/data/shows_repository.dart';
import 'package:watchlog/features/shows/models/show.dart';
import 'package:watchlog/features/shows/models/show_network.dart';
import 'package:watchlog/features/shows/models/show_rating.dart';

/// Deterministic [ShowsRepository] for `USE_FAKES=true` and for tests (R7).
///
/// Set [failure] to make every call throw it, and [stale] to answer as if the
/// data came from the cache.
class FakeShowsRepository implements ShowsRepository {
  FakeShowsRepository({
    this.pageSize = 10,
    this.total = 25,
    this.delay = Duration.zero,
  });

  final int pageSize;
  final int total;
  final Duration delay;

  ApiException? failure;
  bool stale = false;

  late final List<Show> _all = List.generate(total, (i) {
    final number = i + 1;
    return Show(
      id: number,
      name: 'Fake Show $number',
      genres: ['Drama', if (i.isEven) 'Comedy'],
      status: i % 3 == 0 ? 'Running' : 'Ended',
      premiered: DateTime(2010 + i % 15, 1 + i % 12, 1),
      rating: ShowRating(average: 6 + (i % 40) / 10),
      network: const ShowNetwork(
        name: 'Fake Network',
        countryName: 'Kazakhstan',
      ),
      officialSite: 'https://example.com/shows/$number',
      summary: '<p>Fake summary of show $number.</p>',
    );
  });

  @override
  Future<ShowsPage> getPage(int page) async {
    await _pause();
    _throwIfFailing();
    final start = page * pageSize;
    if (start >= _all.length) return const ShowsPage(shows: []);
    final end = start + pageSize > _all.length ? _all.length : start + pageSize;
    return ShowsPage(
      shows: _all.sublist(start, end),
      hasMore: end < _all.length,
      fromCache: stale,
      cachedAt: stale ? DateTime.utc(2026, 1, 1) : null,
    );
  }

  @override
  Future<ShowsPage> search(String query) async {
    await _pause();
    _throwIfFailing();
    final text = query.trim().toLowerCase();
    if (text.isEmpty) return const ShowsPage(shows: []);
    return ShowsPage(
      shows: [
        for (final show in _all)
          if (show.name.toLowerCase().contains(text)) show,
      ],
    );
  }

  @override
  Future<Show> getById(int id) async {
    await _pause();
    _throwIfFailing();
    for (final show in _all) {
      if (show.id == id) return show;
    }
    throw const NotFoundException();
  }

  Future<void> _pause() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  void _throwIfFailing() {
    final error = failure;
    if (error != null) throw error;
  }
}
