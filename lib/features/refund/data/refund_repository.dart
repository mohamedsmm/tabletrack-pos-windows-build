import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import '../../../core/money.dart';
import '../domain/models.dart';

class RefundRepository {
  RefundRepository(this._api);

  final ApiClient _api;

  Future<List<RefundReason>> reasons() async {
    final data = await _api.get('/pos/refund-reasons');
    return asMapList(data).map(RefundReason.fromJson).toList();
  }

  Future<List<RefundablePayment>> refundablePayments(int orderId) async {
    final data = await _api.get('/pos/orders/$orderId/refundable-payments');
    return asMapList(data).map(RefundablePayment.fromJson).toList();
  }

  Future<List<ReturnableItem>> returnableItems(int orderId) async {
    final data = await _api.get('/pos/orders/$orderId/returnable-items');
    // The list sits under items, next to the order number and can_return_items.
    return asMapList(asMap(data)['items']).map(ReturnableItem.fromJson).toList();
  }

  Future<void> refundPayment({
    required int paymentId,
    required int reasonId,
    required String type,
    required Money amount,
    String? partialType,
    String? notes,
    String? approvalToken,
  }) =>
      _api.post(
        '/pos/payments/$paymentId/refund',
        body: {
          'refund_reason_id': reasonId,
          'refund_type': type,
          if (partialType != null) 'partial_refund_type': partialType,
          'amount': amount.toApi(),
          if (notes != null) 'notes': notes,
          if (approvalToken != null) 'approval_token': approvalToken,
        },
        withMachine: true,
      );

  Future<void> returnItems({
    required int orderId,
    required List<({int orderItemId, int quantity})> items,
    required int reasonId,
    required String method,
    int? paymentId,
    String? notes,
    String? approvalToken,
  }) =>
      _api.post(
        '/pos/orders/$orderId/return-items',
        body: {
          'items': [
            for (final item in items)
              {'order_item_id': item.orderItemId, 'quantity': item.quantity}
          ],
          'refund_reason_id': reasonId,
          'method': method,
          if (paymentId != null) 'payment_id': paymentId,
          if (notes != null) 'notes': notes,
          if (approvalToken != null) 'approval_token': approvalToken,
        },
        withMachine: true,
      );

  Future<List<RefundRecord>> list({int? orderId}) async {
    final data = await _api.get('/pos/refunds', query: {
      if (orderId != null) 'order_id': orderId,
    });
    final map = asMap(data);
    final rows = map['data'] ?? data;
    return asMapList(rows).map(RefundRecord.fromJson).toList();
  }
}
