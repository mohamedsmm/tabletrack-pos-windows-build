import '../../../core/api/api_client.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/json.dart';
import '../../../core/sync/sync_service.dart';
import '../domain/models.dart';

class KitchenRepository {
  KitchenRepository(this._api, [this._cache, this._sync]);

  final ApiClient _api;
  final KvCache? _cache;
  final SyncService? _sync;

  Future<List<Kot>> tickets({String? status, String? date}) async {
    Future<dynamic> load() => _api.get('/pos/kots', query: {
      if (status != null && status.isNotEmpty) 'status': status,
      if (date != null) 'date': date,
      'limit': 100,
    }, withMachine: true);
    final data = await (_cache?.fetch('kots:${status ?? ''}:${date ?? ''}', load) ?? load());
    final map = asMap(data);
    final rows = map['kots'] ?? map['data'] ?? data;
    return asMapList(rows).map(Kot.fromJson).toList();
  }

  // With the sync service a dropped line queues the change; true when queued.
  Future<bool> setStatus(int kotId, String status, {int? cancelReasonId}) async {
    final body = {'status': status, if (cancelReasonId != null) 'cancel_reason_id': cancelReasonId};
    final sync = _sync;
    if (sync != null) {
      return sync.sendOrQueue('PUT', '/pos/kots/$kotId/status', body: body, label: 'تحديث تذكرة المطبخ رقم $kotId');
    }
    await _api.put('/pos/kots/$kotId/status', body: body);
    return false;
  }

  Future<void> setItemStatus(int itemId, String status) =>
      _api.put('/pos/kot-items/$itemId/status', body: {'status': status});
}
