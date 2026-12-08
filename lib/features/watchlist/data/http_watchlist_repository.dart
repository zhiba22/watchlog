import 'package:watchlog/core/api/api_client.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/core/api/json.dart';
import 'package:watchlog/features/watchlist/data/watchlist_repository.dart';
import 'package:watchlog/features/watchlist/models/watch_entry.dart';

/// [WatchlistRepository] over the `entries` resource of the mock backend
/// (MockAPI.io or a local Mockoon). The base URL is in TEAM.md.
///
/// Expected answers: GET 200, POST 201, PUT 200, DELETE 200 or 204.
class HttpWatchlistRepository implements WatchlistRepository {
  HttpWatchlistRepository(this._api);

  static const String _path = '/entries';

  final ApiClient _api;

  @override
  Future<List<WatchEntry>> getAll() async {
    final raw = await _api.get(_path);
    try {
      return [
        for (final item in Json.asList(raw, 'entries'))
          WatchEntry.fromJson(Json.asMap(item, 'entry')),
      ];
    } on FormatException catch (e) {
      throw BadResponseException('entries: ${e.message}');
    }
  }

  @override
  Future<WatchEntry> getById(String id) async {
    return _parseOne(await _api.get('$_path/$id'));
  }

  @override
  Future<WatchEntry> create(WatchEntry entry) async {
    return _parseOne(await _api.post(_path, body: entry.toJson()));
  }

  @override
  Future<WatchEntry> update(WatchEntry entry) async {
    final id = entry.id;
    if (id == null) {
      throw ArgumentError.value(entry, 'entry', 'has no id yet, use create');
    }
    return _parseOne(await _api.put('$_path/$id', body: entry.toJson()));
  }

  @override
  Future<void> delete(String id) => _api.delete('$_path/$id');

  WatchEntry _parseOne(Object? raw) {
    try {
      return WatchEntry.fromJson(Json.asMap(raw, 'entry'));
    } on FormatException catch (e) {
      throw BadResponseException('entries: ${e.message}');
    }
  }
}
