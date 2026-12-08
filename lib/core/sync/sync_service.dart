import 'dart:async';

import 'package:flutter/foundation.dart';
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
    if (kIsWeb) return 0;
    final rows = await (_db.select(
      _db.offlineOrders,
    )..where((t) => t.status.equals('pending'))).get();
    return rows.length;
  }

  Future<int> pendingAudit() async {
    if (kIsWeb) return 0;
    final rows = await (_db.select(
      _db.auditEvents,
    )..where((t) => t.uploaded.equals(false))).get();
    return rows.length;
  }

  /// One outbox row by its uuid, so a screen can read what happened to the
  /// write it just made without holding the object in memory.
  Future<OutboxEntry?> outboxRow(String uuid) => (_db.select(
    _db.outboxEntries,
  )..where((t) => t.uuid.equals(uuid))).getSingleOrNull();

  /// Everything the server refused, newest first, with its reason kept.
  Future<List<OfflineOrder>> failedOrders() =>
      (_db.select(_db.offlineOrders)
            ..where((t) => t.status.equals('failed'))
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .get();

  Future<int> pendingOutbox() async {
    if (kIsWeb) return 0;
    final rows = await (_db.select(
      _db.outboxEntries,
    )..where((t) => t.status.equals('pending'))).get();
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
    if (kIsWeb) return;
    await _db
        .into(_db.offlineOrders)
        .insertOnConflictUpdate(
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
    if (kIsWeb) return;
    await _db
        .into(_db.auditEvents)
        .insertOnConflictUpdate(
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
    if (kIsWeb) return;
    await _db
        .into(_db.outboxEntries)
        .insertOnConflictUpdate(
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
    if (kIsWeb) return const SyncOutcome(online: true);
    final session = _session();
    if (!session.isActivated) return const SyncOutcome(online: false);

    var created = 0;
    var duplicate = 0;
    var failed = 0;
    var sentAudit = 0;

    // Held outside the try so a batch-level refusal (409: the uuid already
    // belongs to another branch) can be written onto the rows it covers.
    var pending = <OfflineOrder>[];
    try {
      pending =
          await (_db.select(_db.offlineOrders)
                ..where((t) => t.status.equals('pending'))
                ..orderBy([(t) => OrderingTerm(expression: t.createdAt)])
                ..limit(50))
              .get();

      if (pending.isNotEmpty) {
        // `order_type` is required on create and the sync route runs the same
        // check, so an order that lacks it is refused here with a message
        // instead of being sent to fail on the server.
        final ready = <Map<String, dynamic>>[];
        for (final row in pending) {
          final payload = Map<String, dynamic>.from(
            jsonDecode(row.payload) as Map,
          );
          final type = payload['order_type'];
          if (type is! String || type.trim().isEmpty) {
            await (_db.update(
              _db.offlineOrders,
            )..where((t) => t.uuid.equals(row.uuid))).write(
              const OfflineOrdersCompanion(
                status: Value('failed'),
                lastError: Value(
                  'الأوردر ناقص نوع الأوردر (صالة / توصيل / استلام) — اترفض على الجهاز قبل ما يتبعت للسيرفر.',
                ),
              ),
            );
            continue;
          }
          ready.add({
            'uuid': row.uuid,
            'created_at': row.createdAt.toIso8601String(),
            'payload': payload,
            if (row.paymentJson != null)
              'payment': jsonDecode(row.paymentJson!),
            'offline_approved_by': null,
          });
        }
        if (ready.isNotEmpty) {
          final body = {'orders': ready};
          final response = await _api.post('/pos/sync/orders', body: body);
          // Results come back per order, keyed by the uuid we sent. Never trust
          // the array order: a batch that comes back shuffled must not mark the
          // wrong order as synced.
          final results = _asList(response);
          final byUuid = <String, Map<String, dynamic>>{};
          for (final item in results) {
            if (item is Map && item['uuid'] != null) {
              byUuid[item['uuid'].toString()] = Map<String, dynamic>.from(item);
            }
          }
          for (final row in pending) {
            final result = byUuid[row.uuid] ?? const <String, dynamic>{};
            final status = result['status']?.toString();
            final orderId = (result['order_id'] as num?)?.toInt();
            if (status == 'created' || status == 'duplicate') {
              if (status == 'created') {
                created++;
              } else {
                duplicate++;
              }
              await (_db.update(
                _db.offlineOrders,
              )..where((t) => t.uuid.equals(row.uuid))).write(
                OfflineOrdersCompanion(
                  status: const Value('synced'),
                  orderId: Value(orderId),
                  lastError: const Value(null),
                ),
              );
            } else {
              // 'failed', or no answer for this uuid at all.
              failed++;
              final reason =
                  (result['message'] ?? result['error'] ?? result['reason'])
                      ?.toString();
              await (_db.update(
                _db.offlineOrders,
              )..where((t) => t.uuid.equals(row.uuid))).write(
                OfflineOrdersCompanion(
                  status: const Value('failed'),
                  lastError: Value(
                    reason == null || reason.trim().isEmpty
                        ? (status == null
                              ? 'السيرفر مردّش على الأوردر ده في الدفعة.'
                              : 'رفض السيرفر الأوردر من غير رسالة.')
                        : reason,
                  ),
                ),
              );
            }
          }
        }
      }

      final events =
          await (_db.select(_db.auditEvents)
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
              },
          ],
        };
        await _api.post('/pos/audit-logs', body: body, withMachine: true);
        sentAudit = events.length;
        await (_db.update(_db.auditEvents)
              ..where((t) => t.uploaded.equals(false)))
            .write(const AuditEventsCompanion(uploaded: Value(true)));
      }

      // Simple outbox entries (payments, cash movements) go one by one.
      final queued =
          await (_db.select(_db.outboxEntries)
                ..where((t) => t.status.equals('pending'))
                ..orderBy([(t) => OrderingTerm(expression: t.createdAt)])
                ..limit(50))
              .get();
      for (final entry in queued) {
        try {
          final payload = Map<String, dynamic>.from(
            jsonDecode(entry.payload) as Map,
          );
          final reply = await _api.post(
            _pathFor(entry.kind, payload),
            body: payload,
          );
          await (_db.update(
            _db.outboxEntries,
          )..where((t) => t.id.equals(entry.id))).write(
            OutboxEntriesCompanion(
              status: const Value('sent'),
              // The screen reads what the server decided from here, so it never
              // recomputes money or guesses the next allowed statuses.
              responseJson: Value(
                reply is Map || reply is List ? jsonEncode(reply) : null,
              ),
            ),
          );
        } on ApiException catch (error) {
          if (error.isOffline) rethrow;
          await (_db.update(
            _db.outboxEntries,
          )..where((t) => t.id.equals(entry.id))).write(
            OutboxEntriesCompanion(
              status: const Value('failed'),
              attempts: Value(entry.attempts + 1),
              lastError: Value(error.message),
            ),
          );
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
      // 409 is a real refusal, not a duplicate: the same uuid is already used
      // on another branch. Keep the reason and stop retrying it in a loop.
      if (error.statusCode == 409 && pending.isNotEmpty) {
        for (final row in pending) {
          await (_db.update(
            _db.offlineOrders,
          )..where((t) => t.uuid.equals(row.uuid))).write(
            OfflineOrdersCompanion(
              status: const Value('failed'),
              lastError: Value(error.message),
            ),
          );
        }
      }
      _controller.add(null);
      return SyncOutcome(
        error: error.message,
        failed: error.statusCode == 409 ? pending.length : 0,
        online: online,
      );
    }
  }

  /// The route an outbox row belongs to. A payment carries the order it settles
  /// in its own payload, so it never lands on a placeholder order.
  String _pathFor(String kind, Map<String, dynamic> payload) => switch (kind) {
    'payment' => '/pos/orders/${payload['order_id'] ?? payload['id']}/pay',
    'audit' => '/pos/audit-logs',
    'kot' => '/pos/orders/${payload['order_id']}/kot',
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
