import 'package:flutter/foundation.dart' show immutable;
import 'package:watchlog/features/shows/models/show.dart';
import 'package:watchlog/features/watchlist/models/watch_entry.dart';

/// The join of both resources (F5): a collection entry together with its
/// catalogue show. The join lives in a model, not in `build`.
@immutable
class WatchEntryView {
  const WatchEntryView({required this.entry, required this.show});

  final WatchEntry entry;
  final Show show;

  /// The catalogue name wins: the name saved in the entry can be out of date.
  String get title => show.name;

  String? get posterUrl => show.image?.medium;

  /// The show's network, or the platform the user typed when TVMaze has none.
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

  /// Still on air according to the catalogue.
  bool get isAiring => show.status == 'Running';
}
