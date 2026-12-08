import 'package:flutter/foundation.dart' show immutable;
import 'package:watchlog/features/shows/models/show.dart';

/// One answer of the shows repository.
///
/// [fromCache] is true when the network was unreachable and the last good list
/// was returned instead; the screen shows the stale banner only then (R30).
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
