import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:watchlog/core/api/api_client.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/features/watchlist/data/http_watchlist_repository.dart';
import 'package:watchlog/features/watchlist/models/watch_entry.dart';
import 'package:watchlog/features/watchlist/models/watch_status.dart';

import '../../../support/fixtures.dart';

HttpWatchlistRepository build(MockClient mock) {
  return HttpWatchlistRepository(
    ApiClient(mock, host: 'mock.test', basePath: '/api/v1'),
  );
}

WatchEntry draft() {
  return WatchEntry(
    showId: 1,
    showName: 'Show 1',
    status: WatchStatus.planned,
    episodesWatched: 0,
    platform: 'Netflix',
    startedAt: DateTime(2026, 11),
  );
}

void main() {
  group('HttpWatchlistRepository', () {
    test('getAll parses the list', () async {
      Uri? seen;
      final repo = build(MockClient((request) async {
        seen = request.url;
        return jsonResponse([entryJson(), entryJson(id: '2', showId: 2)]);
      }));
      final entries = await repo.getAll();
      expect(seen?.path, '/api/v1/entries');
      expect(entries.map((entry) => entry.id), ['1', '2']);
    });

    test(
        'create sends POST with a JSON body and no id, and returns the '
        'server answer', () async {
      http.Request? seen;
      final repo = build(MockClient((request) async {
        seen = request;
        return jsonResponse(entryJson(id: '7'), 201);
      }));
      final saved = await repo.create(draft());
      expect(saved.id, '7');
      expect(seen?.method, 'POST');
      expect(seen?.url.path, '/api/v1/entries');
      expect(seen?.headers['Content-Type'], contains('application/json'));
      final body = jsonDecode(seen?.body ?? '{}') as Map<String, Object?>;
      expect(body.containsKey('id'), isFalse);
      expect(body['status'], 'planned');
    });

    test('update sends PUT to the entry path with the id in the body',
        () async {
      http.Request? seen;
      final repo = build(MockClient((request) async {
        seen = request;
        return jsonResponse(entryJson(id: '7'));
      }));
      await repo.update(draft().copyWith(id: '7'));
      expect(seen?.method, 'PUT');
      expect(seen?.url.path, '/api/v1/entries/7');
      final body = jsonDecode(seen?.body ?? '{}') as Map<String, Object?>;
      expect(body['id'], '7');
    });

    test('update without an id is a programming error', () async {
      final repo = build(MockClient((_) async => jsonResponse(entryJson())));
      await expectLater(repo.update(draft()), throwsA(isA<ArgumentError>()));
    });

    test('delete sends DELETE and accepts 204', () async {
      http.Request? seen;
      final repo = build(MockClient((request) async {
        seen = request;
        return http.Response('', 204);
      }));
      await repo.delete('7');
      expect(seen?.method, 'DELETE');
      expect(seen?.url.path, '/api/v1/entries/7');
    });

    test('delete accepts 200 with a body', () async {
      final repo = build(MockClient((_) async => jsonResponse(entryJson())));
      await repo.delete('1');
    });

    test('a 404 is NotFoundException', () async {
      final repo = build(MockClient((_) async => http.Response('', 404)));
      await expectLater(repo.getById('9'), throwsA(isA<NotFoundException>()));
    });

    test(
        'a field of the wrong type is BadResponseException with the '
        'resource and the field', () async {
      final bad = entryJson()..['showId'] = 'one';
      final repo = build(MockClient((_) async => jsonResponse([bad])));
      await expectLater(
        repo.getAll(),
        throwsA(isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          allOf(contains('entries'), contains('showId')),
        )),
      );
    });
  });
}
