/// Small readers for decoded JSON (R14).
///
/// Every reader names the field in its error. Repositories catch the
/// [FormatException] and turn it into a BadResponseException that says which
/// resource and which field were wrong (R15). Nothing here uses `!` or a raw
/// `as` cast.
abstract final class Json {
  static Map<String, Object?> asMap(Object? value, String what) {
    if (value is Map<String, Object?>) return value;
    throw FormatException('$what: expected an object, got ${_describe(value)}');
  }

  static List<Object?> asList(Object? value, String what) {
    if (value is List<Object?>) return value;
    throw FormatException('$what: expected a list, got ${_describe(value)}');
  }

  static String string(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is String) return value;
    throw _wrong(key, 'a string', value);
  }

  static String? stringOrNull(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is String) return value;
    throw _wrong(key, 'a string', value);
  }

  /// MockAPI sends ids as strings ("7"); other servers send numbers.
  static String? idOrNull(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is String) return value;
    if (value is num) return value.toString();
    throw _wrong(key, 'a string or a number', value);
  }

  /// A number is read as `num` and converted, so `8` and `8.0` both work.
  static int integer(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is num) return value.toInt();
    throw _wrong(key, 'a number', value);
  }

  static int? integerOrNull(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is num) return value.toInt();
    throw _wrong(key, 'a number', value);
  }

  static double? doubleOrNull(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is num) return value.toDouble();
    throw _wrong(key, 'a number', value);
  }

  static DateTime? dateOrNull(Map<String, Object?> map, String key) {
    final raw = stringOrNull(map, key);
    if (raw == null || raw.isEmpty) return null;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) {
      throw FormatException('field "$key": invalid date "$raw"');
    }
    return parsed;
  }

  static DateTime date(Map<String, Object?> map, String key) {
    final value = dateOrNull(map, key);
    if (value == null) throw _wrong(key, 'a date string', null);
    return value;
  }

  /// A missing or null list is an empty list.
  static List<String> stringList(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value == null) return const [];
    if (value is! List<Object?>) throw _wrong(key, 'a list', value);
    final result = <String>[];
    for (final item in value) {
      if (item is! String) throw _wrong(key, 'a list of strings', item);
      result.add(item);
    }
    return result;
  }

  static Map<String, Object?>? mapOrNull(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is Map<String, Object?>) return value;
    throw _wrong(key, 'an object', value);
  }

  static FormatException _wrong(String key, String expected, Object? got) {
    return FormatException(
        'field "$key": expected $expected, got ${_describe(got)}');
  }

  static String _describe(Object? value) =>
      value == null ? 'null' : value.runtimeType.toString();
}
