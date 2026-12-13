import 'dart:async';

import 'package:flutter/foundation.dart';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../db/database.dart';
import 'device_profile.dart';
import 'settings_sync.dart';
import '../diag/trace.dart';
import '../json.dart';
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
typedef Refusal = ({String uuid, String label, String reason, bool needsTable});

class SyncService {
  SyncService(this._db, this._api, this._session);

  final PosDatabase _db;
  final ApiClient _api;
  final Session Function() _session;
  final _uuid = const Uuid();

  bool online = true;
  DateTime? lastSyncedAt;

  // A server hiccup (5xx, 429, expired sign-in) leaves the row queued for the next sync; only a row
  // that keeps hitting one is set aside for review, so it cannot hold the queue back for ever.
  static const _hiccupLimit = 5;
  final _hiccups = <String, int>{};

  static bool _isHiccup(ApiException error) =>
      error.failure == ApiFailure.server ||
      error.failure == ApiFailure.unauthorized ||
      error.statusCode == 408 ||
      error.statusCode == 429;

  bool _keepQueued(String uuid, ApiException error) {
    // A suspended or expired restaurant still keeps its sales, to send once the plan is renewed.
    if (error.isOffline || accountLockCodes.contains(error.code)) return true;
    if (!_isHiccup(error)) return false;
    final count = (_hiccups[uuid] ?? 0) + 1;
    _hiccups[uuid] = count;
    return count < _hiccupLimit;
  }
  final _controller = StreamController<void>.broadcast();
  Future<SyncOutcome>? _flushing;

  static const _profileKey = 'device.profile';
  static const _counterKey = 'device.counter';

  // A write saved on the device waits this long for the server before the cashier moves on.
  static const _patience = Duration(milliseconds: 700);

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

  /// Rows of one kind still waiting to go up, oldest first.
  Future<List<OutboxEntry>> pendingOfKind(String kind) =>
      (_db.select(_db.outboxEntries)
            ..where((t) => t.kind.equals(kind) & t.status.equals('pending'))
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .get();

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

  // What the server refused and why, newest first, for the sync page.
  Future<List<String>> refusals() async {
    if (kIsWeb) return const [];
    final outbox = await (_db.select(_db.outboxEntries)
          ..where((t) => t.status.equals('failed'))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    final orders = await failedOrders();
    return [
      for (final order in orders) 'طلب ${order.tempNumber}: ${order.lastError ?? ''}',
      for (final entry in outbox) '${_kindLabel(entry.kind)}: ${entry.lastError ?? ''}',
    ];
  }

  String _kindLabel(String kind) => switch (kind) {
        'payment' => 'دفعة',
        'kot' => 'تذكرة مطبخ',
        'shift_open' => 'فتح وردية',
        'shift_close' => 'إغلاق وردية',
        'order_action' => 'تعديل طلب',
        'order_items' => 'إضافة أصناف',
        _ => 'حركة درج',
      };

  Future<List<Refusal>> refusedItems() async {
    if (kIsWeb) return const [];
    final outbox = await (_db.select(_db.outboxEntries)
          ..where((t) => t.status.equals('failed'))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    return [
      for (final order in await failedOrders())
        (
          uuid: order.uuid,
          label: 'طلب ${order.tempNumber}',
          reason: order.lastError ?? 'رفض السيرفر الطلب دون توضيح السبب.',
          needsTable: _needsTable(order.payload),
        ),
      for (final entry in outbox)
        (
          uuid: entry.uuid,
          label: _refusalLabel(entry),
          reason: entry.lastError ?? 'رفض السيرفر العملية دون توضيح السبب.',
          needsTable: false,
        ),
    ];
  }

  bool _needsTable(String payload) {
    final order = asMap(jsonDecode(payload));
    return order['order_type'] == 'dine_in' && asInt(order['table_id']) == null;
  }

  String _refusalLabel(OutboxEntry entry) {
    final payload = asMap(jsonDecode(entry.payload));
    final orderId = payload['order_id'];
    return switch (entry.kind) {
      'payment' => 'دفعة ${payload['amount']} ج.م (${payload['method']}) للطلب رقم $orderId على السيرفر',
      'kot' => 'تذكرة مطبخ للطلب رقم $orderId على السيرفر',
      'order_action' => '${payload['label']}',
      'order_items' => 'إضافة أصناف على الطلب رقم $orderId',
      _ => _kindLabel(entry.kind),
    };
  }

  Future<int> refusedCount() async => (await refusedItems()).length;

  Future<void> retryOne(String uuid) async {
    if (kIsWeb) return;
    await (_db.update(_db.outboxEntries)..where((t) => t.uuid.equals(uuid)))
        .write(const OutboxEntriesCompanion(status: Value('pending'), lastError: Value(null)));
    await (_db.update(_db.offlineOrders)..where((t) => t.uuid.equals(uuid)))
        .write(const OfflineOrdersCompanion(status: Value('pending'), lastError: Value(null)));
    _controller.add(null);
  }

  // Kept on the device with its details for the record; it only stops being sent.
  Future<void> markReviewed(String uuid) async {
    if (kIsWeb) return;
    await (_db.update(_db.outboxEntries)..where((t) => t.uuid.equals(uuid)))
        .write(const OutboxEntriesCompanion(status: Value('reviewed')));
    await (_db.update(_db.offlineOrders)..where((t) => t.uuid.equals(uuid)))
        .write(const OfflineOrdersCompanion(status: Value('reviewed')));
    _controller.add(null);
  }

  Future<void> setOfflineTable(String uuid, int tableId) async {
    if (kIsWeb) return;
    final row = await (_db.select(_db.offlineOrders)..where((t) => t.uuid.equals(uuid))).getSingleOrNull();
    if (row == null) return;
    final payload = {...asMap(jsonDecode(row.payload)), 'table_id': tableId};
    await (_db.update(_db.offlineOrders)..where((t) => t.uuid.equals(uuid))).write(
      OfflineOrdersCompanion(payload: Value(jsonEncode(payload)), status: const Value('pending'), lastError: const Value(null)),
    );
    _controller.add(null);
  }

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
            userId: Value(userId ?? _session().userId),
            // Queuing a uuid again is a retry, so a refused row goes back in line.
            status: const Value('pending'),
            lastError: const Value(null),
          ),
        );
    _controller.add(null);
  }

  /// An order action that must not be lost to a dropped line: sent now when the
  /// server answers, kept in the queue when it does not. True when it was queued.
  Future<bool> sendOrQueue(
    String method,
    String path, {
    Map<String, dynamic> body = const {},
    required String label,
  }) async {
    if (!kIsWeb && (await deviceProfile()).savesLocallyFirst) {
      return _queueFirst(
        'order_action',
        {'method': method, 'path': path, 'body': body, 'label': label},
      );
    }
    try {
      await _call(method, path, body);
      return false;
    } on ApiException catch (error) {
      if (!error.isOffline || kIsWeb) rethrow;
      await queueOutbox(
        kind: 'order_action',
        uuid: const Uuid().v4(),
        payload: {'method': method, 'path': path, 'body': body, 'label': label},
      );
      return true;
    }
  }

  /// Lines added to an open order, saved on the device first. The kitchen ticket
  /// for them goes up in the same step, so a retry never prints them twice.
  /// True while it is still waiting for the server.
  Future<bool> queueOrderItems({
    required int orderId,
    required List<Map<String, dynamic>> items,
    required bool kot,
  }) {
    final uuid = _uuid.v4();
    return _queueFirst('order_items', {
      'order_id': orderId,
      'items': [for (final item in items) {...item, 'action': 'add'}],
      'uuid': uuid,
      if (kot) 'kot_uuid': _uuid.v4(),
    }, uuid: uuid);
  }

  // Written to the queue at once, then given a moment to reach the server. A refusal
  // in that moment is said on the screen right away instead of only in the refused list.
  Future<bool> _queueFirst(String kind, Map<String, dynamic> payload, {String? uuid}) async {
    final key = uuid ?? _uuid.v4();
    await queueOutbox(kind: kind, uuid: key, payload: payload);
    final row = await settle(key);
    if (row?.status == 'failed') {
      await markReviewed(key);
      throw ApiException(
        failure: ApiFailure.validation,
        message: row?.lastError ?? 'رفض السيرفر العملية.',
      );
    }
    return row?.status != 'sent';
  }

  /// The row of a write just queued, after the upload had its chance. With device-first
  /// saving on, a slow line only gets [_patience]; the upload carries on behind the cashier.
  Future<OutboxEntry?> settle(String uuid) async {
    final upload = flush();
    if ((await deviceProfile()).savesLocallyFirst) {
      try {
        await upload.timeout(_patience);
      } on TimeoutException {
        trace('outbox $uuid still uploading');
      }
    } else {
      await upload;
    }
    return outboxRow(uuid);
  }

  Future<DeviceProfile> deviceProfile() async {
    if (kIsWeb) return const DeviceProfile();
    final raw = await _db.readKv(_profileKey);
    return raw == null ? const DeviceProfile() : DeviceProfile.fromJson(asMap(jsonDecode(raw)));
  }

  /// Asks the server for this till's code and the branch switch. Kept on the device,
  /// so a till started without internet still numbers its orders.
  Future<DeviceProfile> refreshDeviceProfile() async {
    final reply = asMap(await _api.get('/pos/device', withMachine: true));
    final profile = DeviceProfile.fromJson(reply['data'] is Map ? asMap(reply['data']) : reply);
    if (!kIsWeb) await _db.writeKv(_profileKey, jsonEncode(profile.toJson()));
    return profile;
  }

  /// Turns device-first saving on or off for the whole branch. Needs Manage Settings on the server.
  Future<DeviceProfile> setOfflineFirst(bool value) async {
    await _api.put('/pos/policies', body: {'offline_first': value});
    return refreshDeviceProfile();
  }

  /// Saves a new order on the device with the till's next number, in one step with
  /// the counter, so a crash can never hand the same number out twice. The same
  /// uuid saved again returns the number it already has.
  Future<String> saveLocalOrder({
    required String uuid,
    required Map<String, dynamic> payload,
    required DeviceProfile profile,
    required int? userId,
    required String? userName,
  }) async {
    final number = await _db.transaction(() async {
      final saved = await (_db.select(_db.offlineOrders)..where((t) => t.uuid.equals(uuid))).getSingleOrNull();
      if (saved != null) return saved.tempNumber;
      final used = int.tryParse(await _db.readKv(_counterKey) ?? '') ?? 0;
      final next = (used > profile.lastNumber ? used : profile.lastNumber) + 1;
      final number = profile.number(next);
      final createdAt = DateTime.now();
      await _db.into(_db.offlineOrders).insert(
            OfflineOrdersCompanion.insert(
              uuid: uuid,
              payload: jsonEncode({
                ...payload,
                'device_number': number,
                'device_created_at': createdAt.toUtc().toIso8601String(),
              }),
              createdAt: createdAt,
              tempNumber: number,
              userId: Value(userId),
              userName: Value(userName),
            ),
          );
      await _db.writeKv(_counterKey, '$next');
      return number;
    });
    _controller.add(null);
    return number;
  }

  /// The order the server made from one saved on this device, once it is up.
  Future<int?> uploadedOrderId(String uuid) async {
    if (kIsWeb) return null;
    final row = await (_db.select(_db.offlineOrders)..where((t) => t.uuid.equals(uuid))).getSingleOrNull();
    return row?.status == 'synced' ? row?.orderId : null;
  }

  Future<dynamic> _call(String method, String path, Map<String, dynamic> body) => switch (method) {
        'PUT' => _api.put(path, body: body),
        'DELETE' => _api.delete(path),
        _ => _api.post(path, body: body),
      };

  Future<String?> refusedPaymentUuid(int orderId) async {
    if (kIsWeb) return null;
    final refused = await (_db.select(_db.outboxEntries)
          ..where((t) => t.kind.equals('payment') & t.status.equals('failed')))
        .get();
    for (final entry in refused) {
      if (asInt(asMap(jsonDecode(entry.payload))['order_id']) == orderId) return entry.uuid;
    }
    return null;
  }

  /// The receipt number for an order taken offline: a short device tag and a
  /// counter that survives restarts, so two tills or two days never repeat one.
  Future<String> nextOfflineNumber(String deviceTag) async {
    final count = kIsWeb ? 0 : await _db.offlineOrders.count().getSingle();
    final tag = deviceTag.replaceAll(RegExp('[^A-Za-z0-9]'), '');
    final short = tag.length > 4 ? tag.substring(tag.length - 4) : tag;
    return 'OFF-${short.toUpperCase()}-${count + 1}';
  }

  /// Payment taken on an order that only exists on this device yet; it goes up
  /// with the order in the same sync entry.
  /// The uuid of an order this device saved, found by the number the cashier
  /// sees. The copy kept in memory is gone after a restart; the row is not.
  Future<String?> offlineUuidOf({required String? tempNumber}) async {
    if (kIsWeb || tempNumber == null || tempNumber.isEmpty) return null;
    final row =
        await (_db.select(_db.offlineOrders)
              ..where((t) => t.tempNumber.equals(tempNumber))
              ..orderBy([
                (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
              ])
              ..limit(1))
            .getSingleOrNull();
    return row?.uuid;
  }

  Future<void> attachOfflinePayment({
    required String uuid,
    required Map<String, dynamic> payment,
  }) async {
    if (kIsWeb) return;
    // One step with the upload's own write, so a payment taken while its order is
    // going up lands either on the row or in the queue, never in between.
    await _db.transaction(() async {
      final row =
          await (_db.select(_db.offlineOrders)..where((t) => t.uuid.equals(uuid)))
              .getSingleOrNull();
      final orderId = row?.orderId;
      // A row the sync already uploaded is never read again, so a payment parked
      // on it would stay on the device forever. Send it as its own outbox entry.
      if (row != null && row.status == 'synced' && orderId != null) {
        await queueOutbox(
          kind: 'payment',
          uuid: payment['uuid']?.toString() ?? uuid,
          payload: {...payment, 'order_id': orderId},
          userId: row.userId,
        );
        return;
      }
      await (_db.update(_db.offlineOrders)..where((t) => t.uuid.equals(uuid)))
          .write(OfflineOrdersCompanion(paymentJson: Value(jsonEncode(payment))));
    });
    _controller.add(null);
  }

  /// The token of the staff member who took an offline order, when it is not
  /// the cashier signed in now. Null keeps the current token.
  Future<String?> _tokenOf(int? userId) async {
    if (userId == null || userId == _session().userId) return null;
    final row = await (_db.select(
      _db.staffCredentials,
    )..where((t) => t.userId.equals(userId))).getSingleOrNull();
    return row?.token;
  }

  /// Drains everything that is waiting. Safe to call often; it is a no-op when
  /// the queue is empty or the device is offline.
  Future<SyncOutcome> flush() {
    // One upload at a time: two at once sent the same order twice and the second
    // could be marked refused while the first created it.
    final previous = _flushing;
    final next = previous == null ? _drain() : previous.then((_) => _drain());
    _flushing = next;
    unawaited(next.whenComplete(() {
      if (identical(_flushing, next)) _flushing = null;
    }));
    return next;
  }

  Future<SyncOutcome> _drain() async {
    if (kIsWeb) return const SyncOutcome(online: true);
    final session = _session();
    if (!session.isActivated) return const SyncOutcome(online: false);

    var created = 0;
    var duplicate = 0;
    var failed = 0;
    var sentAudit = 0;

    try {
      // A shift opened offline must exist before its sales are uploaded into it.
      await _flushOutbox(shiftOpens: true);

      final waiting =
          await (_db.select(_db.offlineOrders)
                ..where((t) => t.status.equals('pending'))
                ..orderBy([(t) => OrderingTerm(expression: t.createdAt)])
                ..limit(50))
              .get();

      final legacy = <OfflineOrder>[];
      for (final row in waiting) {
        if (!asMap(jsonDecode(row.payload)).containsKey('device_number')) {
          legacy.add(row);
        } else if (await _uploadLocalOrder(row)) {
          created++;
        } else {
          failed++;
        }
      }
      final pending = legacy;

      if (pending.isNotEmpty) {
        // `order_type` is required on create and the sync route runs the same
        // check, so an order that lacks it is refused here with a message
        // instead of being sent to fail on the server.
        final readyByUser = <int?, List<Map<String, dynamic>>>{};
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
                  'الطلب بدون نوع (صالة / توصيل / استلام)، فرُفض على الجهاز قبل إرساله إلى السيرفر.',
                ),
              ),
            );
            continue;
          }
          // UTC with its offset: a bare local time was read as UTC and moved
          // every offline order two hours back on the server.
          readyByUser.putIfAbsent(row.userId, () => []).add({
            'uuid': row.uuid,
            'created_at': row.createdAt.toUtc().toIso8601String(),
            'payload': payload,
            if (row.paymentJson != null)
              'payment': jsonDecode(row.paymentJson!),
            'offline_approved_by': null,
          });
        }
        if (readyByUser.isNotEmpty) {
          // Results come back per order, keyed by the uuid we sent. Never trust
          // the array order: a batch that comes back shuffled must not mark the
          // wrong order as synced.
          final byUuid = <String, Map<String, dynamic>>{};
          final unanswered = <String>{};
          ApiException? hiccup;
          for (final entry in readyByUser.entries) {
            final Object? response;
            try {
              response = await _api.post(
                '/pos/sync/orders',
                body: {'orders': entry.value},
                asUser: await _tokenOf(entry.key),
              );
            } on ApiException catch (error) {
              trace('offline orders upload failed: ${error.message}');
              // An order batch that times out stays queued; the payments and shift writes below still go.
              if (error.isOffline) {
                unanswered.addAll([for (final order in entry.value) order['uuid'] as String]);
                continue;
              }
              final retry = [for (final order in entry.value) order['uuid'] as String].where((uuid) => _keepQueued(uuid, error)).toList();
              if (retry.isNotEmpty) {
                unanswered.addAll(retry);
                hiccup = error;
              }
              // One cashier's refused batch must not hold back everyone else's payments.
              for (final order in entry.value) {
                if (retry.contains(order['uuid'])) continue;
                byUuid[order['uuid'] as String] = {
                  'status': 'failed',
                  'message': error.message,
                };
              }
              continue;
            }
            for (final item in _asList(response)) {
              if (item is Map && item['uuid'] != null) {
                byUuid[item['uuid'].toString()] = Map<String, dynamic>.from(
                  item,
                );
              }
            }
          }
          for (final row in pending) {
            if (unanswered.contains(row.uuid)) continue;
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
                              ? 'لم يرد السيرفر على هذا الطلب في الدفعة.'
                              : 'رفض السيرفر الطلب دون توضيح السبب.')
                        : reason,
                  ),
                ),
              );
            }
          }
          // Shift closes and payments wait until the sales before them reached the server.
          if (hiccup != null) throw hiccup;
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
                'happened_at': e.happenedAt.toUtc().toIso8601String(),
                'amount': e.amountMinor == null ? null : e.amountMinor! / 100,
                'order_id': e.orderId,
                'approved_by': e.approvedBy,
                'needs_review': e.needsReview,
                if (e.details != null) 'details': jsonDecode(e.details!),
              },
          ],
        };
        try {
          await _api.post('/pos/audit-logs', body: body, withMachine: true);
          sentAudit = events.length;
          // Only the rows in this upload: events past the first hundred are still waiting.
          await (_db.update(_db.auditEvents)
                ..where((t) => t.clientUuid.isIn([for (final e in events) e.clientUuid])))
              .write(const AuditEventsCompanion(uploaded: Value(true)));
        } on ApiException catch (error) {
          // A refused audit upload is retried next time; it must not stop the payments below.
          trace('audit upload failed: ${error.message}');
        }
      }

      // Shift closes and drawer movements come after the sales they follow.
      await _flushOutbox(shiftOpens: false);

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
    } catch (error) {
      // A local database failure used to escape here silently and stop every upload after it.
      trace('sync stopped: $error');
      _controller.add(null);
      return SyncOutcome(error: '$error', online: online);
    }
  }

  // An order saved on this device first goes up on the normal create route, so the
  // Hub can take it while the internet is down; the uuid keeps it from being made twice.
  Future<bool> _uploadLocalOrder(OfflineOrder row) async {
    final Object? reply;
    try {
      reply = await _api.post(
        '/pos/orders',
        body: asMap(jsonDecode(row.payload)),
        withMachine: true,
        asUser: await _tokenOf(row.userId),
      );
    } on ApiException catch (error) {
      if (_keepQueued(row.uuid, error)) rethrow;
      await _refuseOrder(row.uuid, error.message);
      return false;
    }
    final answer = asMap(reply);
    final order = asMap(answer['order']).isEmpty ? answer : asMap(answer['order']);
    final orderId = asInt(order['id']);
    if (orderId == null) {
      await _refuseOrder(row.uuid, 'لم يرجع السيرفر رقم الطلب بعد حفظه.');
      return false;
    }
    await _db.transaction(() async {
      final current = await (_db.select(_db.offlineOrders)..where((t) => t.uuid.equals(row.uuid))).getSingle();
      await (_db.update(_db.offlineOrders)..where((t) => t.uuid.equals(row.uuid))).write(
        OfflineOrdersCompanion(
          status: const Value('synced'),
          orderId: Value(orderId),
          realNumber: Value(asString(order['order_number'])),
          lastError: const Value(null),
        ),
      );
      final payment = current.paymentJson;
      if (payment == null) return;
      final body = asMap(jsonDecode(payment));
      await queueOutbox(
        kind: 'payment',
        uuid: body['uuid']?.toString() ?? _uuid.v4(),
        payload: {...body, 'order_id': orderId},
        userId: row.userId,
      );
    });
    return true;
  }

  Future<void> _refuseOrder(String uuid, String reason) =>
      (_db.update(_db.offlineOrders)..where((t) => t.uuid.equals(uuid))).write(
        OfflineOrdersCompanion(status: const Value('failed'), lastError: Value(reason)),
      );

  Future<void> _flushOutbox({required bool shiftOpens}) async {
    final queued =
        await (_db.select(_db.outboxEntries)
              ..where(
                (t) =>
                    t.status.equals('pending') &
                    (shiftOpens
                        ? t.kind.equals('shift_open')
                        : t.kind.equals('shift_open').not()),
              )
              ..orderBy([(t) => OrderingTerm(expression: t.createdAt)])
              ..limit(50))
            .get();
    for (final queuedEntry in queued) {
      // Re-read: an earlier reply in this batch may have swapped a temporary id in it, or a delete dropped it.
      final entry = await (_db.select(_db.outboxEntries)..where((t) => t.id.equals(queuedEntry.id)))
          .getSingleOrNull();
      if (entry == null || entry.status != 'pending') continue;
      try {
        final payload = Map<String, dynamic>.from(
          jsonDecode(entry.payload) as Map,
        );
        if (entry.kind == 'shift_close' && payload['session_id'] == null) {
          final sessionId = await _openedSessionId(entry, payload['open_uuid']);
          if (sessionId == null) continue;
          payload['session_id'] = sessionId;
        }
        final reply = await _push(entry, payload);
        if (SettingsSync.kinds.contains(entry.kind)) {
          await SettingsSync(_db).applyReply(entry.kind, payload, reply);
        }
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
        trace('outbox ${entry.kind} ${entry.uuid} failed: ${error.message}');
        if (_keepQueued(entry.uuid, error)) rethrow;
        final reason = _refusalReason(error);
        await _markFailed(entry, reason);
        // إعدادات محفوظة محليًا: الصف بيفضل معلّم والسبب بيتعرض على الشاشة.
        if (SettingsSync.kinds.contains(entry.kind)) {
          await SettingsSync(_db).applyFailure(
            entry.kind,
            Map<String, dynamic>.from(jsonDecode(entry.payload) as Map),
            reason ?? 'رفض السيرفر الحفظ.',
          );
        }
      }
    }
  }

  /// Settings rows have their own verbs; everything else is a POST to the
  /// order path, which is what the queue was built for.
  Future<dynamic> _push(OutboxEntry entry, Map<String, dynamic> payload) async {
    if (entry.kind == 'order_action') {
      return _call('${payload['method']}', '${payload['path']}', asMap(payload['body']));
    }
    if (entry.kind == 'order_items') return _pushItems(payload);
    if (!SettingsSync.kinds.contains(entry.kind)) {
      return _api.post(
        _pathFor(entry.kind, payload),
        body: outboxBody(payload),
        withMachine: _cashRegisterKinds.contains(entry.kind),
        asUser: await _tokenOf(entry.userId),
      );
    }
    final body = Map<String, dynamic>.from(payload)..remove('local_id');
    return switch (entry.kind) {
      'tax_delete' => _api.delete(_pathFor(entry.kind, payload)),
      'tax_save' || 'role_save' || 'area_save' || 'table_save' ||
          'printer_save' || 'staff_save' || 'menu_category_save' ||
          'menu_item_save' when payload['id'] == null =>
        _api.post(_pathFor(entry.kind, payload), body: body),
      'role_delete' || 'area_delete' || 'table_delete' || 'printer_delete' ||
      'staff_delete' || 'menu_category_delete' || 'menu_item_delete' =>
        _api.delete(_pathFor(entry.kind, payload)),
      _ => _api.put(_pathFor(entry.kind, payload), body: body),
    };
  }

  // The server answers a repeated uuid with the first result, so a retry after a lost
  // reply gets the same new line ids and the kitchen ticket for them is not doubled.
  Future<dynamic> _pushItems(Map<String, dynamic> payload) async {
    final orderId = payload['order_id'];
    final reply = asMap(await _api.put(
      '/pos/orders/$orderId/items',
      body: {'items': payload['items'], 'recalculate_totals': true, 'uuid': payload['uuid']},
    ));
    final added = [
      if (reply['added_items'] is List)
        for (final raw in reply['added_items'] as List) ?asInt(raw),
    ];
    final kotUuid = payload['kot_uuid'];
    if (kotUuid != null && added.isNotEmpty) {
      await _api.post('/pos/orders/$orderId/kot', body: {'order_item_ids': added, 'uuid': kotUuid});
    }
    return reply;
  }

  static const _cashRegisterKinds = {
    'shift_open',
    'shift_close',
    'cash_in',
    'cash_out',
    'safe_drop',
  };

  // The server id of a shift that was opened offline, once its open went up.
  Future<int?> _openedSessionId(OutboxEntry close, Object? openUuid) async {
    final open = await outboxRow('$openUuid');
    if (open == null || open.status == 'failed') {
      await _markFailed(close, 'رفض السيرفر فتح الوردية، فلم يتم إغلاقها.');
      return null;
    }
    final raw = open.responseJson;
    if (raw == null) return null;
    final reply = asMap(jsonDecode(raw));
    return asInt(reply['id']) ?? asInt(asMap(reply['session'])['id']);
  }

  String _refusalReason(ApiException error) => switch (error.statusCode) {
        404 || 410 => 'الطلب لم يعد موجودًا على السيرفر: حُذف أو دُمج من لوحة التحكم. راجع الدفعة مع المدير.',
        _ => error.message,
      };

  Future<void> _markFailed(OutboxEntry entry, String reason) =>
      (_db.update(
        _db.outboxEntries,
      )..where((t) => t.id.equals(entry.id))).write(
        OutboxEntriesCompanion(
          status: const Value('failed'),
          attempts: Value(entry.attempts + 1),
          lastError: Value(reason),
        ),
      );

  /// The route an outbox row belongs to. A payment carries the order it settles
  /// in its own payload, so it never lands on a placeholder order.
  String _pathFor(String kind, Map<String, dynamic> payload) => switch (kind) {
    'payment' => '/pos/orders/${payload['order_id'] ?? payload['id']}/pay',
    'audit' => '/pos/audit-logs',
    'kot' => '/pos/orders/${payload['order_id']}/kot',
    'shift_open' => '/pos/cash-register/sessions/open',
    'shift_close' =>
      '/pos/cash-register/sessions/${payload['session_id']}/close',
    'cash_in' => '/pos/cash-register/transactions/cash-in',
    'cash_out' => '/pos/cash-register/transactions/cash-out',
    'safe_drop' => '/pos/cash-register/transactions/safe-drop',
    'tax_settings' => '/pos/tax-settings',
    'tax_save' => payload['id'] == null
        ? '/pos/taxes'
        : '/pos/taxes/${payload['id']}',
    'tax_delete' => '/pos/taxes/${payload['id']}',
    'receipt_settings' => '/platform/receipt-settings',
    'restaurant_profile' => '/pos/restaurant',
    'role_save' =>
      payload['id'] == null ? '/pos/roles' : '/pos/roles/${payload['id']}',
    'role_delete' => '/pos/roles/${payload['id']}',
    'area_save' =>
      payload['id'] == null ? '/pos/areas' : '/pos/areas/${payload['id']}',
    'area_delete' => '/pos/areas/${payload['id']}',
    'table_save' =>
      payload['id'] == null ? '/pos/tables' : '/pos/tables/${payload['id']}',
    'table_delete' => '/pos/tables/${payload['id']}',
    'printer_save' =>
      payload['id'] == null ? '/platform/printers' : '/platform/printers/${payload['id']}',
    'printer_delete' => '/platform/printers/${payload['id']}',
    'staff_save' =>
      payload['id'] == null ? '/pos/staff' : '/pos/staff/${payload['id']}',
    'staff_delete' => '/pos/staff/${payload['id']}',
    'menu_category_save' =>
      payload['id'] == null ? '/pos/categories' : '/pos/categories/${payload['id']}',
    'menu_category_delete' => '/pos/categories/${payload['id']}',
    'menu_category_reorder' => '/pos/categories/reorder',
    'menu_item_save' =>
      payload['id'] == null ? '/pos/items' : '/pos/items/${payload['id']}',
    'menu_item_delete' => '/pos/items/${payload['id']}',
    'menu_item_reorder' => '/pos/items/reorder',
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

Map<String, dynamic> outboxBody(Map<String, dynamic> payload) =>
    // The host firewall refuses any body with a field named session_id.
    Map.of(payload)
      ..remove('session_id')
      ..remove('open_uuid');
