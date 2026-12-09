import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../../../core/money.dart';
import 'payloads.dart';
import '../../../core/sync/sync_service.dart';

/// What happened to a write the cashier just made. The screen shows this, not
/// the raw HTTP result: the same answer is produced online and offline.
enum WriteState { sent, queued, failed }

class WriteResult {
  const WriteResult(this.state, {this.reason, this.uuid, this.response});

  final WriteState state;
  final String? reason;
  final String? uuid;

  /// The server's reply for this write, when it reached the server: the new
  /// money/service statuses, the allowed-next lists, amount paid, change due.
  final Map<String, dynamic>? response;

  bool get duplicate => response?['duplicate'] == true;

  bool get isFailure => state == WriteState.failed;
}

/// Payments and KOTs. Both are written to the outbox first, with one uuid per
/// attempt, then pushed. A dropped connection leaves the row queued with its
/// uuid intact, so the retry cannot create a second payment or a second KOT.
class OrderActions {
  OrderActions(this._sync);

  final SyncService _sync;
  final _uuid = const Uuid();

  Future<WriteResult> pay({
    required int orderId,
    required Money amount,
    required String method,
    DateTime? at,
  }) async {
    // Paying again after a refusal retries that payment; a second uuid would record the money twice.
    final uuid = await _sync.refusedPaymentUuid(orderId) ?? _uuid.v4();
    return _enqueue(
      'payment',
      uuid,
      paymentPayload(
        orderId: orderId,
        amount: amount,
        method: method,
        uuid: uuid,
        at: at,
      ),
    );
  }

  Future<WriteResult> kot({
    required int orderId,
    List<int>? itemIds,
    String? note,
    int? kitchenPlaceId,
  }) {
    final uuid = _uuid.v4();
    return _enqueue(
      'kot',
      uuid,
      kotPayload(
        orderId: orderId,
        uuid: uuid,
        itemIds: itemIds,
        note: note,
        kitchenPlaceId: kitchenPlaceId,
      ),
    );
  }

  Future<WriteResult> _enqueue(
    String kind,
    String uuid,
    Map<String, dynamic> payload,
  ) async {
    await _sync.queueOutbox(kind: kind, uuid: uuid, payload: payload);
    // Push straight away when the network is there; if it is not, the row stays
    // queued and the cashier keeps selling.
    await _sync.flush();
    final row = await _sync.outboxRow(uuid);
    if (row == null) {
      return WriteResult(WriteState.failed, uuid: uuid);
    }
    Map<String, dynamic>? reply;
    final raw = row.responseJson;
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is Map) reply = Map<String, dynamic>.from(decoded);
    }
    return switch (row.status) {
      'sent' => WriteResult(WriteState.sent, uuid: uuid, response: reply),
      'failed' => WriteResult(
        WriteState.failed,
        uuid: uuid,
        reason: row.lastError ?? 'رفض السيرفر العملية من غير رسالة.',
      ),
      _ => WriteResult(WriteState.queued, uuid: uuid),
    };
  }
}
