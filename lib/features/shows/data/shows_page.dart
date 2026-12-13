import 'package:flutter/foundation.dart' show immutable;
import 'package:watchlog/features/shows/models/show.dart';

@immutable
class ShowsPage {
  const ShowsPage({
    required this.shows,
    this.hasMore = false,
    this.fromCache = false,
    this.cachedAt,
  });

  final List<Show> shows;
  final bool hasMore;
  final bool fromCache;
  final DateTime? cachedAt;
}
