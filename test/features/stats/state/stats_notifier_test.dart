import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/core/state/load_status.dart';
import 'package:watchlog/features/stats/data/fake_stats_repository.dart';
import 'package:watchlog/features/stats/data/stats_repository.dart';
import 'package:watchlog/features/stats/models/watch_stats.dart';
import 'package:watchlog/features/stats/state/stats_notifier.dart';
import 'package:watchlog/features/watchlist/models/watch_status.dart';

import '../../../support/entry_builder.dart';

/// A repository whose answers the test completes by hand, to control the order
/// in which they arrive.
class _ScriptedRepository implements StatsRepository {
  final List<Completer<WatchStats>> calls = [];

  @override
  Future<WatchStats> load() {
    final completer = Completer<WatchStats>();
    calls.add(completer);
    return completer.future;
  }
}

WatchStats statsWithTotal(int total) {
  return WatchStats.fromEntries([
    for (var i = 0; i < total; i++) buildEntry(WatchStatus.planned),
  ]);
}

void main() {
  group('StatsNotifier states', () {
    test('load fills the stats (data)', () async {
      final notifier = StatsNotifier(FakeStatsRepository());
      addTearDown(notifier.dispose);
      await notifier.load();
      expect(notifier.status, LoadStatus.loaded);
      expect(notifier.stats?.total, 5);
      expect(notifier.isEmpty, isFalse);
    });

    test('NoConnectionException ends in the failed state', () async {
      final repo = FakeStatsRepository()
        ..failure = const NoConnectionException();
      final notifier = StatsNotifier(repo);
      addTearDown(notifier.dispose);
      await notifier.load();
      expect(notifier.status, LoadStatus.failed);
      expect(notifier.error, isA<NoConnectionException>());
    });

    test('an empty watchlist is the empty state', () async {
      final notifier = StatsNotifier(
        FakeStatsRepository(stats: WatchStats.fromEntries(const [])),
      );
      addTearDown(notifier.dispose);
      await notifier.load();
      expect(notifier.status, LoadStatus.loaded);
      expect(notifier.isEmpty, isTrue);
    });

    test('retry recovers after a failure', () async {
      final repo = FakeStatsRepository()..failure = const ServerException(503);
      final notifier = StatsNotifier(repo);
      addTearDown(notifier.dispose);
      await notifier.load();
      expect(notifier.status, LoadStatus.failed);
      repo.failure = null;
      await notifier.retry();
      expect(notifier.status, LoadStatus.loaded);
      expect(notifier.error, isNull);
    });
  });

  group('StatsNotifier refresh', () {
    test('a refresh keeps the old numbers visible until the new ones arrive',
        () async {
      final repo = _ScriptedRepository();
      final notifier = StatsNotifier(repo);
      addTearDown(notifier.dispose);

      final first = notifier.load();
      repo.calls[0].complete(statsWithTotal(2));
      await first;

      final refresh = notifier.load(refresh: true);
      expect(notifier.status, LoadStatus.loaded);
      expect(notifier.stats?.total, 2);

      repo.calls[1].complete(statsWithTotal(3));
      await refresh;
      expect(notifier.stats?.total, 3);
    });

    test('a failed refresh reports the error and keeps the last numbers',
        () async {
      final repo = FakeStatsRepository();
      final notifier = StatsNotifier(repo);
      addTearDown(notifier.dispose);
      await notifier.load();

      repo.failure = const NoConnectionException();
      await notifier.load(refresh: true);
      expect(notifier.status, LoadStatus.failed);
      expect(notifier.error, isA<NoConnectionException>());
      expect(notifier.stats?.total, 5);
    });

    test('an old answer cannot overwrite a newer one', () async {
      final repo = _ScriptedRepository();
      final notifier = StatsNotifier(repo);
      addTearDown(notifier.dispose);

      final slow = notifier.load();
      final fast = notifier.load();
      repo.calls[1].complete(statsWithTotal(1));
      await fast;
      repo.calls[0].complete(statsWithTotal(9));
      await slow;

      expect(notifier.stats?.total, 1);
    });
  });

  group('StatsNotifier lifecycle', () {
    test('leaving the screen mid-flight does not notify a disposed notifier',
        () async {
      final repo = _ScriptedRepository();
      final notifier = StatsNotifier(repo);

      final pending = notifier.load();
      notifier.dispose();
      repo.calls[0].complete(statsWithTotal(1));

      await expectLater(pending, completes);
    });
  });
}
