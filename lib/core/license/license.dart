import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../config/app_config.dart';

/// The signed licence payload. Times are Unix seconds, as the server sends them.

/// Accepts both the standard and the URL-safe base64 alphabet: the server and
/// older tokens do not always agree, and a mismatch here would look like a
/// forged licence.
Uint8List _decodeSegment(String raw) {
  final normalized =
      base64.normalize(raw.replaceAll('-', '+').replaceAll('_', '/'));
  return base64.decode(normalized);
}

class LicensePayload {
  const LicensePayload({
    required this.version,
    required this.restaurantId,
    required this.machine,
    required this.state,
    required this.package,
    required this.expiresAt,
    required this.graceDays,
    required this.validUntil,
    required this.issuedAt,
    this.restaurantName,
  });

  final int version;
  final int restaurantId;
  final String? machine;
  final String state;
  final String? package;
  final int expiresAt;
  final int graceDays;
  final int validUntil;
  final int issuedAt;
  final String? restaurantName;

  static LicensePayload? fromJson(Map<String, dynamic> json) {
    final restaurantId = (json['restaurant_id'] as num?)?.toInt();
    final issuedAt = (json['issued_at'] as num?)?.toInt();
    if (restaurantId == null || issuedAt == null) return null;
    return LicensePayload(
      version: (json['v'] as num?)?.toInt() ?? 1,
      restaurantId: restaurantId,
      machine: json['machine']?.toString(),
      state: json['state']?.toString() ?? 'active',
      package: json['package']?.toString(),
      expiresAt: (json['expires_at'] as num?)?.toInt() ?? 0,
      graceDays: (json['grace_days'] as num?)?.toInt() ?? 0,
      validUntil: (json['valid_until'] as num?)?.toInt() ?? 0,
      issuedAt: issuedAt,
      restaurantName: json['restaurant_name']?.toString(),
    );
  }

  DateTime get expiresOn =>
      DateTime.fromMillisecondsSinceEpoch(expiresAt * 1000);
  DateTime get validUntilDate =>
      DateTime.fromMillisecondsSinceEpoch(validUntil * 1000);
  DateTime get issuedAtDate => DateTime.fromMillisecondsSinceEpoch(issuedAt * 1000);

  /// Days left in the grace window, for the "متقي 4 من 7 أيام" bar.
  int daysLeft(DateTime now) {
    final diff = validUntilDate.difference(now).inHours;
    return diff <= 0 ? 0 : (diff / 24).ceil();
  }

  bool get isExpiringSoon => state == 'expiring_soon' || state == 'grace';
}

/// Why the licence was refused. Every reason is a rule from the build guide.
enum LicenseVerdict {
  valid,
  malformed,
  badSignature,
  wrongRestaurant,
  wrongMachine,
  clockRollback,
  expired,
  locked,
}

class LicenseCheck {
  const LicenseCheck(this.verdict, {this.payload, this.message});

  final LicenseVerdict verdict;
  final LicensePayload? payload;
  final String? message;

  bool get ok => verdict == LicenseVerdict.valid;
}

class LicenseService {
  const LicenseService();

  /// Verifies the signature over the *encoded payload text exactly as sent*,
  /// then decodes it. Rebuilding the JSON before verifying would break it.
  Future<LicensePayload?> verify(String token, {String? publicKey}) async {
    final parts = token.trim().split('.');
    if (parts.length != 2) return null;

    final signature = _decodeSegment(parts[1]);
    final key = SimplePublicKey(
      base64.decode(publicKey ?? AppConfig.licensePublicKey),
      type: KeyPairType.ed25519,
    );
    final valid = await Ed25519().verify(
      utf8.encode(parts[0]),
      signature: Signature(signature, publicKey: key),
    );
    if (!valid) return null;

    final decoded = jsonDecode(utf8.decode(_decodeSegment(parts[0])));
    if (decoded is! Map<String, dynamic>) return null;
    return LicensePayload.fromJson(decoded);
  }

  /// Applies the device rules on top of a verified token.
  LicenseCheck check({
    required LicensePayload payload,
    required int? restaurantId,
    required String? machinePublicId,
    required DateTime now,
    DateTime? lastSeenServerTime,
    int? newestIssuedAt,
  }) {
    if (restaurantId != null && payload.restaurantId != restaurantId) {
      return const LicenseCheck(
        LicenseVerdict.wrongRestaurant,
        message: 'الترخيص يخص مطعمًا آخر.',
      );
    }
    if (payload.machine != null &&
        machinePublicId != null &&
        payload.machine != machinePublicId) {
      return const LicenseCheck(
        LicenseVerdict.wrongMachine,
        message: 'الترخيص يخص جهازًا آخر.',
      );
    }
    if (newestIssuedAt != null && payload.issuedAt < newestIssuedAt) {
      return const LicenseCheck(
        LicenseVerdict.malformed,
        message: 'الترخيص أقدم من الترخيص المحفوظ.',
      );
    }
    // Clock rollback: a device clock moved behind the last server time we saw.
    if (lastSeenServerTime != null &&
        now.isBefore(lastSeenServerTime.subtract(const Duration(minutes: 5)))) {
      return const LicenseCheck(
        LicenseVerdict.clockRollback,
        message: 'ساعة الجهاز رجعت إلى الخلف. اتصل بالإنترنت لتصحيح الترخيص.',
      );
    }
    if (payload.state == 'locked') {
      return LicenseCheck(
        LicenseVerdict.locked,
        payload: payload,
        message: 'الاشتراك موقوف.',
      );
    }
    // Zero: an offline plan with no end date, limited only by its renewal.
    if (payload.validUntil > 0 &&
        now.millisecondsSinceEpoch ~/ 1000 > payload.validUntil) {
      return LicenseCheck(
        LicenseVerdict.expired,
        payload: payload,
        message: 'انتهت صلاحية الترخيص على هذا الجهاز.',
      );
    }
    return LicenseCheck(LicenseVerdict.valid, payload: payload);
  }
}
