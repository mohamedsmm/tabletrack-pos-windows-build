import '../../../core/json.dart';

/// A pairing request the till opened: it shows [qrPayload] and polls with [secret].
class PairRequest {
  const PairRequest({
    required this.uuid,
    required this.secret,
    required this.challenge,
    required this.qrPayload,
    this.expiresAt,
  });

  final String uuid;

  /// Travels in the `X-Pair-Secret` header and dies after the first reveal.
  final String secret;
  final String challenge;
  final String qrPayload;
  final DateTime? expiresAt;

  factory PairRequest.fromJson(Map<String, dynamic> json) => PairRequest(
    uuid: asString(pick(json, ['request_uuid', 'uuid'])) ?? '',
    secret: asString(pick(json, ['pair_secret', 'join_secret'])) ?? '',
    challenge: asString(json['challenge']) ?? '',
    qrPayload: asString(json['qr_payload']) ?? '',
    expiresAt: DateTime.tryParse(asString(json['expires_at']) ?? ''),
  );
}

/// What the owner decided, and the device token once he approved.
class PairStatus {
  const PairStatus({
    required this.status,
    this.deviceToken,
    this.branchId,
    this.branchName,
    this.deviceName,
    this.devicePublicId,
  });

  final String status;
  final String? deviceToken;
  final int? branchId;
  final String? branchName;
  final String? deviceName;

  /// The till names its offline orders after this.
  final String? devicePublicId;

  bool get isApproved => status == 'approved';
  bool get isPending => status == 'pending';

  factory PairStatus.fromJson(Map<String, dynamic> json) {
    final branch = json['branch'] is Map ? asMap(json['branch']) : const <String, dynamic>{};
    final device = json['device'] is Map ? asMap(json['device']) : const <String, dynamic>{};

    return PairStatus(
      status: asString(json['status']) ?? 'pending',
      deviceToken: asString(json['device_token']),
      branchId: asInt(branch['id']),
      branchName: asString(branch['name']),
      deviceName: asString(device['name']),
      devicePublicId: asString(device['public_id']),
    );
  }
}
