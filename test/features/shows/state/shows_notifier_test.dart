import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/core/state/load_status.dart';
import 'package:watchlog/features/shows/data/fake_shows_repository.dart';
import 'package:watchlog/features/shows/data/shows_page.dart';
import 'package:watchlog/features/shows/data/shows_repository.dart';
import 'package:watchlog/features/shows/models/show.dart';
import 'package:watchlog/features/shows/state/shows_notifier.dart';

/// A repository whose answers the test completes by hand, to control the order
/// in which they arrive.
class _ScriptedRepository implements ShowsRepository {
  final Map<int, Completer<ShowsPage>> pages = {};
  final Map<String, Completer<ShowsPage>> searches = {};
  final List<String> queries = [];

  @override
  Future<ShowsPage> getPage(int page) {
    return (pages[page] = Completer<ShowsPage>()).future;
  }

  @override
  Future<ShowsPage> search(String query) {
    queries.add(query);
    return (searches[query] = Completer<ShowsPage>()).future;
  }

  @override
  Future<Show> getById(int id) => throw UnimplementedError();
}

void main() {
  group('ShowsNotifier states', () {
    test('load fills the list (data)', () async {
      final notifier = ShowsNotifier(FakeShowsRepository());
      addTearDown(notifier.dispose);
      await notifier.load();
      expect(notifier.status, LoadStatus.loaded);
      expect(notifier.shows, hasLength(10));
      expect(notifier.hasMore, isTrue);
      expect(notifier.fromCache, isFalse);
      expect(notifier.isEmpty, isFalse);
    });

    test('NoConnectionException ends in the failed state', () async {
      final repo = FakeShowsRepository()
        ..failure = const NoConnectionException();
      final notifier = ShowsNotifier(repo);
      addTearDown(notifier.dispose);
      await notifier.load();
      expect(notifier.status, LoadStatus.failed);
      expect(notifier.error, isA<NoConnectionException>());
    });

    test('an empty catalogue is the empty state', () async {
      final notifier = ShowsNotifier(FakeShowsRepository(total: 0));
      addTearDown(notifier.dispose);
      await notifier.load();
      expect(notifier.isEmpty, isTrue);
    });

    test('a cached answer raises the stale flag and stops paging', () async {
      final repo = FakeShowsRepository()..stale = true;
      final notifier = ShowsNotifier(repo);
      addTearDown(notifier.dispose);
      await notifier.load();
      expect(notifier.fromCache, isTrue);
      expect(notifier.cachedAt, isNotNull);
      expect(notifier.hasMore, isFalse);
    });

    test('retry recovers after a failure', () async {
      final repo = FakeShowsRepository()..failure = const ServerException(503);
      final notifier = ShowsNotifier(repo);
      addTearDown(notifier.dispose);
      await notifier.load();
      expect(notifier.status, LoadStatus.failed);
      repo.failure = null;
      await notifier.retry();
      expect(notifier.status, LoadStatus.loaded);
      expect(notifier.error, isNull);
    });
  });

  group('ShowsNotifier paging and search', () {
    test('loadMore appends the next pages until the end', () async {
      final notifier = ShowsNotifier(FakeShowsRepository());
      addTearDown(notifier.dispose);
      await notifier.load();
      await notifier.loadMore();
      expect(notifier.shows, hasLength(20));
      await notifier.loadMore();
      expect(notifier.shows, hasLength(25));
      expect(notifier.hasMore, isFalse);
      await notifier.loadMore();
      expect(notifier.shows, hasLength(25));
    });

    test('a failed loadMore keeps the list and records the error', () async {
      final repo = FakeShowsRepository();
      final notifier = ShowsNotifier(repo);
      addTearDown(notifier.dispose);
      await notifier.load();
      repo.failure = const NoConnectionException();
      await notifier.loadMore();
      expect(notifier.shows, hasLength(10));
      expect(notifier.status, LoadStatus.loaded);
      expect(notifier.loadMoreError, isA<NoConnectionException>());
    });

    test('setQuery searches through the repository', () async {
      final notifier = ShowsNotifier(FakeShowsRepository());
      addTearDown(notifier.dispose);
      await notifier.setQuery('show 7');
      expect(notifier.query, 'show 7');
      expect(notifier.shows.map((show) => show.id), [7]);
      expect(notifier.hasMore, isFalse);
    });

    test('an old answer cannot overwrite a newer search', () async {
      final repo = _ScriptedRepository();
      final notifier = ShowsNotifier(repo);
      addTearDown(notifier.dispose);

      final slow = notifier.setQuery('a');
      final fast = notifier.setQuery('b');
      repo.searches['b']?.complete(
        const ShowsPage(shows: [Show(id: 2, name: 'b')]),
      );
      await fast;
      repo.searches['a']?.complete(
        const ShowsPage(shows: [Show(id: 1, name: 'a')]),
      );
      await slow;

      expect(notifier.shows.single.name, 'b');
    });

    test('typing is debounced: only the last text is searched', () async {
      final repo = _ScriptedRepository();
      final notifier = ShowsNotifier(
        repo,
        debounce: const Duration(milliseconds: 20),
      );
      addTearDown(notifier.dispose);

      notifier
        ..onQueryChanged('a')
        ..onQueryChanged('ab')
        ..onQueryChanged('abc');
      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(repo.queries, ['abc']);
    });
  });

  group('ShowsNotifier lifecycle', () {
    test('leaving the screen mid-flight does not notify a disposed notifier',
        () async {
      final repo = _ScriptedRepository();
      final notifier = ShowsNotifier(repo);

      final pending = notifier.load();
      notifier.dispose();
      repo.pages[0]?.complete(const ShowsPage(shows: []));

      await expectLater(pending, completes);
    });
  });
}
