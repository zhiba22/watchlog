import 'package:flutter/foundation.dart' show immutable;
import 'package:watchlog/features/shows/models/show.dart';

@immutable
class CachedShows {
  const CachedShows({required this.shows, required this.savedAt});

  final List<Show> shows;
  final DateTime savedAt;
}
