import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

class FloorRepository {
  FloorRepository(this._api);

  final ApiClient _api;

  Future<List<PosTable>> tables() async {
    final data = await _api.get(
      '/pos/tables',
      query: {'include_running': 1},
      withMachine: true,
    );
    final map = asMap(data);
    final rows = map['tables'] ?? map['data'] ?? data;
    return asMapList(rows).map(PosTable.fromJson).toList();
  }

  Future<List<Area>> areas() async {
    final data = await _api.get('/areas');
    return asMapList(data).map(Area.fromJson).toList();
  }

  Future<List<Reservation>> todayReservations() async {
    final data = await _api.get('/pos/reservations/today');
    return asMapList(data).map(Reservation.fromJson).toList();
  }

  Future<void> unlock(int tableId) =>
      _api.post('/pos/tables/$tableId/unlock', withMachine: true);
}
