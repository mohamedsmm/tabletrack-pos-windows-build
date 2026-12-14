import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/database.dart';
import '../../../core/json.dart';

/// ملف المطعم محليًا أولًا. الاسم هو الحقل اللي الشاشة بتعدّله؛ والكائن كامل
/// بيتخزن كما رجع من السيرفر، فالـPUT بيرجّعه بنفس شكله بالاسم الجديد فقط.
class LocalRestaurantProfile {
  LocalRestaurantProfile(this._db, this._api, {this.branchId = 0});

  final PosDatabase _db;
  final ApiClient _api;
  final int branchId;

  static const _uuid = Uuid();

  /// الاسم كما هو محفوظ على الجهاز، أو من السيرفر أول مرة.
  Future<String> loadName() async {
    final row = await _row();
    // An unsent rename wins until it reaches the server.
    if (row != null && row.pendingSync) return row.name;
    try {
      final payload = asMap(await _api.get('/pos/restaurant'));
      final name = (payload['name'] ?? payload['restaurant_name'] ?? '').toString();
      await _write(name: name, payload: payload, pending: false);
      return name;
    } on ApiException {
      return row?.name ?? '';
    }
  }

  Future<RestaurantProfileRow?> _row() => (_db.select(_db.restaurantProfileRows)
        ..where((t) => t.branchId.equals(branchId)))
      .getSingleOrNull();

  Future<void> _write({
    required String name,
    required Map<String, dynamic> payload,
    required bool pending,
  }) async {
    await _db.into(_db.restaurantProfileRows).insertOnConflictUpdate(
          RestaurantProfileRowsCompanion.insert(
            branchId: Value(branchId),
            name: name,
            payloadJson: jsonEncode(payload),
            pendingSync: Value(pending),
            lastError: const Value(null),
            updatedAt: DateTime.now(),
          ),
        );
  }

  /// يحفظ الاسم على الجهاز ويضع الـPUT في الطابور بالاسم بس.
  Future<void> saveName(String name) => _save(
        name,
        (payload) => payload.containsKey('restaurant_name') && !payload.containsKey('name')
            ? {'restaurant_name': name}
            : {'name': name},
        {'name': name},
      );

  Future<void> savePhone(String phone) async =>
      _save((await _row())?.name ?? '', (_) => {'phone_number': phone}, {'phone_number': phone});

  Future<void> _save(String name, Map<String, dynamic> Function(Map<String, dynamic> payload) local, Map<String, dynamic> sent) async {
    final row = await _row();
    var payload = <String, dynamic>{};
    if (row != null) {
      payload = asMap(jsonDecode(row.payloadJson));
    } else {
      try {
        payload = asMap(await _api.get('/pos/restaurant'));
      } on ApiException {
        // بلا سيرفر ولا نسخة سابقة: بنبعت الحقل لوحده ونسيب السيرفر يكمّل.
        payload = {};
      }
    }
    payload.addAll(local(payload));
    await _write(name: name, payload: payload, pending: true);
    await _db.into(_db.outboxEntries).insert(
          OutboxEntriesCompanion.insert(
            uuid: _uuid.v4(),
            kind: 'restaurant_profile',
            // Only the changed field goes up, so fields changed on the dashboard meanwhile are not overwritten.
            payload: jsonEncode(sent),
            createdAt: DateTime.now(),
          ),
        );
  }

  Future<int> pendingCount() async => (await _row())?.pendingSync == true ? 1 : 0;

  Future<String?> lastError() async => (await _row())?.lastError;
}

// SUMMARY
// The restaurant's profile kept on the till first: its name and phone are saved on the device and
// queued for the server one field at a time, and the full server copy is kept for offline reads.
