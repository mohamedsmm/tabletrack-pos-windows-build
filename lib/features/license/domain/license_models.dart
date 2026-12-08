import '../../../core/json.dart';

/// The licence as the server states it. Pure data: no Flutter, no HTTP.
///
/// `/platform/license` sends `expires_at` and `server_time` as ISO-8601 text,
/// while the signed payload inside the token carries epoch seconds, so the
/// dates here are read through [licenseDate] which accepts both.
class LicenseSnapshot {
  const LicenseSnapshot({
    required this.state,
    this.expiresAt,
    this.graceDays = 0,
    this.posEnabled = true,
    this.packageName,
    this.token,
    this.serverTime,
    this.error,
  });

  final String state;
  final DateTime? expiresAt;
  final int graceDays;
  final bool posEnabled;
  final String? packageName;
  final String? token;
  final DateTime? serverTime;
  final String? error;

  bool get isLocked => state == 'locked';
  bool get isGrace => state == 'grace';
  bool get isExpiringSoon => state == 'expiring_soon';
  bool get isUnknown => state == 'unknown';

  String get stateLabel => switch (state) {
        'active' => 'نشط',
        'expiring_soon' => 'ينتهي قريبًا',
        'grace' => 'فترة سماح',
        'locked' => 'متوقف',
        'unknown' => 'غير معروف',
        _ => state,
      };

  factory LicenseSnapshot.fromJson(Map<String, dynamic> json) => LicenseSnapshot(
        state: asString(pick(json, ['state'])) ?? 'active',
        expiresAt: licenseDate(pick(json, ['expires_at'])),
        graceDays: asInt(pick(json, ['grace_days'])) ?? 0,
        posEnabled: asBool(pick(json, ['pos_enabled']), fallback: true),
        packageName: asString(pick(json, ['package', 'package_name'])),
        token: asString(pick(json, ['token'])),
        serverTime: licenseDate(pick(json, ['server_time'])),
      );

  static LicenseSnapshot unknown(String error) => LicenseSnapshot(
        state: 'unknown',
        graceDays: 0,
        posEnabled: false,
        error: error,
      );
}

/// Reads a date that may arrive as ISO-8601 text or as epoch seconds.
DateTime? licenseDate(Object? value) {
  final seconds = asInt(value);
  if (seconds != null && seconds > 1000000) {
    return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true).toLocal();
  }
  return asDate(value);
}
