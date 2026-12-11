import '../../../core/api/api_client.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/json.dart';
import '../../../core/sync/sync_service.dart';
import '../../orders/domain/models.dart';
import '../domain/models.dart';

class DeliveryRepository {
  DeliveryRepository(this._api, [this._cache, this._sync]);

  final ApiClient _api;
  final KvCache? _cache;
  final SyncService? _sync;

  // With the sync service a dropped line queues the change; true when queued.
  Future<bool> _write(String path, Map<String, dynamic> body, String label) async {
    final sync = _sync;
    if (sync != null) return sync.sendOrQueue('PUT', path, body: body, label: label);
    await _api.put(path, body: body);
    return false;
  }

  Future<dynamic> _cached(String key, Future<dynamic> Function() load) =>
      _cache?.fetch(key, load) ?? load();

  Future<List<DeliveryExecutive>> executives() async {
    final data = await _cached(
      'delivery_executives',
      () => _api.get('/pos/delivery-executives'),
    );
    return asMapList(data).map(DeliveryExecutive.fromJson).toList();
  }

  Future<DeliverySettings?> settings() async {
    final data = asMap(await _cached('delivery_settings', () => _api.get('/pos/delivery-settings')));
    final settings = data['data'];
    if (settings is! Map || !asBool(settings['is_enabled'])) return null;
    return DeliverySettings.fromJson(asMap(settings));
  }

  Future<List<PosOrder>> activeOrders({String? status}) async {
    final data = await _cached(
      'delivery_orders:${status ?? ''}',
      () => _api.get('/pos/delivery-orders', query: {
        if (status != null) 'status': status,
        'limit': 50,
      }),
    );
    final map = asMap(data);
    final rows = map['orders'] ?? map['data'] ?? data;
    return asMapList(rows).map(PosOrder.fromJson).toList();
  }

  Future<bool> assign(int orderId, {int? executiveId, int? platformId}) => _write(
        '/pos/orders/$orderId/assign-delivery',
        {
          if (executiveId != null) 'delivery_executive_id': executiveId,
          if (platformId != null) 'delivery_app_id': platformId,
        },
        'تعيين طيار للطلب رقم $orderId',
      );

  Future<bool> setStatus(int orderId, String status) =>
      _write('/pos/orders/$orderId/delivery-status', {'status': status}, 'حالة توصيل الطلب رقم $orderId');
}
