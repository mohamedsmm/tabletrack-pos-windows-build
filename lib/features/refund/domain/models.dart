import '../../../core/json.dart';
import '../../../core/money.dart';

class RefundReason {
  const RefundReason({required this.id, required this.reason});

  final int id;
  final String reason;

  factory RefundReason.fromJson(Map<String, dynamic> json) => RefundReason(
        id: asInt(pick(json, ['id'])) ?? 0,
        reason: asString(pick(json, ['reason', 'name'])) ?? '',
      );
}

class RefundablePayment {
  const RefundablePayment({
    required this.id,
    required this.amount,
    required this.method,
    required this.refundable,
    this.refundedAmount = Money.zero,
  });

  final int id;
  final Money amount;
  final String method;
  final bool refundable;
  final Money refundedAmount;

  factory RefundablePayment.fromJson(Map<String, dynamic> json) => RefundablePayment(
        id: asInt(pick(json, ['id', 'payment_id'])) ?? 0,
        amount: asMoney(pick(json, ['amount'])),
        method: asString(pick(json, ['method', 'payment_method'])) ?? 'cash',
        refundable: asBool(pick(json, ['refundable']), fallback: true),
        refundedAmount: asMoney(pick(json, ['refunded_amount', 'refunded'])),
      );
}

class ReturnableItem {
  const ReturnableItem({
    required this.orderItemId,
    required this.name,
    required this.quantity,
    required this.returned,
    required this.returnable,
    required this.unitRefund,
  });

  final int orderItemId;
  final String name;
  final int quantity;
  final int returned;
  final int returnable;
  final Money unitRefund;

  factory ReturnableItem.fromJson(Map<String, dynamic> json) => ReturnableItem(
        orderItemId: asInt(pick(json, ['order_item_id', 'id'])) ?? 0,
        name: localizedName(json, ['item_name', 'name']),
        quantity: asInt(pick(json, ['quantity'])) ?? 0,
        returned: asInt(pick(json, ['returned'])) ?? 0,
        returnable: asInt(pick(json, ['returnable'])) ?? 0,
        unitRefund: asMoney(pick(json, ['unit_refund'])),
      );
}

class RefundRecord {
  const RefundRecord({
    required this.id,
    required this.amount,
    required this.method,
    required this.reason,
    this.orderNumber,
    this.at,
    this.byName,
  });

  final int id;
  final Money amount;
  final String method;
  final String reason;
  final String? orderNumber;
  final DateTime? at;
  final String? byName;

  factory RefundRecord.fromJson(Map<String, dynamic> json) => RefundRecord(
        id: asInt(pick(json, ['id'])) ?? 0,
        amount: asMoney(pick(json, ['amount'])),
        method: asString(pick(json, ['method', 'refund_method'])) ?? 'cash',
        reason: asString(pick(json, ['reason', 'refund_reason'])) ?? '',
        orderNumber: asString(pick(json, ['order_number'])),
        at: asDate(pick(json, ['created_at', 'at'])),
        byName: asString(pick(json, ['user_name', 'by'])),
      );
}
