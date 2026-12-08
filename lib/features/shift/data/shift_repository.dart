import 'package:uuid/uuid.dart';
import 'session_payloads.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/json.dart';
import '../../../core/money.dart';
import '../domain/models.dart';

class ShiftRepository {
  ShiftRepository(this._api);

  final ApiClient _api;

  Future<CashSession?> activeSession() async {
    try {
      final data = await _api.get(
        '/pos/cash-register/sessions/active',
        withMachine: true,
      );
      final map = asMap(data);
      if (map.isEmpty) return null;
      final session = CashSession.fromJson(map);
      return session.id == 0 ? null : session;
    } on ApiException catch (error) {
      // No open session is a normal state, not a failure: the server answers
      // 404 "No active session found" and the cashier simply opens a shift.
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<List<Denomination>> denominations() async {
    final data = await _api.get('/pos/cash-register/denominations');
    return asMapList(data).map(Denomination.fromJson).toList();
  }

  /// `cashRegisterId` is required by the server; it comes from the branch's
  /// cash registers. Until that list is wired it is passed as 0 and the server
  /// answers with its own refusal, which the shift screen shows as is.
  /// The branch's active cash register, so opening a shift never needs the id
  /// typed by hand. `GET /pos/cash-registers` returns them for the machine's
  /// branch.
  Future<int> defaultCashRegisterId() async {
    try {
      final data = await _api.get('/pos/cash-registers', withMachine: true);
      for (final row in asMapList(data)) {
        if (asBool(pick(row, ['is_active']), fallback: true)) {
          final id = asInt(pick(row, ['id']));
          if (id != null && id > 0) return id;
        }
      }
    } on ApiException {
      // Fall through: the open call will say what the server needs.
    }
    return 0;
  }

  Future<CashSession> open({
    required Money openingBalance,
    int cashRegisterId = 0,
    Map<int, int>? counts,
    String? uuid,
  }) async {
    final data = await _api.post(
      '/pos/cash-register/sessions/open',
      body: openSessionPayload(
        openingBalance: openingBalance,
        uuid: uuid ?? const Uuid().v4(),
        cashRegisterId: cashRegisterId > 0
            ? cashRegisterId
            : await defaultCashRegisterId(),
        counts: counts ?? const {},
      ),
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

  Future<CashSession> close({
    required int sessionId,
    required Money countedCash,
    Map<int, int> counts = const {},
    String? note,
    Money? expectedCash,
    String? uuid,
  }) async {
    final data = await _api.post(
      '/pos/cash-register/sessions/$sessionId/close',
      body: closeSessionPayload(
        countedCash: countedCash,
        uuid: uuid ?? const Uuid().v4(),
        counts: counts,
        note: note,
        expectedCash: expectedCash,
      ),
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
