import '../../../core/json.dart';

class LicenseSnapshot {
  const LicenseSnapshot({
    required this.state,
    required this.expiresAt,
    required this.graceDays,
    required this.posEnabled,
    this.token,
    this.serverTime,
    this.error,
  });

  final String state;
  final DateTime? expiresAt;
  final int graceDays;
  final bool posEnabled;
  final String? token;
  final DateTime? serverTime;
  final String? error;

  bool get isLocked => state == 'locked';
  bool get isGrace => state == 'grace';
  bool get isExpiringSoon => state == 'expiring_soon';

  String get stateLabel => switch (state) {
        'active' => 'نشط',
        'expiring_soon' => 'ينتهي قريبًا',
        'grace' => 'فترة سماح',
        'locked' => 'متوقف',
        _ => state,
      };

  factory LicenseSnapshot.fromJson(Map<String, dynamic> json) => LicenseSnapshot(
        state: asString(pick(json, ['state'])) ?? 'active',
        expiresAt: DateTime.fromMillisecondsSinceEpoch(
          ((asInt(pick(json, ['expires_at'])) ?? 0) * 1000),
        ),
        graceDays: asInt(pick(json, ['grace_days'])) ?? 0,
        posEnabled: asBool(pick(json, ['pos_enabled']), fallback: true),
        token: asString(pick(json, ['token'])),
        serverTime: DateTime.fromMillisecondsSinceEpoch(
          ((asInt(pick(json, ['server_time'])) ?? 0) * 1000),
        ),
      );

  static LicenseSnapshot unknown(String error) => LicenseSnapshot(
        state: 'unknown',
        expiresAt: null,
        graceDays: 0,
        posEnabled: false,
        error: error,
      );
}
