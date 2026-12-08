import 'package:flutter/foundation.dart' show immutable;
import 'package:watchlog/core/api/json.dart';

/// Nested object `image` of a TVMaze show. It is null when a show has no poster.
@immutable
class ShowImage {
  const ShowImage({this.medium, this.original});

  /// Plain `http://` is blocked by Android and iOS by default, so URLs are
  /// upgraded to `https://` when they are read.
  factory ShowImage.fromJson(Map<String, Object?> json) {
    return ShowImage(
      medium: _secure(Json.stringOrNull(json, 'medium')),
      original: _secure(Json.stringOrNull(json, 'original')),
    );
  }

  final String? medium;
  final String? original;

  Map<String, Object?> toJson() => {'medium': medium, 'original': original};

  ShowImage copyWith({String? medium, String? original}) {
    return ShowImage(
      medium: medium ?? this.medium,
      original: original ?? this.original,
    );
  }

  static String? _secure(String? url) =>
      url?.replaceFirst('http://', 'https://');
}
