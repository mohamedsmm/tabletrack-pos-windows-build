import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/kv_cache.dart';

import 'package:uuid/uuid.dart';

import '../../../core/json.dart';
import '../../../core/sync/sync_service.dart';
import '../../kitchen/domain/models.dart';
import '../domain/models.dart';

/// One page of orders plus the server's own count for the current filter, so
/// a counter never shows the page size as if it were the total.
class OrderPage {
  const OrderPage(this.orders, this.total);

  final List<PosOrder> orders;
  final int total;
}

class OrdersRepository {
  OrdersRepository(this._api, [this._cache, this._sync]);

  final ApiClient _api;
  final KvCache? _cache;
  final SyncService? _sync;

  // With the sync service a dropped line queues the change instead of losing it; true when queued.
  Future<bool> _write(String method, String path, Map<String, dynamic> body, String label) async {
    final sync = _sync;
    if (sync != null) return sync.sendOrQueue(method, path, body: body, label: label);
    await (method == 'PUT' ? _api.put(path, body: body) : _api.post(path, body: body));
    return false;
  }

  // With a cache the screen opens on the last answer for the same filter.
  Future<dynamic> _get(String path, Map<String, dynamic> query, {bool raw = false}) {
    Future<dynamic> load() => _api.get(path, query: query, raw: raw);
    return _cache?.fetch('$path?${Uri(queryParameters: {
          for (final entry in query.entries) entry.key: '${entry.value}',
        }).query}', load) ??
        load();
  }

  /// The branch's real counts, straight from the server. The list routes only
  /// return one page, so counting the loaded rows gave every filter the page
  /// size instead of the number of orders.
  Future<OrderCounters> counters({DateTime? from, DateTime? to, int? operationalShiftId}) async {
    final data = await _get('/pos/orders/counters', {
      if (from != null) 'date_from': _date(from),
      if (to != null) 'date_to': _date(to),
      if (operationalShiftId != null) 'operational_shift_id': operationalShiftId,
    });
    final map = data is Map ? Map<String, dynamic>.from(data) : const <String, dynamic>{};
    final payload = map['data'] is Map
        ? Map<String, dynamic>.from(map['data'] as Map)
        : map;
    return OrderCounters.fromJson(payload);
  }

  Future<OrderPage> list({
    String? status,
    DateTime? from,
    DateTime? to,
    String? search,
    String? billingStatus,
    int? operationalShiftId,
    int limit = 50,
  }) async {
    final data = await _get('/pos/orders', raw: true, {
      if (operationalShiftId != null) 'operational_shift_id': operationalShiftId,
      if (status != null && status.isNotEmpty) 'status': status,
      if (from != null) 'date_from': _date(from),
      if (to != null) 'date_to': _date(to),
      if (search != null && search.isNotEmpty) 'search': search,
      if (billingStatus != null && billingStatus.isNotEmpty)
        'billing_status': billingStatus,
      'limit': limit,
    });
    final map = data is Map ? data : const {};
    final rows = map['data'] is List ? map['data'] as List : data;
    final list = asMapList(rows).map(PosOrder.fromJson).toList();
    final total = asInt(map['total']) ?? list.length;
    return OrderPage(list, total);
  }

  // The dashboard's operating shifts; an older server without the route has none to offer.
  Future<List<OperationalShift>> operationalShifts() async {
    try {
      final data = await _get('/pos/operational-shifts', const {});
      final rows = data is Map && data['data'] is List ? data['data'] : data;
      return asMapList(rows).map(OperationalShift.fromJson).toList();
    } on ApiException {
      return const [];
    }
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
      PosOrder.fromJson(asMap(await _get('/pos/orders/$id', const {})));

  /// The kitchen tickets of one order, for the detail panel.
  Future<List<Kot>> kots(int id) async {
    final data = await _get('/pos/orders/$id/kots', const {});
    final rows = data is Map && data['data'] is List
        ? data['data'] as List
        : data;
    return asMapList(rows).map(Kot.fromJson).toList();
  }

  /// Moves the service axis. The value must be one of `service_allowed_next`
  /// verbatim; the server answers 422 with its own allowed list when it is not.
  Future<bool> updateServiceStatus(int id, String serviceStatus) =>
      _write('POST', '/pos/orders/$id/status', {'service_status': serviceStatus}, 'تغيير حالة الطلب رقم $id');

  @Deprecated('Send the service axis by name: updateServiceStatus')
  Future<bool> updateStatus(int id, String status) =>
      updateServiceStatus(id, status);

  /// Cancels through the cancel route only. A status write carrying `cancel`
  /// deletes the order, so this path is the single way to cancel.
  Future<bool> cancel(int id, {String? reason}) => _write(
        'POST',
        '/pos/orders/$id/cancel',
        {if (reason != null && reason.trim().isNotEmpty) 'cancel_reason_text': reason.trim()},
        'إلغاء الطلب رقم $id',
      );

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

  /// Adds lines to an open order. The server prices them and answers with the
  /// new order item ids, which are what the kitchen ticket for them carries.
  Future<List<int>> addItems(int id, List<Map<String, dynamic>> items) async {
    final data = asMap(await _api.put(
      '/pos/orders/$id/items',
      body: {
        'items': [for (final item in items) {...item, 'action': 'add'}],
        'recalculate_totals': true,
      },
    ));
    final added = data['added_items'];
    return [
      if (added is List)
        for (final raw in added) ?asInt(raw),
    ];
  }

  Future<void> changeItemQuantity(int id, int itemId, int quantity) => _api.put(
        '/pos/orders/$id/items',
        body: {
          'items': [
            {'action': 'update', 'order_item_id': itemId, 'quantity': quantity},
          ],
          'recalculate_totals': true,
        },
      );

  // The server refuses the last line and any line after payment; its message says what to do instead.
  Future<void> removeItem(int id, int itemId) => _api.delete('/pos/orders/$id/items/$itemId');

  // A reprint of a bill already closed must not try to move the money status again.
  Future<PosOrder> closeBill(PosOrder order) async {
    if (order.canMoney('billed')) await bill(order.id);
    return get(order.id);
  }

  Future<void> bill(int id) => _api.put('/pos/orders/$id', body: {
        'actions': ['bill'],
      });

  Future<bool> moveTable(int id, int tableId) =>
      _write('PUT', '/pos/orders/$id', {'table_id': tableId}, 'نقل الطلب رقم $id لطاولة أخرى');

  /// The target keeps its number; the others are closed into it.
  Future<void> merge(List<int> ids, {required int targetId}) => _api.post(
        '/pos/orders/merge',
        body: {
          'order_ids': ids,
          'target_order_id': targetId,
          'merge_uuid': const Uuid().v4(),
        },
      );

  String _date(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}


/// `GET /pos/orders/counters`:
/// `{total, by_order_type{delivery,dine_in,pickup}, by_state{completed,incomplete,canceled}}`.
class OrderCounters {
  const OrderCounters({
    required this.total,
    required this.byType,
    required this.byState,
  });

  static const empty = OrderCounters(
    total: 0,
    byType: <String, int>{},
    byState: <String, int>{},
  );

  final int total;
  final Map<String, int> byType;
  final Map<String, int> byState;

  factory OrderCounters.fromJson(Map<String, dynamic> json) {
    Map<String, int> read(Object? value) {
      if (value is! Map) return const <String, int>{};
      return value.map((key, raw) => MapEntry(key.toString(), asInt(raw) ?? 0));
    }

    return OrderCounters(
      total: asInt(json['total']) ?? 0,
      byType: read(json['by_order_type']),
      byState: read(json['by_state']),
    );
  }

  /// The count for one chip, or null when the server does not break it down.
  int? forStatus(String status) {
    if (status.isEmpty) return total;
    return switch (status) {
      'completed,delivered,served' => byState['completed'],
      _ => null,
    };
  }

  int? forType(String type) => switch (type) {
        'all' => total,
        // The app calls it استلام, the server bucket is `pickup`.
        'takeaway' => byType['pickup'],
        'dine_in' || 'delivery' => byType[type],
        _ => null,
      };
}
