import 'package:watchlog/core/api/api_client.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/core/api/json.dart';
import 'package:watchlog/features/shows/data/shows_cache.dart';
import 'package:watchlog/features/shows/data/shows_page.dart';
import 'package:watchlog/features/shows/data/shows_repository.dart';
import 'package:watchlog/features/shows/models/show.dart';

/// [ShowsRepository] over the TVMaze API.
class HttpShowsRepository implements ShowsRepository {
  HttpShowsRepository(this._api, this._cache);

  final ApiClient _api;
  final ShowsCache _cache;

  @override
  Future<ShowsPage> getPage(int page) async {
    try {
      final raw = await _api.get('/shows', query: {'page': '$page'});
      final shows = _parseShows(raw);
      if (page == 0) await _cache.write(shows);
      return ShowsPage(shows: shows, hasMore: shows.isNotEmpty);
    } on NotFoundException {
      // TVMaze answers 404 for a page past the end of the catalogue.
      if (page > 0) return const ShowsPage(shows: []);
      rethrow;
    } on NoConnectionException {
      // Only the first page is cached: serving it for page 2 would be a lie.
      if (page > 0) rethrow;
      final cached = await _cache.read();
      if (cached == null) rethrow;
      return ShowsPage(
        shows: cached.shows,
        fromCache: true,
        cachedAt: cached.savedAt,
      );
    }
  }

  @override
  Future<ShowsPage> search(String query) async {
    final text = query.trim();
    if (text.isEmpty) return const ShowsPage(shows: []);
    final raw = await _api.get('/search/shows', query: {'q': text});
    try {
      final shows = <Show>[];
      for (final item in Json.asList(raw, 'search results')) {
        // Every search hit is {"score": 0.9, "show": {...}}.
        final hit = Json.asMap(item, 'search result');
        shows.add(Show.fromJson(Json.asMap(hit['show'], 'search result show')));
      }
      return ShowsPage(shows: shows);
    } on FormatException catch (e) {
      throw BadResponseException('shows: ${e.message}');
    }
  }

  @override
  Future<Show> getById(int id) async {
    final raw = await _api.get('/shows/$id');
    try {
      return Show.fromJson(Json.asMap(raw, 'show'));
    } on FormatException catch (e) {
      throw BadResponseException('shows: ${e.message}');
    }
  }

  List<Show> _parseShows(Object? raw) {
    try {
      return [
        for (final item in Json.asList(raw, 'shows'))
          Show.fromJson(Json.asMap(item, 'show')),
      ];
    } on FormatException catch (e) {
      throw BadResponseException('shows: ${e.message}');
    }
  }
}
