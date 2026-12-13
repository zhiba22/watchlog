import 'package:flutter/foundation.dart' show immutable;
import 'package:watchlog/core/api/json.dart';

@immutable
class ShowNetwork {
  const ShowNetwork({required this.name, this.countryName});

  factory ShowNetwork.fromJson(Map<String, Object?> json) {
    final country = Json.mapOrNull(json, 'country');
    return ShowNetwork(
      name: Json.string(json, 'name'),
      countryName: country == null ? null : Json.stringOrNull(country, 'name'),
    );
  }

  final String name;
  final String? countryName;

  Map<String, Object?> toJson() => {
        'name': name,
        if (countryName != null) 'country': {'name': countryName},
      };

  ShowNetwork copyWith({String? name, String? countryName}) {
    return ShowNetwork(
      name: name ?? this.name,
      countryName: countryName ?? this.countryName,
    );
  }
}
