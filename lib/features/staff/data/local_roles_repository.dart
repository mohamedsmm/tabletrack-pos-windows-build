import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/database.dart';
import '../../../core/sync/settings_sync.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

/// الأدوار محليًا أولًا: الشاشة بتقرأ من جدول الجهاز، وأول مرة بتتبنى من
/// GET /pos/roles. إضافة أو تعديل أو حذف بيكتب محليًا ويحط الطلب في الطابور.
class LocalRolesRepository {
  LocalRolesRepository(this._db, this._api);

  final PosDatabase _db;
  final ApiClient _api;

  static const _uuid = Uuid();

  Future<List<StaffRole>> load() async {
    final rows = await (_db.select(_db.roleRows)..where((t) => t.deleted.equals(false))).get();
    if (rows.isEmpty) {
      try {
        final remote = await _api.get('/pos/roles');
        final roles = asMapList(remote).map(StaffRole.fromJson).toList();
        for (final role in roles) {
          await _db.into(_db.roleRows).insertOnConflictUpdate(
                RoleRowsCompanion.insert(
                  id: Value(role.id),
                  name: role.name,
                  usersCount: Value(role.usersCount),
                  permissionsJson: Value(jsonEncode(role.permissions)),
                  updatedAt: DateTime.now(),
                ),
              );
        }
        return roles;
      } on ApiException {
        return const [];
      }
    }
    return [
      for (final row in rows)
        StaffRole(
          id: row.id,
          name: row.name,
          usersCount: row.usersCount,
          permissions: row.permissionsJson == null
              ? const []
              : [for (final name in (jsonDecode(row.permissionsJson!) as List)) '$name'],
        ),
    ];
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

  /// يحفظ اسم الدور. الصلاحيات بترجع كما هي عشان الـPUT يبعت الشكل اللي
  /// السيرفر بعته، مش شكل من عندنا.
  Future<void> save({int? id, required String name, List<String>? permissions}) async {
    var rowId = id;
    if (rowId == null) {
      final lowest = await _db.customSelect('SELECT MIN(id) AS m FROM role_rows').getSingleOrNull();
      final min = lowest?.read<int?>('m');
      rowId = min == null || min >= 0 ? -1 : min - 1;
    }
    final existing =
        await (_db.select(_db.roleRows)..where((t) => t.id.equals(rowId!))).getSingleOrNull();
    final perms = permissions ??
        (existing?.permissionsJson == null
            ? const <String>[]
            : [for (final p in (jsonDecode(existing!.permissionsJson!) as List)) '$p']);
    await _db.into(_db.roleRows).insertOnConflictUpdate(
          RoleRowsCompanion.insert(
            id: Value(rowId),
            name: name,
            usersCount: Value(existing?.usersCount ?? 0),
            permissionsJson: Value(jsonEncode(perms)),
            pendingSync: const Value(true),
            updatedAt: DateTime.now(),
          ),
        );
    await _enqueue('role_save', {
      'id': id,
      'local_id': rowId,
      'name': name,
      'permissions': perms,
    });
  }

  Future<void> delete(int id) async {
    if (id < 0) {
      await SettingsSync(_db).dropUnsent('role_save', id);
      await (_db.delete(_db.roleRows)..where((t) => t.id.equals(id))).go();
      return;
    }
    await (_db.update(_db.roleRows)..where((t) => t.id.equals(id))).write(
      RoleRowsCompanion(
        deleted: const Value(true),
        pendingSync: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await _enqueue('role_delete', {'id': id});
  }

  Future<int> pendingCount() async {
    final rows = await (_db.select(_db.roleRows)..where((t) => t.pendingSync.equals(true))).get();
    return rows.length;
  }

  Future<String?> lastError() async {
    final rows = await (_db.select(_db.roleRows)..where((t) => t.lastError.isNotNull())).get();
    return rows.isEmpty ? null : rows.first.lastError;
  }
}
