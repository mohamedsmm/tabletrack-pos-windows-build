import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

class PlatformsRepository {
  PlatformsRepository(this._api);

  final ApiClient _api;

  Future<List<PlatformLink>> links() async =>
      asMapList(await _api.get('/pos/platform-links')).map(PlatformLink.fromJson).toList();

  Future<void> link(String code) =>
      _api.post('/pos/platform-links', body: {'provider': 'twista', 'code': code.trim()});

  Future<void> unlink(int linkId) => _api.delete('/pos/platform-links/$linkId');

  Future<List<PlatformOrder>> orders({bool wholeDay = false}) async => asMapList(
        await _api.get('/pos/platform-orders', query: {if (wholeDay) 'scope': 'today'}),
      ).map(PlatformOrder.fromJson).toList();

  Future<void> setStatus(int orderId, String status, {int? processingTime, String? reason, String? otp}) => _api.post(
        '/pos/platform-orders/$orderId/status',
        body: {
          'status': status,
          if (processingTime != null) 'processing_time': processingTime,
          if (reason != null) 'reason': reason,
          if (otp != null) 'otp': otp,
        },
      );

  Future<List<PlatformItem>> items(int linkId) async =>
      asMapList(await _api.get('/pos/platform-links/$linkId/items')).map(PlatformItem.fromJson).toList();

  Future<void> mapItem(int linkId, String remoteItemId, {required String name, int? menuItemId}) => _api.put(
        '/pos/platform-links/$linkId/items/${Uri.encodeComponent(remoteItemId)}',
        body: {'name': name, 'menu_item_id': menuItemId},
      );

  Future<void> setItemAvailable(int linkId, String remoteItemId, bool available) => _api.post(
        '/pos/platform-links/$linkId/items/${Uri.encodeComponent(remoteItemId)}/availability',
        body: {'available': available},
      );

  Future<void> setStoreActive(int linkId, bool active) =>
      _api.post('/pos/platform-links/$linkId/store-active', body: {'active': active});
}

// SUMMARY
// Calls the server for delivery platforms: links and unlinks a platform store, reads its orders and moves them
// along, links its items to the menu, and marks items sold out or the store closed on the platform.
