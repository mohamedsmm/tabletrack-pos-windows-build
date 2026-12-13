import '../../../core/api/api_client.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

class StaffRepository {
  StaffRepository(this._api);

  final ApiClient _api;

  Future<List<StaffMember>> members() async =>
      asMapList(await _api.get('/pos/staff')).map(StaffMember.fromJson).toList();

  // The branch's waiters an order may be given to; a waiter signed in gets only themself.
  Future<List<StaffMember>> orderWaiters(KvCache cache) async => asMapList(
        await cache.fetch('order-waiters', () => _api.get('/pos/waiters', query: {'for': 'order'})),
      ).map(StaffMember.fromJson).toList();

  Future<List<StaffRole>> roles() async =>
      asMapList(await _api.get('/pos/roles')).map(StaffRole.fromJson).toList();

  Future<void> save(int? id, Map<String, dynamic> body) {
    if (id == null) return _api.post('/pos/staff', body: body);
    return _api.put('/pos/staff/$id', body: body);
  }

  Future<void> delete(int id) => _api.delete('/pos/staff/$id');
}

// SUMMARY
// Server calls for staff: lists staff, roles and the waiters an order can be given to, and adds,
// edits and deletes a staff member.
