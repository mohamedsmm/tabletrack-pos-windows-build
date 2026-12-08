import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

class StaffRepository {
  StaffRepository(this._api);

  final ApiClient _api;

  Future<List<StaffMember>> members() async =>
      asMapList(await _api.get('/pos/staff')).map(StaffMember.fromJson).toList();

  Future<List<StaffRole>> roles() async =>
      asMapList(await _api.get('/pos/roles')).map(StaffRole.fromJson).toList();

  Future<void> save(int? id, Map<String, dynamic> body) {
    if (id == null) return _api.post('/pos/staff', body: body);
    return _api.put('/pos/staff/$id', body: body);
  }

  Future<void> delete(int id) => _api.delete('/pos/staff/$id');
}

// SUMMARY
// Server calls for the staff screen: lists staff and roles, and adds, edits
// and deletes a staff member.
