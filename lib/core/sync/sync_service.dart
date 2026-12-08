import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../db/database.dart';
import '../session/session.dart';

enum SyncStatus { pending, sent, failed }

class SyncOutcome {
  const SyncOutcome({
    this.created = 0,
    this.duplicate = 0,
    this.failed = 0,
    this.sentAudit = 0,
    this.error,
    this.online = true,
  });

  final int created;
  final int duplicate;
  final int failed;
  final int sentAudit;
  final String? error;
  final bool online;

  bool get didAnything => created + duplicate + failed + sentAudit > 0;
}

/// The outbox. Every write goes here first, then a worker drains it in order.
/// Orders that were taken offline travel through `/pos/sync/orders` in batches
/// of 50 and only the failed ones are retried.
class SyncService {
  SyncService(this._db, this._api, this._session);

  final PosDatabase _db;
  final ApiClient _api;
  final Session Function() _session;
  final _uuid = const Uuid();

  bool online = true;
  DateTime? lastSyncedAt;
  final _controller = StreamController<void>.broadcast();

  Stream<void> get changes => _controller.stream;

  Future<int> pendingOrders() async {
    final rows = await (_db.select(_db.offlineOrders)
          ..where((t) => t.status.equals('pending')))
        .get();
    return rows.length;
  }

  Future<int> pendingAudit() async {
    final rows = await (_db.select(_db.auditEvents)
          ..where((t) => t.uploaded.equals(false)))
        .get();
    return rows.length;
  }

  Future<int> pendingOutbox() async {
    final rows = await (_db.select(_db.outboxEntries)
          ..where((t) => t.status.equals('pending')))
        .get();
    return rows.length;
  }

  /// Queue an order that was taken while offline, with its temporary number.
  Future<void> queueOfflineOrder({
    required String uuid,
    required Map<String, dynamic> payload,
    Map<String, dynamic>? payment,
    required String tempNumber,
    required int? userId,
    required String? userName,
    required DateTime createdAt,
  }) async {
    await _db.into(_db.offlineOrders).insertOnConflictUpdate(
          OfflineOrdersCompanion.insert(
            uuid: uuid,
            payload: jsonEncode(payload),
            paymentJson: Value(payment == null ? null : jsonEncode(payment)),
            createdAt: createdAt,
            tempNumber: tempNumber,
            userId: Value(userId),
            userName: Value(userName),
          ),
        );
    _controller.add(null);
  }

  Future<void> queueAudit({
    required String action,
    DateTime? happenedAt,
    int? amountMinor,
    int? orderId,
    int? approvedBy,
    bool needsReview = false,
    Map<String, dynamic>? details,
    String? clientUuid,
  }) async {
    await _db.into(_db.auditEvents).insertOnConflictUpdate(
          AuditEventsCompanion.insert(
            clientUuid: clientUuid ?? _uuid.v4(),
            action: action,
            happenedAt: happenedAt ?? DateTime.now(),
            amountMinor: Value(amountMinor),
            orderId: Value(orderId),
            approvedBy: Value(approvedBy),
            needsReview: Value(needsReview),
            details: Value(details == null ? null : jsonEncode(details)),
          ),
        );
    _controller.add(null);
  }

  Future<void> queueOutbox({
    required String kind,
    required String uuid,
    required Map<String, dynamic> payload,
    int? userId,
  }) async {
    await _db.into(_db.outboxEntries).insertOnConflictUpdate(
          OutboxEntriesCompanion.insert(
            uuid: uuid,
            kind: kind,
            payload: jsonEncode(payload),
            createdAt: DateTime.now(),
            userId: Value(userId),
          ),
        );
    _controller.add(null);
  }

  /// Drains everything that is waiting. Safe to call often; it is a no-op when
  /// the queue is empty or the device is offline.
  Future<SyncOutcome> flush() async {
    final session = _session();
    if (!session.isActivated) return const SyncOutcome(online: false);

    var created = 0;
    var duplicate = 0;
    var failed = 0;
    var sentAudit = 0;

    try {
      final pending = await (_db.select(_db.offlineOrders)
            ..where((t) => t.status.equals('pending'))
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)])
            ..limit(50))
          .get();

      if (pending.isNotEmpty) {
        final body = {
          'orders': [
            for (final row in pending)
              {
                'uuid': row.uuid,
                'created_at': row.createdAt.toIso8601String(),
                'payload': jsonDecode(row.payload),
                if (row.paymentJson != null) 'payment': jsonDecode(row.paymentJson!),
                'offline_approved_by': null,
              }
          ],
        };
        final response = await _api.post('/pos/sync/orders', body: body);
        final results = _asList(response);
        for (var i = 0; i < pending.length; i++) {
          final row = pending[i];
          final result = i < results.length && results[i] is Map
              ? Map<String, dynamic>.from(results[i] as Map)
              : const <String, dynamic>{};
          final status = result['status']?.toString();
          if (status == 'created') {
            created++;
            await (_db.update(_db.offlineOrders)
                  ..where((t) => t.uuid.equals(row.uuid)))
                .write(OfflineOrdersCompanion(
              status: const Value('synced'),
              orderId: Value((result['order_id'] as num?)?.toInt()),
            ));
          } else if (status == 'duplicate') {
            duplicate++;
            await (_db.update(_db.offlineOrders)
                  ..where((t) => t.uuid.equals(row.uuid)))
                .write(OfflineOrdersCompanion(
              status: const Value('synced'),
              orderId: Value((result['order_id'] as num?)?.toInt()),
            ));
          } else {
            failed++;
            await (_db.update(_db.offlineOrders)
                  ..where((t) => t.uuid.equals(row.uuid)))
                .write(const OfflineOrdersCompanion(status: Value('failed')));
          }
        }
      }

      final events = await (_db.select(_db.auditEvents)
            ..where((t) => t.uploaded.equals(false))
            ..limit(100))
          .get();
      if (events.isNotEmpty) {
        final body = {
          'events': [
            for (final e in events)
              {
                'client_uuid': e.clientUuid,
                'action': e.action,
                'happened_at': e.happenedAt.toIso8601String(),
                'amount': e.amountMinor == null ? null : e.amountMinor! / 100,
                'order_id': e.orderId,
                'approved_by': e.approvedBy,
                'needs_review': e.needsReview,
                if (e.details != null) 'details': jsonDecode(e.details!),
              }
          ],
        };
        await _api.post('/pos/audit-logs', body: body, withMachine: true);
        sentAudit = events.length;
        await (_db.update(_db.auditEvents)..where((t) => t.uploaded.equals(false)))
            .write(const AuditEventsCompanion(uploaded: Value(true)));
      }

      // Simple outbox entries (payments, cash movements) go one by one.
      final queued = await (_db.select(_db.outboxEntries)
            ..where((t) => t.status.equals('pending'))
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)])
            ..limit(50))
          .get();
      for (final entry in queued) {
        try {
          await _api.post(_pathFor(entry.kind), body: jsonDecode(entry.payload));
          await (_db.update(_db.outboxEntries)..where((t) => t.id.equals(entry.id)))
              .write(const OutboxEntriesCompanion(status: Value('sent')));
        } on ApiException catch (error) {
          if (error.isOffline) rethrow;
          await (_db.update(_db.outboxEntries)..where((t) => t.id.equals(entry.id)))
              .write(OutboxEntriesCompanion(
            status: const Value('failed'),
            attempts: Value(entry.attempts + 1),
            lastError: Value(error.message),
          ));
        }
      }

      online = true;
      lastSyncedAt = DateTime.now();
      _controller.add(null);
      return SyncOutcome(
        created: created,
        duplicate: duplicate,
        failed: failed,
        sentAudit: sentAudit,
      );
    } on ApiException catch (error) {
      online = !error.isOffline;
      _controller.add(null);
      return SyncOutcome(error: error.message, online: online);
    }
  }

  String _pathFor(String kind) => switch (kind) {
        'payment' => '/pos/orders/0/pay',
        'audit' => '/pos/audit-logs',
        _ => '/pos/orders',
      };

  List<dynamic> _asList(dynamic value) {
    if (value is List) return value;
    if (value is Map) {
      final data = value['results'] ?? value['orders'] ?? value['data'];
      if (data is List) return data;
    }
    return const [];
  }
}
