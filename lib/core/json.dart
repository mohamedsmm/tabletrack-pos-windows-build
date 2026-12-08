import 'money.dart';

/// The API is not consistent about key names or number formats, so every model
/// reads its fields through these helpers instead of casting directly.
int? asInt(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  final text = value.toString().trim();
  if (text.isEmpty) return null;
  return int.tryParse(text) ?? double.tryParse(text)?.toInt();
}

String? asString(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

bool asBool(Object? value, {bool fallback = false}) {
  if (value == null) return fallback;
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = value.toString().toLowerCase();
  return text == 'true' || text == '1' || text == 'yes';
}

Money asMoney(Object? value) => Money.fromJson(value);

DateTime? asDate(Object? value) {
  final text = asString(value);
  if (text == null) return null;
  return DateTime.tryParse(text)?.toLocal();
}

List<Map<String, dynamic>> asMapList(Object? value) {
  // Some endpoints answer {success, message, data:[...]}. Read the list inside.
  if (value is Map && value['data'] != null) return asMapList(value['data']);
  if (value is List) {
    return value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }
  if (value is Map) {
    return value.entries
        .where((e) => e.value is Map)
        .map((e) => {'id': e.key, ...Map<String, dynamic>.from(e.value as Map)})
        .toList();
  }
  // Growable, so callers can append to what they parsed.
  return [];
}

Map<String, dynamic> asMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

/// First non-empty value among several possible key names.
Object? pick(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value != null && value.toString().trim().isNotEmpty) return value;
  }
  return null;
}

String localizedName(Map<String, dynamic> json, List<String> keys) {
  final direct = asString(pick(json, keys));
  if (direct != null) return direct;
  final translations = json['translations'];
  if (translations is List) {
    for (final entry in translations) {
      if (entry is Map) {
        final name = asString(pick(Map<String, dynamic>.from(entry), ['name', 'value', 'title']));
        if (name != null) return name;
      }
    }
  }
  return '';
}
