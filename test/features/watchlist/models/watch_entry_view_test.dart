import 'package:flutter_test/flutter_test.dart';
import 'package:watchlog/features/shows/models/show.dart';
import 'package:watchlog/features/watchlist/models/watch_entry.dart';
import 'package:watchlog/features/watchlist/models/watch_entry_view.dart';

import '../../../support/fixtures.dart';

void main() {
  group('WatchEntryView (join of entry and show)', () {
    test('takes title, poster and network from the show', () {
      final view = WatchEntryView(
        entry: WatchEntry.fromJson(entryJson()),
        show: Show.fromJson(showJson(1, name: 'Catalogue Name')),
      );
      expect(view.title, 'Catalogue Name');
      expect(view.posterUrl, 'https://static.tvmaze.com/m1.jpg');
      expect(view.networkLabel, 'HBO');
      expect(view.isAiring, isTrue);
    });

    test('falls back to the entry platform when the show has no network', () {
      final view = WatchEntryView(
        entry: WatchEntry.fromJson(entryJson()),
        show: const Show(id: 1, name: 'Web show'),
      );
      expect(view.networkLabel, 'Netflix');
      expect(view.posterUrl, isNull);
      expect(view.isAiring, isFalse);
    });

    test('progressLabel shows watched out of total', () {
      final view = WatchEntryView(
        entry: WatchEntry.fromJson(entryJson()),
        show: const Show(id: 1, name: 'X'),
      );
      expect(view.progressLabel, '3 / 10');
    });

    test('progressLabel without a total shows only watched', () {
      final json = entryJson()..['totalEpisodes'] = null;
      final view = WatchEntryView(
        entry: WatchEntry.fromJson(json),
        show: const Show(id: 1, name: 'X'),
      );
      expect(view.progressLabel, '3 watched');
    });
  });
}
