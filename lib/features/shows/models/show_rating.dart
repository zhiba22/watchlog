import 'package:flutter/foundation.dart' show immutable;
import 'package:watchlog/core/api/json.dart';

@immutable
class ShowRating {
  const ShowRating({this.average});

  factory ShowRating.fromJson(Map<String, Object?> json) {
    return ShowRating(average: Json.doubleOrNull(json, 'average'));
  }

  final double? average;

  Map<String, Object?> toJson() => {'average': average};

  ShowRating copyWith({double? average}) {
    return ShowRating(average: average ?? this.average);
  }
}
