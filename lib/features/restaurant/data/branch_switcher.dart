import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import '../../../core/sync/sync_service.dart';

typedef BranchChoice = ({int id, String name});

class BranchSwitcher {
  BranchSwitcher(this._api, this._sync);

  final ApiClient _api;
  final SyncService _sync;

  Future<List<BranchChoice>> branches() async => [
        for (final row in asMapList(await _api.get('/pos/branches')))
          if (asInt(row['id']) != null)
            (id: asInt(row['id'])!, name: asString(row['name']) ?? asString(row['branch_name']) ?? '#${row['id']}'),
      ];

  // Queued writes are sent as the signed-in user, so after a switch they would land on the new branch.
  Future<String?> blocker() async {
    if (await _sync.pendingOrders() > 0 || await _sync.pendingOutbox() > 0) {
      return 'توجد عمليات لم تُرفع بعد إلى السيرفر. انتظر حتى تكتمل المزامنة ثم غيّر الفرع.';
    }
    return null;
  }

  Future<BranchChoice> switchTo(BranchChoice branch) async {
    final reply = asMap(await _api.post('/platform/switch-branch', body: {'branch_id': branch.id}));
    final chosen = asMap(reply['branch']);
    return (id: asInt(chosen['id']) ?? branch.id, name: asString(chosen['name']) ?? branch.name);
  }
}

// SUMMARY
// Moves the signed-in restaurant admin's till to another branch of the same restaurant: lists
// the branches, refuses while orders or other writes are still waiting to reach the server, and
// asks the server to make the switch.
