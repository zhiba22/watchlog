import 'package:flutter_test/flutter_test.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/core/state/load_status.dart';
import 'package:watchlog/features/watchlist/data/fake_watchlist_repository.dart';
import 'package:watchlog/features/watchlist/models/watch_entry.dart';
import 'package:watchlog/features/watchlist/models/watch_status.dart';
import 'package:watchlog/features/watchlist/state/action_outcome.dart';
import 'package:watchlog/features/watchlist/state/watchlist_notifier.dart';

WatchEntry entryFor(int showId) {
  return WatchEntry(
    showId: showId,
    showName: 'Fake Show $showId',
    status: WatchStatus.planned,
    episodesWatched: 0,
    platform: 'Netflix',
    startedAt: DateTime(2026, 12),
  );
}

void main() {
  group('WatchlistNotifier states', () {
    test('load fills the list (data)', () async {
      final notifier = WatchlistNotifier(FakeWatchlistRepository());
      addTearDown(notifier.dispose);
      await notifier.load();
      expect(notifier.status, LoadStatus.loaded);
      expect(notifier.count, 3);
      expect(notifier.isEmpty, isFalse);
    });

    test('NoConnectionException ends in the failed state', () async {
      final repo = FakeWatchlistRepository()
        ..failure = const NoConnectionException();
      final notifier = WatchlistNotifier(repo);
      addTearDown(notifier.dispose);
      await notifier.load();
      expect(notifier.status, LoadStatus.failed);
      expect(notifier.error, isA<NoConnectionException>());
    });

    test('an empty list is the empty state', () async {
      final notifier = WatchlistNotifier(FakeWatchlistRepository(seed: []));
      addTearDown(notifier.dispose);
      await notifier.load();
      expect(notifier.isEmpty, isTrue);
    });
  });

  group('WatchlistNotifier actions', () {
    test('add shows the server answer, with the id the server gave', () async {
      final notifier = WatchlistNotifier(FakeWatchlistRepository());
      addTearDown(notifier.dispose);
      await notifier.load();
      final outcome = await notifier.add(entryFor(10));
      expect(outcome, ActionOutcome.done);
      expect(notifier.count, 4);
      expect(notifier.items.last.id, isNotNull);
      expect(notifier.contains(10), isTrue);
    });

    test('a show cannot be added twice', () async {
      final notifier = WatchlistNotifier(FakeWatchlistRepository());
      addTearDown(notifier.dispose);
      await notifier.load();
      final outcome = await notifier.add(entryFor(1));
      expect(outcome, ActionOutcome.duplicate);
      expect(notifier.count, 3);
    });

    test('a failed add keeps the list and records the error', () async {
      final repo = FakeWatchlistRepository();
      final notifier = WatchlistNotifier(repo);
      addTearDown(notifier.dispose);
      await notifier.load();
      repo.failure = const ServerException(500);
      final outcome = await notifier.add(entryFor(10));
      expect(outcome, ActionOutcome.failed);
      expect(notifier.count, 3);
      expect(notifier.actionError, isA<ServerException>());
      expect(notifier.busy, isFalse);
    });

    test('update replaces the entry with the server answer', () async {
      final notifier = WatchlistNotifier(FakeWatchlistRepository());
      addTearDown(notifier.dispose);
      await notifier.load();
      final first = notifier.items.first;
      final outcome = await notifier.update(first.copyWith(episodesWatched: 9));
      expect(outcome, ActionOutcome.done);
      expect(notifier.items.first.episodesWatched, 9);
      expect(notifier.count, 3);
    });

    test('delete removes the entry only after the server agreed', () async {
      final repo = FakeWatchlistRepository();
      final notifier = WatchlistNotifier(repo);
      addTearDown(notifier.dispose);
      await notifier.load();

      repo.failure = const NoConnectionException();
      expect(await notifier.delete('e1'), ActionOutcome.failed);
      expect(notifier.count, 3);

      repo.failure = null;
      expect(await notifier.delete('e1'), ActionOutcome.done);
      expect(notifier.count, 2);
      expect(notifier.contains(1), isFalse);
    });

    test('a double tap sends one request', () async {
      final repo = FakeWatchlistRepository(
        delay: const Duration(milliseconds: 20),
      );
      final notifier = WatchlistNotifier(repo);
      addTearDown(notifier.dispose);
      await notifier.load();

      final first = notifier.add(entryFor(10));
      expect(notifier.busy, isTrue);
      final second = await notifier.add(entryFor(11));
      expect(second, ActionOutcome.busy);
      expect(await first, ActionOutcome.done);
      expect(notifier.count, 4);
      expect(notifier.busy, isFalse);
    });
  });

  group('WatchlistNotifier filter', () {
    test('visibleItems follows the filter and items stays whole', () async {
      final notifier = WatchlistNotifier(FakeWatchlistRepository());
      addTearDown(notifier.dispose);
      await notifier.load();

      notifier.setFilter(WatchStatus.completed);
      expect(notifier.visibleItems.map((entry) => entry.id), ['e3']);
      expect(notifier.items, hasLength(3));

      notifier.setFilter(null);
      expect(notifier.visibleItems, hasLength(3));
    });
  });

  group('WatchlistNotifier lifecycle', () {
    test('leaving the screen mid-flight does not notify a disposed notifier',
        () async {
      final repo = FakeWatchlistRepository(
        delay: const Duration(milliseconds: 20),
      );
      final notifier = WatchlistNotifier(repo);
      final pending = notifier.load();
      notifier.dispose();
      await expectLater(pending, completes);
    });
  });
}
