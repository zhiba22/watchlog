import 'package:flutter/foundation.dart' show immutable;
import 'package:watchlog/features/shows/models/show.dart';

/// The last good list of shows and the moment it was saved.
@immutable
class CachedShows {
  const CachedShows({required this.shows, required this.savedAt});

  final List<Show> shows;
  final DateTime savedAt;
}
