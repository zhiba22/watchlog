import 'package:flutter_test/flutter_test.dart';
import 'package:watchlog/features/stats/models/watch_stats.dart';
import 'package:watchlog/features/watchlist/models/watch_status.dart';

import '../../../support/entry_builder.dart';

void main() {
  group('WatchStats.fromEntries', () {
    test('an empty list gives zeros and no average', () {
      final stats = WatchStats.fromEntries(const []);
      expect(stats.isEmpty, isTrue);
      expect(stats.total, 0);
      expect(stats.episodesWatched, 0);
      expect(stats.ratedCount, 0);
      expect(stats.averageRating, isNull);
      expect(stats.averageRatingLabel, '-');
      expect(stats.topRatedShow, isNull);
      expect(stats.completedShare, 0);
    });

    test('counts entries per status and keeps every status as a key', () {
      final stats = WatchStats.fromEntries([
        buildEntry(WatchStatus.planned),
        buildEntry(WatchStatus.watching),
        buildEntry(WatchStatus.watching),
        buildEntry(WatchStatus.completed),
      ]);
      expect(stats.total, 4);
      expect(stats.countOf(WatchStatus.planned), 1);
      expect(stats.countOf(WatchStatus.watching), 2);
      expect(stats.countOf(WatchStatus.completed), 1);
      expect(stats.countOf(WatchStatus.dropped), 0);
      expect(stats.countByStatus.keys, containsAll(WatchStatus.values));
    });

    test('sums the watched episodes', () {
      final stats = WatchStats.fromEntries([
        buildEntry(WatchStatus.watching, watched: 4),
        buildEntry(WatchStatus.completed, watched: 12),
        buildEntry(WatchStatus.planned),
      ]);
      expect(stats.episodesWatched, 16);
    });

    test('the average uses only the entries that have a rating', () {
      final stats = WatchStats.fromEntries([
        buildEntry(WatchStatus.completed, rating: 8),
        buildEntry(WatchStatus.planned),
        buildEntry(WatchStatus.completed, rating: 9),
      ]);
      expect(stats.ratedCount, 2);
      expect(stats.averageRating, 8.5);
      expect(stats.averageRatingLabel, '8.5');
    });

    test('the average label has one decimal', () {
      final stats = WatchStats.fromEntries([
        buildEntry(WatchStatus.completed, rating: 7),
        buildEntry(WatchStatus.completed, rating: 8),
        buildEntry(WatchStatus.completed, rating: 8),
      ]);
      expect(stats.averageRatingLabel, '7.7');
    });

    test('topRatedShow is the highest rated, and the first one on a tie', () {
      final stats = WatchStats.fromEntries([
        buildEntry(WatchStatus.completed, rating: 7, name: 'Low'),
        buildEntry(WatchStatus.completed, rating: 9, name: 'First high'),
        buildEntry(WatchStatus.completed, rating: 9, name: 'Second high'),
      ]);
      expect(stats.topRatedShow, 'First high');
    });

    test('completedShare is completed entries out of all entries', () {
      final stats = WatchStats.fromEntries([
        buildEntry(WatchStatus.completed),
        buildEntry(WatchStatus.watching),
        buildEntry(WatchStatus.planned),
        buildEntry(WatchStatus.dropped),
      ]);
      expect(stats.completedShare, 0.25);
    });

    test('the counts cannot be changed from outside', () {
      final stats = WatchStats.fromEntries([buildEntry(WatchStatus.planned)]);
      expect(
        () => stats.countByStatus[WatchStatus.planned] = 5,
        throwsUnsupportedError,
      );
    });
  });
}
