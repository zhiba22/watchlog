import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:watchlog/core/api/json.dart';
import 'package:watchlog/features/shows/data/cached_shows.dart';
import 'package:watchlog/features/shows/data/shows_cache.dart';
import 'package:watchlog/features/shows/models/show.dart';

/// [ShowsCache] in a JSON file. Pass the directory from
/// `getApplicationDocumentsDirectory()`: a cache the user relies on offline
/// must not live in the temporary directory (R30, R32).
///
/// The file holds `{"savedAt": "<UTC ISO time>", "shows": [...]}`, so the age
/// of the cache can be shown later.
class FileShowsCache implements ShowsCache {
  FileShowsCache(Directory directory, {DateTime Function()? clock})
      : _file = File('${directory.path}/$fileName'),
        _clock = clock ?? DateTime.now;

  static const String fileName = 'shows_cache.json';

  final File _file;
  final DateTime Function() _clock;

  @override
  Future<CachedShows?> read() async {
    try {
      if (!await _file.exists()) return null;
      final decoded =
          Json.asMap(jsonDecode(await _file.readAsString()), 'shows cache');
      final savedAt = Json.date(decoded, 'savedAt');
      final items = Json.asList(decoded['shows'], 'shows cache');
      return CachedShows(
        shows: [
          for (final item in items)
            Show.fromJson(Json.asMap(item, 'cached show')),
        ],
        savedAt: savedAt,
      );
    } on FileSystemException catch (e) {
      developer.log('cache read failed: ${e.message}', name: 'cache');
      return null;
    } on FormatException catch (e) {
      developer.log('cache is corrupted: ${e.message}', name: 'cache');
      return null;
    }
  }

  @override
  Future<void> write(List<Show> shows) async {
    final payload = {
      'savedAt': _clock().toUtc().toIso8601String(),
      'shows': [for (final show in shows) show.toJson()],
    };
    try {
      await _file.writeAsString(jsonEncode(payload));
    } on FileSystemException catch (e) {
      developer.log('cache write failed: ${e.message}', name: 'cache');
    }
  }
}
