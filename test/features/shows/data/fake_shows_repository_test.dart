import 'package:flutter_test/flutter_test.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/features/shows/data/fake_shows_repository.dart';

void main() {
  group('FakeShowsRepository', () {
    test('is deterministic: two instances give the same shows', () async {
      final first = await FakeShowsRepository().getPage(0);
      final second = await FakeShowsRepository().getPage(0);
      expect(
        first.shows.map((show) => show.toJson()),
        equals(second.shows.map((show) => show.toJson())),
      );
    });

    test('pages through the catalogue and then returns an empty page',
        () async {
      final repo = FakeShowsRepository();
      expect((await repo.getPage(0)).shows, hasLength(10));
      expect((await repo.getPage(2)).shows, hasLength(5));
      expect((await repo.getPage(3)).shows, isEmpty);
    });

    test('can fail on demand', () async {
      final repo = FakeShowsRepository()..failure = const ServerException(503);
      await expectLater(repo.getPage(0), throwsA(isA<ServerException>()));
      repo.failure = null;
      expect((await repo.getPage(0)).shows, isNotEmpty);
    });

    test('search finds shows by part of the name', () async {
      final page = await FakeShowsRepository().search('show 2');
      expect(page.shows.map((show) => show.id), containsAll([2, 20, 21]));
    });

    test('getById throws NotFoundException for an unknown id', () async {
      await expectLater(
        FakeShowsRepository().getById(999),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
