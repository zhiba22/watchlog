import 'package:flutter/foundation.dart' show immutable;
import 'package:watchlog/core/api/json.dart';
import 'package:watchlog/features/shows/models/show_image.dart';
import 'package:watchlog/features/shows/models/show_network.dart';
import 'package:watchlog/features/shows/models/show_rating.dart';
import 'package:watchlog/features/shows/models/show_schedule.dart';

/// A TV show from the TVMaze catalogue (read-only).
///
/// Nested objects: `rating`, `schedule`, `network`, `image`, each parsed by its
/// own `fromJson`. Nullable in the JSON, so `T?` here: `premiered`, `network`,
/// `image`, `officialSite`, `summary`.
@immutable
class Show {
  const Show({
    required this.id,
    required this.name,
    this.genres = const [],
    this.status = 'Unknown',
    this.premiered,
    this.rating = const ShowRating(),
    this.schedule = const ShowSchedule(),
    this.network,
    this.image,
    this.officialSite,
    this.summary,
  });

  factory Show.fromJson(Map<String, Object?> json) {
    final ratingJson = Json.mapOrNull(json, 'rating');
    final scheduleJson = Json.mapOrNull(json, 'schedule');
    final networkJson = Json.mapOrNull(json, 'network');
    final imageJson = Json.mapOrNull(json, 'image');
    return Show(
      id: Json.integer(json, 'id'),
      name: Json.string(json, 'name'),
      genres: Json.stringList(json, 'genres'),
      status: Json.stringOrNull(json, 'status') ?? 'Unknown',
      premiered: Json.dateOrNull(json, 'premiered'),
      rating: ratingJson == null
          ? const ShowRating()
          : ShowRating.fromJson(ratingJson),
      schedule: scheduleJson == null
          ? const ShowSchedule()
          : ShowSchedule.fromJson(scheduleJson),
      network: networkJson == null ? null : ShowNetwork.fromJson(networkJson),
      image: imageJson == null ? null : ShowImage.fromJson(imageJson),
      officialSite: Json.stringOrNull(json, 'officialSite'),
      summary: Json.stringOrNull(json, 'summary'),
    );
  }

  final int id;
  final String name;
  final List<String> genres;
  final String status;
  final DateTime? premiered;
  final ShowRating rating;
  final ShowSchedule schedule;
  final ShowNetwork? network;
  final ShowImage? image;
  final String? officialSite;

  /// HTML as TVMaze sends it. Show [plainSummary] on screen.
  final String? summary;

  /// The year the show premiered, or null when TVMaze does not know it.
  int? get premiereYear => premiered?.year;

  /// [summary] without HTML tags, computed here and not in `build` (R16).
  String get plainSummary {
    final raw = summary;
    if (raw == null) return '';
    return raw
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .trim();
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'genres': genres,
        'status': status,
        'premiered': premiered?.toIso8601String(),
        'rating': rating.toJson(),
        'schedule': schedule.toJson(),
        'network': network?.toJson(),
        'image': image?.toJson(),
        'officialSite': officialSite,
        'summary': summary,
      };

  /// A nullable field cannot be reset to null with this copyWith. The catalogue
  /// is read-only, so the app never needs to.
  Show copyWith({
    int? id,
    String? name,
    List<String>? genres,
    String? status,
    DateTime? premiered,
    ShowRating? rating,
    ShowSchedule? schedule,
    ShowNetwork? network,
    ShowImage? image,
    String? officialSite,
    String? summary,
  }) {
    return Show(
      id: id ?? this.id,
      name: name ?? this.name,
      genres: genres ?? this.genres,
      status: status ?? this.status,
      premiered: premiered ?? this.premiered,
      rating: rating ?? this.rating,
      schedule: schedule ?? this.schedule,
      network: network ?? this.network,
      image: image ?? this.image,
      officialSite: officialSite ?? this.officialSite,
      summary: summary ?? this.summary,
    );
  }
}
