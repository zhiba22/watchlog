import 'package:flutter_test/flutter_test.dart';
import 'package:watchlog/features/watchlist/models/watch_entry.dart';
import 'package:watchlog/features/watchlist/models/watch_status.dart';

import '../../../support/fixtures.dart';

WatchEntry draft({int? totalEpisodes, int watched = 0}) {
  return WatchEntry(
    showId: 1,
    showName: 'Show 1',
    status: WatchStatus.watching,
    episodesWatched: watched,
    totalEpisodes: totalEpisodes,
    platform: 'Netflix',
    startedAt: DateTime(2026, 11, 1),
  );
}

void main() {
  group('WatchEntry.fromJson', () {
    test('reads a valid object, a numeric rating and a string id', () {
      final entry = WatchEntry.fromJson(entryJson(id: '7'));
      expect(entry.id, '7');
      expect(entry.status, WatchStatus.watching);
      expect(entry.rating, 8.0);
      expect(entry.totalEpisodes, 10);
      expect(entry.startedAt, DateTime(2026, 11));
    });

    test('a numeric id is read as a string', () {
      final json = entryJson()..['id'] = 7;
      expect(WatchEntry.fromJson(json).id, '7');
    });

    test('nullable fields may be null', () {
      final json = entryJson()
        ..['rating'] = null
        ..['review'] = null
        ..['totalEpisodes'] = null;
      final entry = WatchEntry.fromJson(json);
      expect(entry.rating, isNull);
      expect(entry.review, isNull);
      expect(entry.totalEpisodes, isNull);
    });

    test('a wrong type names the field', () {
      final json = entryJson()..['episodesWatched'] = 'three';
      expect(
        () => WatchEntry.fromJson(json),
        throwsA(isA<FormatException>()
            .having((e) => e.message, 'message', contains('episodesWatched'))),
      );
    });

    test('an unknown status is rejected', () {
      expect(
        () => WatchEntry.fromJson(entryJson(status: 'binging')),
        throwsA(isA<FormatException>()
            .having((e) => e.message, 'message', contains('status'))),
      );
    });

    test('an invalid date is rejected', () {
      final json = entryJson()..['startedAt'] = 'yesterday';
      expect(
        () => WatchEntry.fromJson(json),
        throwsA(isA<FormatException>()
            .having((e) => e.message, 'message', contains('startedAt'))),
      );
    });
  });

  group('WatchEntry', () {
    test('toJson and fromJson round-trip', () {
      final entry = WatchEntry.fromJson(entryJson());
      expect(
        WatchEntry.fromJson(entry.toJson()).toJson(),
        equals(entry.toJson()),
      );
    });

    test('a new entry has no id and sends none', () {
      final entry = draft();
      expect(entry.isNew, isTrue);
      expect(entry.toJson().containsKey('id'), isFalse);
    });

    test('progress is the share of watched episodes', () {
      expect(draft(totalEpisodes: 10, watched: 4).progress, 0.4);
    });

    test('progress is null without a total and capped at 1', () {
      expect(draft(watched: 4).progress, isNull);
      expect(draft(totalEpisodes: 10, watched: 15).progress, 1.0);
    });

    test('isFinished is true when completed or all episodes are watched', () {
      expect(draft(totalEpisodes: 10, watched: 10).isFinished, isTrue);
      expect(draft(totalEpisodes: 10, watched: 4).isFinished, isFalse);
      expect(
        draft().copyWith(status: WatchStatus.completed).isFinished,
        isTrue,
      );
    });

    test('copyWith keeps the other fields', () {
      final entry = WatchEntry.fromJson(entryJson());
      final changed = entry.copyWith(episodesWatched: 5);
      expect(changed.episodesWatched, 5);
      expect(changed.rating, entry.rating);
      expect(changed.id, entry.id);
    });

    test('copyWith can clear a nullable field with a getter', () {
      final entry = WatchEntry.fromJson(entryJson());
      expect(entry.copyWith(rating: () => null).rating, isNull);
      expect(entry.copyWith(rating: () => 9.0).rating, 9.0);
    });
  });
}
