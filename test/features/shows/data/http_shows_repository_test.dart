
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:watchlog/core/api/api_client.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/features/shows/data/http_shows_repository.dart';
import 'package:watchlog/features/shows/data/memory_shows_cache.dart';
import 'package:watchlog/features/shows/data/shows_cache.dart';
import 'package:watchlog/features/shows/models/show.dart';

import '../../../support/fixtures.dart';

HttpShowsRepository build(MockClient mock, [ShowsCache? cache]) {
  return HttpShowsRepository(
    ApiClient(mock, host: 'api.test'),
    cache ?? MemoryShowsCache(),
  );
}

MockClient offline() {
  return MockClient((_) async => throw const SocketException('offline'));
}

void main() {
  group('HttpShowsRepository.getPage', () {
    test('asks for the page and parses the shows', () async {
      Uri? seen;
      final repo = build(MockClient((request) async {
        seen = request.url;
        return jsonResponse([showJson(1), showJson(2)]);
      }));
      final page = await repo.getPage(3);
      expect(seen?.path, '/shows');
      expect(seen?.queryParameters['page'], '3');
      expect(page.shows.map((show) => show.id), [1, 2]);
      expect(page.fromCache, isFalse);
      expect(page.hasMore, isTrue);
    });

    test('the first page is saved to the cache', () async {
      final cache = MemoryShowsCache();
      final repo = build(
        MockClient((_) async => jsonResponse([showJson(1), showJson(2)])),
        cache,
      );
      await repo.getPage(0);
      final cached = await cache.read();
      expect(cached?.shows, hasLength(2));
    });

    test('offline: returns the cached list with the flag', () async {
      final cache = MemoryShowsCache();
      await cache.write([Show.fromJson(showJson(5))]);
      final page = await build(offline(), cache).getPage(0);
      expect(page.fromCache, isTrue);
      expect(page.shows.single.id, 5);
      expect(page.cachedAt, isNotNull);
    });

    test('offline with no cache: NoConnectionException', () async {
      await expectLater(
        build(offline()).getPage(0),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('offline: a later page is never served from the cache', () async {
      final cache = MemoryShowsCache();
      await cache.write([Show.fromJson(showJson(5))]);
      await expectLater(
        build(offline(), cache).getPage(1),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('a 404 past the end of the catalogue is an empty page', () async {
      final repo = build(MockClient((_) async => http.Response('', 404)));
      final page = await repo.getPage(99);
      expect(page.shows, isEmpty);
      expect(page.hasMore, isFalse);
    });

    test('a 404 on the first page is an error', () async {
      final repo = build(MockClient((_) async => http.Response('', 404)));
      await expectLater(repo.getPage(0), throwsA(isA<NotFoundException>()));
    });

    test('a 500 is ServerException with the status', () async {
      final repo = build(MockClient((_) async => http.Response('', 500)));
      await expectLater(
        repo.getPage(0),
        throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
      );
    });

    test(
        'a field of the wrong type is BadResponseException with the '
        'resource and the field', () async {
      final repo = build(MockClient((_) async => jsonResponse([
            {'id': 'x', 'name': 'Broken'},
          ])));
      await expectLater(
        repo.getPage(0),
        throwsA(isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          allOf(contains('shows'), contains('"id"')),
        )),
      );
    });
  });

  group('HttpShowsRepository.search', () {
    test('unwraps every hit and sends the query', () async {
      Uri? seen;
      final repo = build(MockClient((request) async {
        seen = request.url;
        return jsonResponse([
          {'score': 0.9, 'show': showJson(4, name: 'Girls')},
        ]);
      }));
      final page = await repo.search('  girls ');
      expect(seen?.path, '/search/shows');
      expect(seen?.queryParameters['q'], 'girls');
      expect(page.shows.single.name, 'Girls');
    });

    test('a blank query does not touch the network', () async {
      var called = false;
      final repo = build(MockClient((_) async {
        called = true;
        return jsonResponse([]);
      }));
      final page = await repo.search('   ');
      expect(called, isFalse);
      expect(page.shows, isEmpty);
    });

    test('a hit without a show is BadResponseException', () async {
      final repo = build(MockClient((_) async => jsonResponse([
            {'score': 0.9},
          ])));
      await expectLater(
        repo.search('girls'),
        throwsA(isA<BadResponseException>()),
      );
    });
  });

  group('HttpShowsRepository.getById', () {
    test('parses one show', () async {
      final repo = build(MockClient((_) async => jsonResponse(showJson(9))));
      expect((await repo.getById(9)).id, 9);
    });

    test('a 404 is NotFoundException', () async {
      final repo = build(MockClient((_) async => http.Response('', 404)));
      await expectLater(repo.getById(9), throwsA(isA<NotFoundException>()));
    });
  });
}
