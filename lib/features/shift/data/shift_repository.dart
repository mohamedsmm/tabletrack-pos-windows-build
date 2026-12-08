import '../../../core/api/api_client.dart';
import '../../../core/json.dart';
import '../../../core/money.dart';
import '../domain/models.dart';

class ShiftRepository {
  ShiftRepository(this._api);

  final ApiClient _api;

  Future<CashSession?> activeSession() async {
    final data = await _api.get('/pos/cash-register/sessions/active', withMachine: true);
    final map = asMap(data);
    if (map.isEmpty) return null;
    final session = CashSession.fromJson(map);
    return session.id == 0 ? null : session;
  }

  Future<List<Denomination>> denominations() async {
    final data = await _api.get('/pos/cash-register/denominations');
    return asMapList(data).map(Denomination.fromJson).toList();
  }

  Future<CashSession> open({
    required Money openingBalance,
    Map<String, int>? counts,
  }) async {
    final data = await _api.post(
      '/pos/cash-register/sessions/open',
      body: {
        'opening_balance': openingBalance.toApi(),
        if (counts != null) 'denominations': counts,
      },
      withMachine: true,
    );
    return CashSession.fromJson(asMap(data));
  }

  Future<void> cashIn(Money amount, String reason) => _api.post(
        '/pos/cash-register/transactions/cash-in',
        body: {'amount': amount.toApi(), 'reason': reason},
        withMachine: true,
      );

  Future<void> cashOut(Money amount, String reason) => _api.post(
        '/pos/cash-register/transactions/cash-out',
        body: {'amount': amount.toApi(), 'reason': reason},
        withMachine: true,
      );

  Future<void> safeDrop(Money amount, String reason) => _api.post(
        '/pos/cash-register/transactions/safe-drop',
        body: {'amount': amount.toApi(), 'reason': reason},
        withMachine: true,
      );

  Future<CashSession> close({required int sessionId, required Money countedCash}) async {
    final data = await _api.post(
      '/pos/cash-register/sessions/$sessionId/close',
      body: {'counted_cash': countedCash.toApi()},
      withMachine: true,
    );
    return CashSession.fromJson(asMap(data));
  }

  Future<CashSession> summary(int sessionId) async {
    final data = await _api.get(
      '/pos/cash-register/sessions/$sessionId/summary',
      withMachine: true,
    );
    return CashSession.fromJson(asMap(data));
  }

  Future<List<CashMovement>> movements(int sessionId) async {
    final data = await _api.get(
      '/pos/cash-register/sessions/$sessionId/transactions',
      withMachine: true,
    );
    return asMapList(data).map(CashMovement.fromJson).toList();
  }
}
