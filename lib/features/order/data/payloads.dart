import '../../../core/money.dart';

/// Body for `POST /pos/orders/{id}/pay`.
Map<String, dynamic> paymentPayload({
  required int orderId,
  required Money amount,
  required String method,
  required String uuid,
  DateTime? at,
}) => {
  'order_id': orderId,
  'amount': amount.toApi(),
  'method': method,
  'uuid': uuid,
  // The server stamps the payment with the order's own sale time.
  if (at != null) 'date_time': at.toUtc().toIso8601String(),
};

/// Body for `POST /pos/orders/{id}/kot`.
Map<String, dynamic> kotPayload({
  required int orderId,
  required String uuid,
  List<int>? itemIds,
  String? note,
  int? kitchenPlaceId,
}) => {
  'order_id': orderId,
  if (itemIds != null && itemIds.isNotEmpty) 'order_item_ids': itemIds,
  if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
  if (kitchenPlaceId != null) 'kitchen_place_id': kitchenPlaceId,
  'uuid': uuid,
};
