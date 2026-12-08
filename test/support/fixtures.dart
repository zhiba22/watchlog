import 'dart:convert';

import 'package:http/http.dart' as http;

/// A TVMaze-shaped show with every nested object filled in.
Map<String, Object?> showJson(int id, {String? name}) => {
      'id': id,
      'name': name ?? 'Show $id',
      'genres': ['Drama'],
      'status': 'Running',
      'premiered': '2020-05-01',
      'rating': {'average': 8.1},
      'schedule': {
        'time': '21:00',
        'days': ['Monday'],
      },
      'network': {
        'name': 'HBO',
        'country': {'name': 'United States'},
      },
      'image': {
        'medium': 'https://static.tvmaze.com/m$id.jpg',
        'original': 'https://static.tvmaze.com/o$id.jpg',
      },
      'officialSite': 'https://example.com/$id',
      'summary': '<p>Summary $id</p>',
    };

/// A MockAPI-shaped entry. `rating` is an int on purpose: numbers are read as
/// `num` and converted.
Map<String, Object?> entryJson({
  String id = '1',
  int showId = 1,
  String status = 'watching',
}) =>
    {
      'id': id,
      'showId': showId,
      'showName': 'Show $showId',
      'status': status,
      'episodesWatched': 3,
      'totalEpisodes': 10,
      'rating': 8,
      'review': 'Good',
      'platform': 'Netflix',
      'startedAt': '2026-11-01T00:00:00.000',
    };

http.Response jsonResponse(Object? body, [int status = 200]) {
  return http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );
}
