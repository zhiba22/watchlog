import 'package:flutter/foundation.dart' show ValueGetter, immutable;
import 'package:watchlog/core/api/json.dart';
import 'package:watchlog/features/watchlist/models/watch_status.dart';

/// One item of the user's collection, stored on the CRUD backend (10 fields).
///
/// [id] is null until the server has created the entry.
@immutable
class WatchEntry {
  const WatchEntry({
    this.id,
    required this.showId,
    required this.showName,
    required this.status,
    required this.episodesWatched,
    required this.platform,
    required this.startedAt,
    this.totalEpisodes,
    this.rating,
    this.review,
  });

  factory WatchEntry.fromJson(Map<String, Object?> json) {
    final rawStatus = Json.string(json, 'status');
    final status = WatchStatus.tryParse(rawStatus);
    if (status == null) {
      throw FormatException('field "status": unknown value "$rawStatus"');
    }
    return WatchEntry(
      id: Json.idOrNull(json, 'id'),
      showId: Json.integer(json, 'showId'),
      showName: Json.string(json, 'showName'),
      status: status,
      episodesWatched: Json.integer(json, 'episodesWatched'),
      totalEpisodes: Json.integerOrNull(json, 'totalEpisodes'),
      rating: Json.doubleOrNull(json, 'rating'),
      review: Json.stringOrNull(json, 'review'),
      platform: Json.string(json, 'platform'),
      startedAt: Json.date(json, 'startedAt'),
    );
  }

  final String? id;
  final int showId;
  final String showName;
  final WatchStatus status;
  final int episodesWatched;
  final int? totalEpisodes;
  final double? rating;
  final String? review;
  final String platform;
  final DateTime startedAt;

  /// True until the server has given the entry an id.
  bool get isNew => id == null;

  /// How far the user is, from 0.0 to 1.0, or null when the total is unknown.
  double? get progress {
    final total = totalEpisodes;
    if (total == null || total <= 0) return null;
    return (episodesWatched / total).clamp(0.0, 1.0).toDouble();
  }

  bool get isFinished {
    if (status == WatchStatus.completed) return true;
    final total = totalEpisodes;
    return total != null && total > 0 && episodesWatched >= total;
  }

  /// `id` is left out of the body of a new entry: the server assigns it.
  Map<String, Object?> toJson() => {
        if (id != null) 'id': id,
        'showId': showId,
        'showName': showName,
        'status': status.name,
        'episodesWatched': episodesWatched,
        'totalEpisodes': totalEpisodes,
        'rating': rating,
        'review': review,
        'platform': platform,
        'startedAt': startedAt.toIso8601String(),
      };

  /// The three nullable fields take a getter so they can be cleared:
  /// `entry.copyWith(rating: () => null)` removes the rating.
  WatchEntry copyWith({
    String? id,
    int? showId,
    String? showName,
    WatchStatus? status,
    int? episodesWatched,
    String? platform,
    DateTime? startedAt,
    ValueGetter<int?>? totalEpisodes,
    ValueGetter<double?>? rating,
    ValueGetter<String?>? review,
  }) {
    return WatchEntry(
      id: id ?? this.id,
      showId: showId ?? this.showId,
      showName: showName ?? this.showName,
      status: status ?? this.status,
      episodesWatched: episodesWatched ?? this.episodesWatched,
      platform: platform ?? this.platform,
      startedAt: startedAt ?? this.startedAt,
      totalEpisodes:
          totalEpisodes != null ? totalEpisodes() : this.totalEpisodes,
      rating: rating != null ? rating() : this.rating,
      review: review != null ? review() : this.review,
    );
  }
}
