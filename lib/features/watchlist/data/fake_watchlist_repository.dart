import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/features/watchlist/data/watchlist_repository.dart';
import 'package:watchlog/features/watchlist/models/watch_entry.dart';
import 'package:watchlog/features/watchlist/models/watch_status.dart';

/// In-memory [WatchlistRepository] for `USE_FAKES=true` and for tests (R7).
/// It behaves like the server: new ids, 404 for a missing entry. Set [failure]
/// to make every call throw it.
class FakeWatchlistRepository implements WatchlistRepository {
  FakeWatchlistRepository({
    List<WatchEntry>? seed,
    this.delay = Duration.zero,
  }) : _items = List.of(seed ?? _defaultSeed());

  final Duration delay;

  ApiException? failure;

  final List<WatchEntry> _items;
  int _nextId = 100;

  @override
  Future<List<WatchEntry>> getAll() async {
    await _pause();
    _throwIfFailing();
    return List.unmodifiable(_items);
  }

  @override
  Future<WatchEntry> getById(String id) async {
    await _pause();
    _throwIfFailing();
    return _items[_indexOf(id)];
  }

  @override
  Future<WatchEntry> create(WatchEntry entry) async {
    await _pause();
    _throwIfFailing();
    final saved = entry.copyWith(id: 'e${_nextId++}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<WatchEntry> update(WatchEntry entry) async {
    await _pause();
    _throwIfFailing();
    final id = entry.id;
    if (id == null) {
      throw ArgumentError.value(entry, 'entry', 'has no id yet, use create');
    }
    _items[_indexOf(id)] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    await _pause();
    _throwIfFailing();
    _items.removeAt(_indexOf(id));
  }

  int _indexOf(String id) {
    final index = _items.indexWhere((entry) => entry.id == id);
    if (index < 0) throw const NotFoundException();
    return index;
  }

  Future<void> _pause() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  void _throwIfFailing() {
    final error = failure;
    if (error != null) throw error;
  }

  /// Three entries about shows 1, 2 and 3 of FakeShowsRepository.
  static List<WatchEntry> _defaultSeed() => [
        WatchEntry(
          id: 'e1',
          showId: 1,
          showName: 'Fake Show 1',
          status: WatchStatus.watching,
          episodesWatched: 4,
          totalEpisodes: 10,
          rating: 8,
          platform: 'Netflix',
          startedAt: DateTime(2026, 11, 1),
        ),
        WatchEntry(
          id: 'e2',
          showId: 2,
          showName: 'Fake Show 2',
          status: WatchStatus.planned,
          episodesWatched: 0,
          platform: 'HBO Max',
          startedAt: DateTime(2026, 11, 15),
        ),
        WatchEntry(
          id: 'e3',
          showId: 3,
          showName: 'Fake Show 3',
          status: WatchStatus.completed,
          episodesWatched: 12,
          totalEpisodes: 12,
          rating: 9.5,
          review: 'Great finale',
          platform: 'Apple TV+',
          startedAt: DateTime(2026, 9, 3),
        ),
      ];
}
