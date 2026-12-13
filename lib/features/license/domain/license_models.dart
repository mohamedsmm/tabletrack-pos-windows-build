import '../../../core/json.dart';
import '../../../core/license/license.dart';

/// The licence as the server states it. Pure data: no Flutter, no HTTP.
///
/// `/platform/license` sends `expires_at` and `server_time` as ISO-8601 text,
/// while the signed payload inside the token carries epoch seconds, so the
/// dates here are read through [licenseDate] which accepts both.
const accountSuspendedReason = 'حساب المطعم موقوف من الإدارة. يرجى التواصل مع الدعم.';

class LicenseSnapshot {
  const LicenseSnapshot({
    required this.state,
    this.expiresAt,
    this.graceDays = 0,
    this.posEnabled = true,
    this.packageName,
    this.token,
    this.serverTime,
    this.machinesLimit,
    this.machinesUsed,
    this.cardPayment = false,
    this.error,
    this.lockedReason,
  });

  final String state;
  // account_suspended or plan_expired when the state is locked.
  final String? lockedReason;
  final DateTime? expiresAt;
  final int graceDays;
  final bool posEnabled;
  final String? packageName;
  final String? token;
  final DateTime? serverTime;

  /// The plan's device limit for the branch; null means no limit.
  final int? machinesLimit;
  final int? machinesUsed;

  /// The server takes plan payments by card.
  final bool cardPayment;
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
        machinesLimit: asInt(pick(json, ['machines_limit'])),
        machinesUsed: asInt(pick(json, ['machines_used'])),
        cardPayment: asBool(pick(json, ['card_payment'])),
        lockedReason: asString(pick(json, ['locked_reason'])),
      );

  static LicenseSnapshot unknown(String error) => LicenseSnapshot(
        state: 'unknown',
        graceDays: 0,
        posEnabled: false,
        error: error,
      );
}

class VerifiedLicense {
  const VerifiedLicense({
    required this.snapshot,
    this.payload,
    this.verdict,
    this.message,
  });

  final LicenseSnapshot snapshot;
  final LicensePayload? payload;
  final LicenseVerdict? verdict;
  final String? message;

  bool get signatureValid => payload != null;

  /// Why this till may not sell, or null when it may. Without a signed token
  /// (signing keys not set on the server) the server's own state decides.
  String? get blockReason {
    if (snapshot.isLocked && snapshot.lockedReason == 'account_suspended') return accountSuspendedReason;
    if (verdict == null) {
      return snapshot.isLocked ? 'الاشتراك موقوف. جدّد الباقة من لوحة التحكم.' : null;
    }
    if (verdict == LicenseVerdict.valid) return null;
    return message ?? 'الترخيص غير صالح على هذا الجهاز.';
  }
}

/// Reads a date that may arrive as ISO-8601 text or as epoch seconds.
DateTime? licenseDate(Object? value) {
  final seconds = asInt(value);
  if (seconds != null && seconds > 1000000) {
    return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true).toLocal();
  }
  return asDate(value);
}
