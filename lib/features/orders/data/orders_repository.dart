import '../../../core/api/api_client.dart';

import 'package:uuid/uuid.dart';

import '../../../core/json.dart';
import '../../kitchen/domain/models.dart';
import '../domain/models.dart';

class OrdersRepository {
  OrdersRepository(this._api);

  final ApiClient _api;

  Future<List<PosOrder>> list({
    String? status,
    DateTime? from,
    DateTime? to,
    String? search,
    String? billingStatus,
    int limit = 50,
  }) async {
    final data = await _api.get(
      '/pos/orders',
      query: {
        if (status != null && status.isNotEmpty) 'status': status,
        if (from != null) 'date_from': _date(from),
        if (to != null) 'date_to': _date(to),
        if (search != null && search.isNotEmpty) 'search': search,
        if (billingStatus != null && billingStatus.isNotEmpty)
          'billing_status': billingStatus,
        'limit': limit,
      },
    );
    final rows = data is Map && data['data'] is List
        ? data['data'] as List
        : data;
    return asMapList(rows).map(PosOrder.fromJson).toList();
  }

  /// The id of the payment row the server recorded for this order. The cashier
  /// reads this number back when the drawer is checked, so it has to come from
  /// the server; null when the server does not report one.
  Future<int?> paymentId(int orderId) async {
    try {
      final data = await _api.get('/pos/orders/$orderId/refundable-payments');
      final payload = data is Map && data['data'] is Map ? data['data'] : data;
      final payments = payload is Map ? payload['payments'] : null;
      final rows = asMapList(payments);
      if (rows.isEmpty) return null;
      final id = rows.last['id'];
      return id is int ? id : int.tryParse('$id');
    } catch (_) {
      return null;
    }
  }

  Future<PosOrder> get(int id) async =>
      PosOrder.fromJson(asMap(await _api.get('/pos/orders/$id')));

  /// The kitchen tickets of one order, for the detail panel.
  Future<List<Kot>> kots(int id) async {
    final data = await _api.get('/pos/orders/$id/kots');
    final rows = data is Map && data['data'] is List
        ? data['data'] as List
        : data;
    return asMapList(rows).map(Kot.fromJson).toList();
  }

  /// Moves the service axis. The value must be one of `service_allowed_next`
  /// verbatim; the server answers 422 with its own allowed list when it is not.
  Future<void> updateServiceStatus(int id, String serviceStatus) => _api.post(
    '/pos/orders/$id/status',
    body: {'service_status': serviceStatus},
  );

  @Deprecated('Send the service axis by name: updateServiceStatus')
  Future<void> updateStatus(int id, String status) =>
      updateServiceStatus(id, status);

  /// Sends a kitchen ticket. The uuid makes a retry idempotent: the server
  /// answers 201 the first time and 200 with the same ticket after that.
  Future<dynamic> createKot(
    int id, {
    List<int>? itemIds,
    String? note,
    int? kitchenPlaceId,
    String? uuid,
  }) => _api.post(
    '/pos/orders/$id/kot',
    body: {
      if (itemIds != null && itemIds.isNotEmpty) 'order_item_ids': itemIds,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      if (kitchenPlaceId != null) 'kitchen_place_id': kitchenPlaceId,
      'uuid': uuid ?? const Uuid().v4(),
    },
  );

  String _date(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}
