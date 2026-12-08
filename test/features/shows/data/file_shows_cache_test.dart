import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:watchlog/features/shows/data/file_shows_cache.dart';
import 'package:watchlog/features/shows/models/show.dart';

import '../../../support/fixtures.dart';

void main() {
  late Directory directory;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('shows_cache_test');
  });

  tearDown(() {
    directory.deleteSync(recursive: true);
  });

  test('writes the list with a timestamp and reads both back', () async {
    final savedAt = DateTime.utc(2026, 12, 6, 10);
    final cache = FileShowsCache(directory, clock: () => savedAt);
    await cache.write([
      Show.fromJson(showJson(1)),
      Show.fromJson(showJson(2)),
    ]);
    final cached = await cache.read();
    expect(cached?.shows.map((show) => show.id), [1, 2]);
    expect(cached?.savedAt, savedAt);
  });

  test('reads null when nothing was saved yet', () async {
    expect(await FileShowsCache(directory).read(), isNull);
  });

  test('a corrupted file reads as null instead of crashing', () async {
    File('${directory.path}/${FileShowsCache.fileName}')
        .writeAsStringSync('this is not json');
    expect(await FileShowsCache(directory).read(), isNull);
  });

  test('a file with a wrong field type reads as null', () async {
    File('${directory.path}/${FileShowsCache.fileName}').writeAsStringSync(
      '{"savedAt": "2026-12-06T10:00:00.000Z", "shows": [{"id": "x"}]}',
    );
    expect(await FileShowsCache(directory).read(), isNull);
  });
}
