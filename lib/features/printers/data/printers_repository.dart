import '../../../core/api/api_client.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

class PrintersRepository {
  PrintersRepository(this._api, this._cache);

  final ApiClient _api;
  final KvCache _cache;

  // Printing passes cached: true so a sale never waits on the network for setup the device already holds.
  Future<dynamic> _load(String key, String path, bool cached) async {
    if (cached) {
      final saved = await _cache.read(key);
      if (saved != null) return saved;
    }
    return _cache.fetch(key, () => _api.get(path));
  }

  Future<List<BranchPrinter>> printers({bool cached = false}) async =>
      asMapList(await _load('printers', '/platform/printers', cached))
          .map(BranchPrinter.fromJson)
          .toList();

  Future<List<Kitchen>> kitchens() async =>
      asMapList(await _load('kitchens', '/pos/kot-places', false)).map(Kitchen.fromJson).toList();

  Future<ReceiptOptions> receiptOptions({bool cached = false}) async {
    try {
      return ReceiptOptions.fromJson(
        asMap(await _load('receipt_settings', '/platform/receipt-settings', cached)),
      );
    } catch (_) {
      return const ReceiptOptions();
    }
  }

  Future<void> save(BranchPrinter printer) {
    final id = printer.id;
    if (id == null) return _api.post('/platform/printers', body: printer.toJson());
    return _api.put('/platform/printers/$id', body: printer.toJson());
  }

  Future<void> delete(int id) => _api.delete('/platform/printers/$id');
}

// SUMMARY
// Server calls for printing setup: the branch printers, the kitchens and the
// receipt options, kept on the device for offline use, plus adding, editing
// and deleting a printer.
