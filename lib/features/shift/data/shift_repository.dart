import 'dart:async';
import 'dart:convert';

import 'package:uuid/uuid.dart';

import 'session_payloads.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/json.dart';
import '../../../core/money.dart';
import '../../../core/sync/sync_service.dart';
import '../domain/models.dart';

class ShiftRepository {
  ShiftRepository(this._api, this._sync, this._cache);

  final ApiClient _api;
  final SyncService _sync;
  final KvCache _cache;

  static const _activeKey = 'shift.active';

  Future<CashSession?> activeSession() async {
    try {
      final data = await _api.get(
        '/pos/cash-register/sessions/active',
        withMachine: true,
      );
      final map = asMap(data);
      await _cache.write(_activeKey, map);
      if (map.isEmpty) return await _offlineOpened();
      final session = CashSession.fromJson(map);
      return session.id == 0 ? await _offlineOpened() : session;
    } on ApiException catch (error) {
      // No open session is a normal state, not a failure: the server answers
      // 404 "No active session found" and the cashier simply opens a shift.
      if (error.statusCode == 404) {
        await _cache.write(_activeKey, null);
        return _offlineOpened();
      }
      if (!error.isOffline) rethrow;
      return await _offlineOpened() ?? await _lastKnownSession();
    }
  }

  // Sign-in must not wait on a slow line when this till already knows its open shift.
  Future<CashSession?> quickActiveSession() async {
    final fresh = activeSession();
    try {
      return await fresh.timeout(const Duration(seconds: 1));
    } on TimeoutException {
      final known = await _offlineOpened() ?? await _lastKnownSession();
      if (known != null) {
        unawaited(fresh.then<void>((_) {}, onError: (Object _) {}));
        return known;
      }
      return fresh;
    }
  }

  // A shift opened on this till while offline, until the server has it.
  Future<CashSession?> _offlineOpened() async {
    final opens = await _sync.pendingOfKind('shift_open');
    if (opens.isEmpty) return null;
    final open = opens.last;
    if (await _closeQueued((payload) => payload['open_uuid'] == open.uuid)) {
      return null;
    }
    final payload = asMap(jsonDecode(open.payload));
    return CashSession.local(
      uuid: open.uuid,
      openingBalance: asMoney(payload['opening_float']),
      openedAt: DateTime.tryParse('${payload['opened_at']}')?.toLocal(),
    );
  }

  Future<CashSession?> _lastKnownSession() async {
    final map = asMap(await _cache.read(_activeKey));
    if (map.isEmpty) return null;
    final session = CashSession.fromJson(map);
    if (session.id == 0) return null;
    if (await _closeQueued(
      (payload) => asInt(payload['session_id']) == session.id,
    )) {
      return null;
    }
    return session;
  }

  Future<bool> _closeQueued(bool Function(Map<String, dynamic>) matches) async {
    for (final close in await _sync.pendingOfKind('shift_close')) {
      if (matches(asMap(jsonDecode(close.payload)))) return true;
    }
    return false;
  }

  Future<List<Denomination>> denominations() async {
    final data = await _cache.fetch(
      'denominations',
      () => _api.get('/pos/cash-register/denominations'),
    );
    return asMapList(data).map(Denomination.fromJson).toList();
  }

  /// The branch's active cash register, so opening a shift never needs the id
  /// typed by hand. Cached, so a shift can be opened offline.
  Future<int> defaultCashRegisterId() async {
    try {
      final data = await _cache.fetch(
        'cash_registers',
        () => _api.get('/pos/cash-registers', withMachine: true),
      );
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
  }) async {
    final uuid = const Uuid().v4();
    final openedAt = DateTime.now();
    final payload = openSessionPayload(
      openingBalance: openingBalance,
      uuid: uuid,
      cashRegisterId: cashRegisterId > 0
          ? cashRegisterId
          : await defaultCashRegisterId(),
      counts: counts ?? const {},
      openedAt: openedAt,
    );
    final data = await _sendOrQueue(
      'shift_open',
      uuid,
      '/pos/cash-register/sessions/open',
      payload,
    );
    if (data == null) {
      return CashSession.local(
        uuid: uuid,
        openingBalance: openingBalance,
        openedAt: openedAt,
      );
    }
    return CashSession.fromJson(asMap(data));
  }

  Future<void> cashIn(Money amount, String reason) =>
      _movement('cash_in', 'cash-in', amount, reason);

  Future<void> cashOut(Money amount, String reason) =>
      _movement('cash_out', 'cash-out', amount, reason);

  Future<void> safeDrop(Money amount, String reason) =>
      _movement('safe_drop', 'safe-drop', amount, reason);

  Future<void> _movement(
    String kind,
    String route,
    Money amount,
    String reason,
  ) async {
    final uuid = const Uuid().v4();
    await _sendOrQueue(kind, uuid, '/pos/cash-register/transactions/$route', {
      'uuid': uuid,
      'amount': amount.toApi(),
      'reason': reason,
      'happened_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  /// Null when the till is offline and the shift is closed locally; it goes up
  /// after the shift's own open and sales.
  Future<CashSession?> close({
    required CashSession session,
    required Money countedCash,
    Map<int, int> counts = const {},
    String? note,
    Money? expectedCash,
  }) async {
    if (session.id > 0) await _refuseWhileUnsent();
    final uuid = const Uuid().v4();
    final payload = {
      ...closeSessionPayload(
        countedCash: countedCash,
        uuid: uuid,
        counts: counts,
        note: note,
        expectedCash: expectedCash,
        closedAt: DateTime.now(),
      ),
      if (session.id > 0) 'session_id': session.id,
      if (session.id == 0) 'open_uuid': session.localUuid,
    };
    if (session.id == 0) {
      // The server has no id for this shift yet; the sync sends the open first.
      await _sync.queueOutbox(
        kind: 'shift_close',
        uuid: uuid,
        payload: payload,
      );
      await _sync.flush();
      return null;
    }
    final data = await _sendOrQueue(
      'shift_close',
      uuid,
      '/pos/cash-register/sessions/${session.id}/close',
      payload,
    );
    return data == null ? null : CashSession.fromJson(asMap(data));
  }

  // The server counts only what reached it, so a close over payments still on this till looks unpaid.
  Future<void> _refuseWhileUnsent() async {
    final outcome = await _sync.flush();
    final waiting = await _sync.pendingOrders() + (await _sync.pendingOfKind('payment')).length;
    if (!outcome.online || waiting == 0) return;
    throw ApiException(
      failure: ApiFailure.validation,
      message: 'يوجد $waiting من الطلبات والمدفوعات محفوظة على هذا الجهاز ولم تُرفع للسيرفر بعد. '
          'افتح الإعدادات ← المزامنة واضغط «مزامنة الآن»، ثم أغلق الوردية.',
    );
  }

  Future<dynamic> _sendOrQueue(
    String kind,
    String uuid,
    String path,
    Map<String, dynamic> payload,
  ) async {
    try {
      return await _api.post(path, body: outboxBody(payload), withMachine: true);
    } on ApiException catch (error) {
      if (!error.isOffline) rethrow;
      await _sync.queueOutbox(kind: kind, uuid: uuid, payload: payload);
      return null;
    }
  }

  // Cached, so a till that starts offline still knows whether it must open a shift first.
  Future<RegisterRules> rules(int? userId) async {
    try {
      final data = await _cache.fetch('register_rules.$userId', () => _api.get('/pos/cash-register/rules'));
      return RegisterRules.fromJson(asMap(data));
    } on ApiException {
      return const RegisterRules();
    }
  }

  Future<List<CashSession>> awaitingApproval() async {
    final data = await _api.get(
      '/pos/cash-register/sessions',
      query: {'status': 'pending_approval', 'per_page': 50},
    );
    return asMapList(data).map(CashSession.fromJson).toList();
  }

  // An empty JSON body: the server reads a bodiless POST as a GET and answers 405.
  Future<void> approve(int sessionId) => _api.post('/pos/cash-register/sessions/$sessionId/approve', body: const {});

  Future<void> sendBack(int sessionId) => _api.post('/pos/cash-register/sessions/$sessionId/reject', body: const {});

  Future<CashSession> summary(int sessionId) async {
    final data = await _api.get(
      '/pos/cash-register/sessions/$sessionId/summary',
      withMachine: true,
    );
    return CashSession.fromJson(asMap(data));
  }

  Future<List<CashMovement>> movements(int sessionId) async {
    if (sessionId == 0) return const [];
    try {
      final data = await _api.get(
        '/pos/cash-register/sessions/$sessionId/transactions',
        withMachine: true,
      );
      return asMapList(data).map(CashMovement.fromJson).toList();
    } on ApiException catch (error) {
      if (error.isOffline) return const [];
      rethrow;
    }
  }
}
