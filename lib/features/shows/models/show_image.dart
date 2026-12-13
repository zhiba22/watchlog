import 'package:flutter/foundation.dart' show immutable;
import 'package:watchlog/core/api/json.dart';

@immutable
class ShowImage {
  const ShowImage({this.medium, this.original});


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
