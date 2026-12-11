import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/database.dart';
import '../../../core/sync/settings_sync.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

/// الصالات والطاولات كإعداد: بتتقرأ من جداول الجهاز، وأول مرة بتتبنى من
/// /pos/areas و /pos/tables. كل كتابة بتتسجل محليًا وبتتحط في الطابور.
class LocalFloorSettings {
  LocalFloorSettings(this._db, this._api);

  final PosDatabase _db;
  final ApiClient _api;

  static const _uuid = Uuid();

  Future<List<Area>> loadAreas() async {
    final rows = await (_db.select(_db.areaRows)..where((t) => t.deleted.equals(false))).get();
    if (rows.isNotEmpty) {
      return [for (final row in rows) Area(id: row.id, name: row.name)];
    }
    try {
      final areas = asMapList(await _api.get('/pos/areas')).map(Area.fromJson).toList();
      for (final area in areas) {
        await _db.into(_db.areaRows).insertOnConflictUpdate(
              AreaRowsCompanion.insert(
                id: Value(area.id),
                name: area.name,
                updatedAt: DateTime.now(),
              ),
            );
      }
      return areas;
    } on ApiException {
      return const [];
    }
  }

  Future<List<PosTable>> loadTables() async {
    final rows = await (_db.select(_db.tableRows)..where((t) => t.deleted.equals(false))).get();
    if (rows.isNotEmpty) {
      return [
        for (final row in rows)
          PosTable(
            id: row.id,
            code: row.code,
            areaName: null,
            areaId: row.areaId,
            seats: row.seats,
          ),
      ];
    }
    try {
      final data = await _api.get('/pos/tables');
      final map = asMap(data);
      final list = asMapList(map['tables'] ?? map['data'] ?? data);
      final tables = list.map(PosTable.fromJson).toList();
      for (final table in tables) {
        await _db.into(_db.tableRows).insertOnConflictUpdate(
              TableRowsCompanion.insert(
                id: Value(table.id),
                code: table.code,
                areaId: Value(table.areaId),
                seats: Value(table.seats),
                updatedAt: DateTime.now(),
              ),
            );
      }
      return tables;
    } on ApiException {
      return const [];
    }
  }

  Future<int> _nextId(String table) async {
    final row = await _db.customSelect('SELECT MIN(id) AS m FROM $table').getSingleOrNull();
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

  Future<void> saveArea({int? id, required String name}) async {
    final rowId = id ?? await _nextId('area_rows');
    await _db.into(_db.areaRows).insertOnConflictUpdate(
          AreaRowsCompanion.insert(
            id: Value(rowId),
            name: name,
            pendingSync: const Value(true),
            updatedAt: DateTime.now(),
          ),
        );
    await _enqueue('area_save', {'id': id, 'local_id': rowId, 'area_name': name});
  }

  Future<void> deleteArea(int id) async {
    if (id < 0) {
      await SettingsSync(_db).dropUnsent('area_save', id);
      await (_db.delete(_db.areaRows)..where((t) => t.id.equals(id))).go();
      return;
    }
    await (_db.update(_db.areaRows)..where((t) => t.id.equals(id))).write(
      AreaRowsCompanion(deleted: const Value(true), pendingSync: const Value(true), updatedAt: Value(DateTime.now())),
    );
    await _enqueue('area_delete', {'id': id});
  }

  Future<void> saveTable({int? id, required String code, int? areaId, int seats = 0}) async {
    final rowId = id ?? await _nextId('table_rows');
    await _db.into(_db.tableRows).insertOnConflictUpdate(
          TableRowsCompanion.insert(
            id: Value(rowId),
            code: code,
            areaId: Value(areaId),
            seats: Value(seats),
            pendingSync: const Value(true),
            updatedAt: DateTime.now(),
          ),
        );
    await _enqueue('table_save', {
      'id': id,
      'local_id': rowId,
      'table_code': code,
      'area_id': areaId,
      'seating_capacity': seats,
    });
  }

  Future<void> deleteTable(int id) async {
    if (id < 0) {
      await SettingsSync(_db).dropUnsent('table_save', id);
      await (_db.delete(_db.tableRows)..where((t) => t.id.equals(id))).go();
      return;
    }
    await (_db.update(_db.tableRows)..where((t) => t.id.equals(id))).write(
      TableRowsCompanion(deleted: const Value(true), pendingSync: const Value(true), updatedAt: Value(DateTime.now())),
    );
    await _enqueue('table_delete', {'id': id});
  }

  Future<int> pendingCount() async {
    final areas = await (_db.select(_db.areaRows)..where((t) => t.pendingSync.equals(true))).get();
    final tables = await (_db.select(_db.tableRows)..where((t) => t.pendingSync.equals(true))).get();
    return areas.length + tables.length;
  }

  Future<String?> lastError() async {
    final areas = await (_db.select(_db.areaRows)..where((t) => t.lastError.isNotNull())).get();
    if (areas.isNotEmpty) return areas.first.lastError;
    final tables = await (_db.select(_db.tableRows)..where((t) => t.lastError.isNotNull())).get();
    return tables.isEmpty ? null : tables.first.lastError;
  }
}
