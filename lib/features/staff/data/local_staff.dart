import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/database.dart';
import '../../../core/sync/settings_sync.dart';
import '../domain/models.dart';
import 'staff_repository.dart';

/// الموظفون محليًا أولًا، إلا تغيير كلمة المرور أو رمز الدخول: ده بيتسجل على
/// السيرفر فقط، لأن تخزينه في طابور الرفع معناه كلمة مرور مكتوبة على القرص.
class LocalStaff {
  LocalStaff(this._db, this._api);

  final PosDatabase _db;
  final ApiClient _api;

  static const _uuid = Uuid();

  StaffRepository get _remote => StaffRepository(_api);

  Future<List<StaffMember>> members() async {
    try {
      final list = await _remote.members();
      final pending = {
        for (final row in await (_db.select(_db.staffRows)..where((t) => t.pendingSync.equals(true))).get()) row.id,
      };
      await _db.transaction(() async {
        await (_db.delete(_db.staffRows)..where((t) => t.pendingSync.equals(false))).go();
        for (final member in list.where((member) => !pending.contains(member.id))) {
          await _write(member, pending: false);
        }
      });
    } on ApiException {
      // Offline: the last copy on the device stands.
    }
    final rows = await (_db.select(_db.staffRows)..where((t) => t.deleted.equals(false))).get();
    return [
      for (final row in rows)
        StaffMember(
          id: row.id,
          name: row.name,
          email: row.email,
          branchId: row.branchId,
          role: row.roleName,
          roleId: row.roleId,
          phone: row.phone,
          hasPin: row.hasPin,
          permissions: row.permissionsJson == null
              ? const []
              : [for (final p in (jsonDecode(row.permissionsJson!) as List)) '$p'],
        ),
    ];
  }

  Future<void> _write(StaffMember member, {required bool pending, int? forcedId}) async {
    final id = forcedId ?? member.id;
    await _db.into(_db.staffRows).insertOnConflictUpdate(
          StaffRowsCompanion.insert(
            id: Value(id),
            name: member.name,
            email: Value(member.email),
            branchId: Value(member.branchId),
            roleName: Value(member.role),
            roleId: Value(member.roleId),
            phone: Value(member.phone),
            hasPin: Value(member.hasPin),
            permissionsJson: Value(jsonEncode(member.permissions)),
            pendingSync: Value(pending),
            lastError: const Value(null),
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<int> _nextId() async {
    final row = await _db.customSelect('SELECT MIN(id) AS m FROM staff_rows').getSingleOrNull();
    final min = row?.read<int?>('m');
    return min == null || min >= 0 ? -1 : min - 1;
  }

  Future<void> _enqueue(String kind, Map<String, dynamic> payload) async {
    await _db.into(_db.outboxEntries).insert(
          OutboxEntriesCompanion.insert(
            uuid: _uuid.v4(),
            kind: kind,
            payload: jsonEncode(payload),
            createdAt: DateTime.now(),
          ),
        );
  }

  /// [body] هو نفس الشكل الذي كان يُرسل للسيرفر من شاشة الموظفين.
  Future<void> save(int? id, Map<String, dynamic> body) async {
    final carriesSecret = body.containsKey('password') || body.containsKey('pos_pin');
    if (carriesSecret) {
      // لا طابور لكلمة مرور: تُرسل مباشرة، ولو مفيش اتصال بتظهر رسالة.
      await _remote.save(id, body);
      return;
    }
    final localId = id ?? await _nextId();
    final existing =
        await (_db.select(_db.staffRows)..where((t) => t.id.equals(localId))).getSingleOrNull();
    await _db.into(_db.staffRows).insertOnConflictUpdate(
          StaffRowsCompanion.insert(
            id: Value(localId),
            name: (body['name'] as String?) ?? existing?.name ?? '',
            email: Value(body['email'] as String? ?? existing?.email),
            branchId: Value(existing?.branchId),
            roleName: Value(existing?.roleName),
            roleId: Value((body['role_id'] as int?) ?? existing?.roleId),
            phone: Value(body['phone_number'] as String? ?? existing?.phone),
            hasPin: Value(existing?.hasPin ?? false),
            permissionsJson: Value(existing?.permissionsJson),
            pendingSync: const Value(true),
            updatedAt: DateTime.now(),
          ),
        );
    await _enqueue('staff_save', {'id': id, 'local_id': localId, ...body});
  }

  Future<int> pendingCount() async {
    final rows = await (_db.select(_db.staffRows)..where((t) => t.pendingSync.equals(true))).get();
    return rows.length;
  }

  Future<String?> lastError() async {
    final rows = await (_db.select(_db.staffRows)..where((t) => t.lastError.isNotNull())).get();
    return rows.isEmpty ? null : rows.first.lastError;
  }

  Future<void> delete(int id) async {
    if (id < 0) {
      await SettingsSync(_db).dropUnsent('staff_save', id);
      await (_db.delete(_db.staffRows)..where((t) => t.id.equals(id))).go();
      return;
    }
    await (_db.update(_db.staffRows)..where((t) => t.id.equals(id))).write(
      StaffRowsCompanion(
        deleted: const Value(true),
        pendingSync: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await _enqueue('staff_delete', {'id': id});
  }
}
