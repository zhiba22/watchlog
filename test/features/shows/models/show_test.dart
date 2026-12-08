import 'package:flutter_test/flutter_test.dart';
import 'package:watchlog/features/shows/models/show.dart';

import '../../../support/fixtures.dart';

void main() {
  group('Show.fromJson', () {
    test('reads a valid object with its nested objects', () {
      final show = Show.fromJson(showJson(169, name: 'Breaking Bad'));
      expect(show.id, 169);
      expect(show.name, 'Breaking Bad');
      expect(show.genres, ['Drama']);
      expect(show.premiered, DateTime(2020, 5, 1));
      expect(show.rating.average, 8.1);
      expect(show.schedule.days, ['Monday']);
      expect(show.network?.name, 'HBO');
      expect(show.network?.countryName, 'United States');
      expect(show.image?.medium, 'https://static.tvmaze.com/m169.jpg');
    });

    test('nullable fields may be absent', () {
      final show = Show.fromJson(const {'id': 1, 'name': 'Minimal'});
      expect(show.network, isNull);
      expect(show.image, isNull);
      expect(show.premiered, isNull);
      expect(show.officialSite, isNull);
      expect(show.summary, isNull);
      expect(show.rating.average, isNull);
      expect(show.genres, isEmpty);
      expect(show.status, 'Unknown');
    });

    test('nulls sent by the server are accepted', () {
      final show = Show.fromJson(const {
        'id': 1,
        'name': 'Web show',
        'network': null,
        'image': null,
        'premiered': null,
        'rating': {'average': null},
      });
      expect(show.network, isNull);
      expect(show.rating.average, isNull);
    });

    test('a whole number rating is converted to double', () {
      final show = Show.fromJson(const {
        'id': 1,
        'name': 'X',
        'rating': {'average': 8},
      });
      expect(show.rating.average, 8.0);
    });

    test('a wrong type names the field', () {
      expect(
        () => Show.fromJson(const {'id': 'abc', 'name': 'X'}),
        throwsA(isA<FormatException>()
            .having((e) => e.message, 'message', contains('"id"'))),
      );
    });

    test('a nested wrong type names the nested field', () {
      expect(
        () => Show.fromJson(const {
          'id': 1,
          'name': 'X',
          'rating': {'average': 'high'},
        }),
        throwsA(isA<FormatException>()
            .having((e) => e.message, 'message', contains('"average"'))),
      );
    });

    test('plain http image URLs are upgraded to https', () {
      final show = Show.fromJson(const {
        'id': 1,
        'name': 'X',
        'image': {'medium': 'http://static.tvmaze.com/m.jpg'},
      });
      expect(show.image?.medium, 'https://static.tvmaze.com/m.jpg');
    });
  });

  group('Show', () {
    test('toJson and fromJson round-trip', () {
      final show = Show.fromJson(showJson(7));
      expect(Show.fromJson(show.toJson()).toJson(), equals(show.toJson()));
    });

    test('a show without nested objects round-trips too', () {
      final show = Show.fromJson(const {'id': 1, 'name': 'Minimal'});
      expect(Show.fromJson(show.toJson()).toJson(), equals(show.toJson()));
    });

    test('plainSummary strips tags and decodes entities', () {
      final show = Show.fromJson(const {
        'id': 1,
        'name': 'X',
        'summary': '<p><b>Breaking Bad</b> &amp; more.</p>',
      });
      expect(show.plainSummary, 'Breaking Bad & more.');
    });

    test('plainSummary is empty without a summary', () {
      expect(const Show(id: 1, name: 'X').plainSummary, '');
    });

    test('premiereYear comes from the date', () {
      expect(Show.fromJson(showJson(1)).premiereYear, 2020);
      expect(const Show(id: 1, name: 'X').premiereYear, isNull);
    });

    test('copyWith changes only the given fields', () {
      final show = Show.fromJson(showJson(1));
      final changed = show.copyWith(name: 'Renamed');
      expect(changed.name, 'Renamed');
      expect(changed.id, show.id);
      expect(changed.network?.name, 'HBO');
    });
  });
}
