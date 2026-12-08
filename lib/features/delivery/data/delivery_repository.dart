import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import '../../orders/domain/models.dart';
import '../domain/models.dart';

class DeliveryRepository {
  DeliveryRepository(this._api);

  final ApiClient _api;

  Future<List<DeliveryExecutive>> executives() async {
    final data = await _api.get('/pos/delivery-executives');
    return asMapList(data).map(DeliveryExecutive.fromJson).toList();
  }

  Future<List<PosOrder>> activeOrders({String? status}) async {
    final data = await _api.get('/pos/delivery-orders', query: {
      if (status != null) 'status': status,
      'limit': 50,
    });
    final map = asMap(data);
    final rows = map['orders'] ?? map['data'] ?? data;
    return asMapList(rows).map(PosOrder.fromJson).toList();
  }

  Future<void> assign(int orderId, {int? executiveId, int? platformId}) => _api.put(
        '/pos/orders/$orderId/assign-delivery',
        body: {
          if (executiveId != null) 'delivery_executive_id': executiveId,
          if (platformId != null) 'delivery_app_id': platformId,
        },
      );

  Future<void> setStatus(int orderId, String status) => _api.put(
        '/pos/orders/$orderId/delivery-status',
        body: {'status': status},
      );
}
