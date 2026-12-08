import 'package:flutter/foundation.dart' show immutable;
import 'package:watchlog/core/api/json.dart';

/// Nested object `schedule` of a TVMaze show: air time and weekdays.
@immutable
class ShowSchedule {
  const ShowSchedule({this.time = '', this.days = const []});

  factory ShowSchedule.fromJson(Map<String, Object?> json) {
    return ShowSchedule(
      time: Json.stringOrNull(json, 'time') ?? '',
      days: Json.stringList(json, 'days'),
    );
  }

  final String time;
  final List<String> days;

  Map<String, Object?> toJson() => {'time': time, 'days': days};

  ShowSchedule copyWith({String? time, List<String>? days}) {
    return ShowSchedule(time: time ?? this.time, days: days ?? this.days);
  }
}
