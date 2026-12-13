import 'package:flutter/foundation.dart' show immutable;
import 'package:watchlog/features/shows/models/show.dart';
import 'package:watchlog/features/watchlist/models/watch_entry.dart';


@immutable
class WatchEntryView {
  const WatchEntryView({required this.entry, required this.show});

  final WatchEntry entry;
  final Show show;

  String get title => show.name;

  String? get posterUrl => show.image?.medium;

  String get networkLabel {
    final network = show.network;
    return network == null ? entry.platform : network.name;
  }

  String get progressLabel {
    final total = entry.totalEpisodes;
    return total == null
        ? '${entry.episodesWatched} watched'
        : '${entry.episodesWatched} / $total';
  }

  bool get isAiring => show.status == 'Running';
}
