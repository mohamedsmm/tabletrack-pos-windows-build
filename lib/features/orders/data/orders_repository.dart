import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

class OrdersRepository {
  OrdersRepository(this._api);

  final ApiClient _api;

  Future<List<PosOrder>> list({
    String? status,
    DateTime? from,
    DateTime? to,
    String? search,
    int limit = 50,
  }) async {
    final data = await _api.get('/pos/orders', query: {
      if (status != null && status.isNotEmpty) 'status': status,
      if (from != null) 'date_from': _date(from),
      if (to != null) 'date_to': _date(to),
      if (search != null && search.isNotEmpty) 'search': search,
      'limit': limit,
    });
    final rows = data is Map && data['data'] is List ? data['data'] as List : data;
    return asMapList(rows).map(PosOrder.fromJson).toList();
  }

  Future<PosOrder> get(int id) async =>
      PosOrder.fromJson(asMap(await _api.get('/pos/orders/$id')));

  Future<void> updateStatus(int id, String status) =>
      _api.post('/pos/orders/$id/status', body: {'status': status});

  Future<void> createKot(int id, {List<int>? itemIds, String? note}) => _api.post(
        '/pos/orders/$id/kot',
        body: {
          if (itemIds != null) 'order_item_ids': itemIds,
          if (note != null) 'note': note,
        },
      );

  String _date(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}
