import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

class KitchenRepository {
  KitchenRepository(this._api);

  final ApiClient _api;

  Future<List<Kot>> tickets({String? status, String? date}) async {
    final data = await _api.get('/pos/kots', query: {
      if (status != null && status.isNotEmpty) 'status': status,
      if (date != null) 'date': date,
      'limit': 100,
    }, withMachine: true);
    final map = asMap(data);
    final rows = map['kots'] ?? map['data'] ?? data;
    return asMapList(rows).map(Kot.fromJson).toList();
  }

  Future<void> setStatus(int kotId, String status, {int? cancelReasonId}) => _api.put(
        '/pos/kots/$kotId/status',
        body: {
          'status': status,
          if (cancelReasonId != null) 'cancel_reason_id': cancelReasonId,
        },
        withUser: true,
      );

  Future<void> setItemStatus(int itemId, String status) =>
      _api.put('/pos/kot-items/$itemId/status', body: {'status': status});
}
