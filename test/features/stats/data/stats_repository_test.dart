import 'package:flutter_test/flutter_test.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/features/stats/data/fake_stats_repository.dart';
import 'package:watchlog/features/stats/data/watchlist_stats_repository.dart';
import 'package:watchlog/features/watchlist/data/fake_watchlist_repository.dart';
import 'package:watchlog/features/watchlist/models/watch_entry.dart';
import 'package:watchlog/features/watchlist/models/watch_status.dart';

void main() {
  group('WatchlistStatsRepository', () {
    test('computes the numbers from the watchlist', () async {
      final repo = WatchlistStatsRepository(FakeWatchlistRepository());
      final stats = await repo.load();
      // The fake watchlist has: watching 4 eps rated 8, planned, completed
      // 12 eps rated 9.5.
      expect(stats.total, 3);
      expect(stats.countOf(WatchStatus.watching), 1);
      expect(stats.countOf(WatchStatus.planned), 1);
      expect(stats.countOf(WatchStatus.completed), 1);
      expect(stats.episodesWatched, 16);
      expect(stats.ratedCount, 2);
      expect(stats.averageRating, 8.75);
      expect(stats.topRatedShow, 'Fake Show 3');
    });

    test('an empty watchlist gives the empty stats', () async {
      final repo = WatchlistStatsRepository(FakeWatchlistRepository(seed: []));
      expect((await repo.load()).isEmpty, isTrue);
    });

    test('reads the watchlist again on every load, nothing is cached',
        () async {
      final watchlist = FakeWatchlistRepository();
      final repo = WatchlistStatsRepository(watchlist);
      expect((await repo.load()).total, 3);

      await watchlist.create(
        WatchEntry(
          showId: 50,
          showName: 'New show',
          status: WatchStatus.planned,
          episodesWatched: 0,
          platform: 'Netflix',
          startedAt: DateTime(2026, 12),
        ),
      );
      expect((await repo.load()).total, 4);
    });

    test('errors of the watchlist repository pass through unchanged', () async {
      final watchlist = FakeWatchlistRepository()
        ..failure = const NoConnectionException();
      final repo = WatchlistStatsRepository(watchlist);
      await expectLater(repo.load(), throwsA(isA<NoConnectionException>()));
    });
  });

  group('FakeStatsRepository', () {
    test('is deterministic: the same numbers on every call', () async {
      final repo = FakeStatsRepository();
      final first = await repo.load();
      final second = await repo.load();
      expect(first.total, 5);
      expect(second.total, first.total);
      expect(second.averageRating, first.averageRating);
    });

    test('can fail on demand', () async {
      final repo = FakeStatsRepository()..failure = const ServerException(503);
      await expectLater(repo.load(), throwsA(isA<ServerException>()));
      repo.failure = null;
      expect((await repo.load()).total, 5);
    });
  });
}
