import '../../../core/json.dart';

/// The policy the owner set for this branch, as `/pos/policies` reports it.
///
/// The three original keys keep their meaning; the rest arrived with the owner app and a
/// till that predates them simply never reads them.
class PosPolicy {
  const PosPolicy({
    this.discountLimitPercent,
    this.approvalWaitMinutes = 5,
    this.refundRequiresApproval = true,
    this.cancelPaidRequiresApproval = true,
    this.offlineFirst = false,
    this.actions = const [],
  });

  /// Above this percent the till must ask. Null means the owner never set a limit.
  final double? discountLimitPercent;
  final int approvalWaitMinutes;
  final bool refundRequiresApproval;
  final bool cancelPaidRequiresApproval;
  final bool offlineFirst;
  final List<String> actions;

  factory PosPolicy.fromJson(Map<String, dynamic> json) => PosPolicy(
    discountLimitPercent: (json['discount_limit_percent'] as num?)?.toDouble(),
    approvalWaitMinutes: asInt(json['approval_wait_minutes']) ?? 5,
    refundRequiresApproval: asBool(
      json['refund_requires_approval'],
      fallback: true,
    ),
    cancelPaidRequiresApproval: asBool(
      json['cancel_paid_requires_approval'],
      fallback: true,
    ),
    offlineFirst: asBool(json['offline_first']),
    actions:
        (json['approval_actions'] as List?)
            ?.map((value) => value.toString())
            .toList(growable: false) ??
        const [],
  );

  /// Whether a discount of [percent] needs the owner.
  bool discountNeedsApproval(double percent) {
    final limit = discountLimitPercent;
    if (limit == null) return true;
    return percent > limit;
  }

  /// Whether the action needs the owner at all, regardless of amount.
  bool actionNeedsApproval(String action) => switch (action) {
    'discount' => true,
    'refund' => refundRequiresApproval,
    'cancel_paid' => cancelPaidRequiresApproval,
    'void_item' => true,
    _ => true,
  };
}

enum ApprovalStatus { pending, approved, rejected, expired, cancelled }

/// One request the till sent to the owner and is waiting on.
class ApprovalRequest {
  const ApprovalRequest({
    required this.uuid,
    required this.status,
    this.id,
    this.expiresAt,
    this.approvalToken,
    this.decisionNote,
  });

  final String uuid;
  final ApprovalStatus status;
  final int? id;
  final DateTime? expiresAt;

  /// The token the till hands to the operation once the owner approves.
  final String? approvalToken;
  final String? decisionNote;

  bool get isPending => status == ApprovalStatus.pending;
  bool get isApproved => status == ApprovalStatus.approved;

  factory ApprovalRequest.fromJson(Map<String, dynamic> json) => ApprovalRequest(
    uuid: asString(json['uuid']) ?? '',
    id: asInt(json['id']),
    status: _status(asString(json['status'])),
    expiresAt: DateTime.tryParse(asString(json['expires_at']) ?? ''),
    approvalToken: asString(json['approval_token']),
    decisionNote: asString(json['decision_note']),
  );

  static ApprovalStatus _status(String? raw) {
    for (final value in ApprovalStatus.values) {
      if (value.name == raw) return value;
    }
    return ApprovalStatus.pending;
  }
}
