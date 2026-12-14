import 'dart:convert';

import 'package:drift/drift.dart';

import '../db/database.dart';

/// Applies the server's answer to a queued settings write back onto the local
/// row: the new id for a row created here, or the refusal that keeps the row
/// pending so the screen can show it. Core, not a feature, because the queue
/// belongs to the sync worker and the tables live next to it.
class SettingsSync {
  SettingsSync(this._db);

  final PosDatabase _db;

  static const kinds = {'tax_settings', 'tax_save', 'tax_delete', 'receipt_settings',
      'restaurant_profile',
      'role_save', 'role_delete',
      'area_save', 'area_delete', 'table_save', 'table_delete',
      'printer_save', 'printer_delete',
      'staff_save', 'staff_delete',
      'menu_category_save', 'menu_category_delete', 'menu_category_reorder',
      'menu_item_save', 'menu_item_delete', 'menu_item_reorder'};

  // Which keys of which queued writes can hold a row's temporary id, by the kind that creates the row.
  static const _references = <String, Map<String, List<String>>>{
    'tax_save': {'tax_save': ['id', 'local_id'], 'tax_delete': ['id']},
    'role_save': {'role_save': ['id', 'local_id'], 'role_delete': ['id'], 'staff_save': ['role_id']},
    'area_save': {'area_save': ['id', 'local_id'], 'area_delete': ['id'], 'table_save': ['area_id']},
    'table_save': {'table_save': ['id', 'local_id'], 'table_delete': ['id']},
    'printer_save': {'printer_save': ['id', 'local_id'], 'printer_delete': ['id']},
    'staff_save': {'staff_save': ['id', 'local_id'], 'staff_delete': ['id']},
    'menu_category_save': {
      'menu_category_save': ['id', 'local_id'],
      'menu_category_delete': ['id'],
      'menu_item_save': ['item_category_id'],
    },
    'menu_item_save': {'menu_item_save': ['id', 'local_id'], 'menu_item_delete': ['id']},
  };

  Future<void> applyReply(String kind, Map<String, dynamic> payload, Object? reply) async {
    final localId = payload['local_id'];
    final serverId = reply is Map && reply['data'] is Map ? reply['data']['id'] : null;
    if (localId is int && localId < 0 && serverId is int) {
      await _adopt(kind, localId, serverId);
    }
    switch (kind) {
      case 'tax_settings':
        await _db.update(_db.taxSettingsRows).write(
              const TaxSettingsRowsCompanion(pendingSync: Value(false), lastError: Value(null)),
            );
      case 'receipt_settings':
        await _db.update(_db.receiptSettingsRows).write(
              const ReceiptSettingsRowsCompanion(pendingSync: Value(false), lastError: Value(null)),
            );
      case 'restaurant_profile':
        await _db.update(_db.restaurantProfileRows).write(
              const RestaurantProfileRowsCompanion(pendingSync: Value(false), lastError: Value(null)),
            );
      case 'role_save':
        final localId = payload['local_id'];
        final server = reply is Map ? reply['data'] : null;
        final serverId = server is Map ? server['id'] : null;
        if (localId is int && serverId is int) {
          await (_db.delete(_db.roleRows)..where((t) => t.id.equals(localId))).go();
          await _db.into(_db.roleRows).insertOnConflictUpdate(
                RoleRowsCompanion.insert(
                  id: Value(serverId),
                  name: (payload['name'] as String?) ?? '',
                  permissionsJson: Value(jsonEncode(payload['permissions'] ?? const [])),
                  updatedAt: DateTime.now(),
                ),
              );
        } else {
          await (_db.update(_db.roleRows)
                ..where((t) => t.id.equals((payload['id'] as int?) ?? 0)))
              .write(const RoleRowsCompanion(pendingSync: Value(false), lastError: Value(null)));
        }
      case 'role_delete':
        final id = payload['id'];
        if (id is int && id > 0) {
          await (_db.delete(_db.roleRows)..where((t) => t.id.equals(id))).go();
        }
      case 'area_save':
        final localId = payload['local_id'];
        final serverId = reply is Map && reply['data'] is Map ? reply['data']['id'] : null;
        if (localId is int && serverId is int) {
          await (_db.delete(_db.areaRows)..where((t) => t.id.equals(localId))).go();
          await _db.into(_db.areaRows).insertOnConflictUpdate(
                AreaRowsCompanion.insert(
                  id: Value(serverId),
                  name: (payload['area_name'] as String?) ?? '',
                  updatedAt: DateTime.now(),
                ),
              );
        } else {
          await (_db.update(_db.areaRows)
                ..where((t) => t.id.equals((payload['id'] as int?) ?? 0)))
              .write(const AreaRowsCompanion(pendingSync: Value(false), lastError: Value(null)));
        }
      case 'table_save':
        final localId = payload['local_id'];
        final serverId = reply is Map && reply['data'] is Map ? reply['data']['id'] : null;
        if (localId is int && serverId is int) {
          await (_db.delete(_db.tableRows)..where((t) => t.id.equals(localId))).go();
          await _db.into(_db.tableRows).insertOnConflictUpdate(
                TableRowsCompanion.insert(
                  id: Value(serverId),
                  code: (payload['table_code'] as String?) ?? '',
                  areaId: Value(payload['area_id'] as int?),
                  seats: Value((payload['seating_capacity'] as int?) ?? 0),
                  updatedAt: DateTime.now(),
                ),
              );
        } else {
          await (_db.update(_db.tableRows)
                ..where((t) => t.id.equals((payload['id'] as int?) ?? 0)))
              .write(const TableRowsCompanion(pendingSync: Value(false), lastError: Value(null)));
        }
      case 'area_delete':
        final id = payload['id'];
        if (id is int && id > 0) {
          await (_db.delete(_db.areaRows)..where((t) => t.id.equals(id))).go();
        }
      case 'table_delete':
        final id = payload['id'];
        if (id is int && id > 0) {
          await (_db.delete(_db.tableRows)..where((t) => t.id.equals(id))).go();
        }
      case 'printer_save':
        final localId = payload['local_id'];
        final serverId = reply is Map && reply['data'] is Map ? reply['data']['id'] : null;
        if (localId is int && serverId is int) {
          await (_db.delete(_db.printerRows)..where((t) => t.id.equals(localId))).go();
          await _db.into(_db.printerRows).insertOnConflictUpdate(
                PrinterRowsCompanion.insert(
                  id: Value(serverId),
                  name: (payload['name'] as String?) ?? '',
                  paper: Value((payload['print_format'] as String?) ?? 'thermal80mm'),
                  kitchenIdsJson: Value(jsonEncode(payload['kitchen_ids'] ?? const [])),
                  isDefault: Value(payload['is_default'] == true),
                  isActive: Value(payload['is_active'] != false),
                  opensDrawer: Value(payload['opens_cash_drawer'] == true),
                  updatedAt: DateTime.now(),
                ),
              );
        } else {
          await (_db.update(_db.printerRows)
                ..where((t) => t.id.equals((payload['id'] as int?) ?? 0)))
              .write(const PrinterRowsCompanion(pendingSync: Value(false), lastError: Value(null)));
        }
      case 'printer_delete':
        final id = payload['id'];
        if (id is int && id > 0) {
          await (_db.delete(_db.printerRows)..where((t) => t.id.equals(id))).go();
        }
      case 'staff_save':
        final localId = payload['local_id'];
        final serverId = reply is Map && reply['data'] is Map ? reply['data']['id'] : null;
        if (localId is int && serverId is int) {
          await (_db.delete(_db.staffRows)..where((t) => t.id.equals(localId))).go();
          await _db.into(_db.staffRows).insertOnConflictUpdate(
                StaffRowsCompanion.insert(
                  id: Value(serverId),
                  name: (payload['name'] as String?) ?? '',
                  email: Value(payload['email'] as String?),
                  roleId: Value(payload['role_id'] as int?),
                  phone: Value(payload['phone_number'] as String?),
                  updatedAt: DateTime.now(),
                ),
              );
        } else {
          await (_db.update(_db.staffRows)
                ..where((t) => t.id.equals((payload['id'] as int?) ?? 0)))
              .write(const StaffRowsCompanion(pendingSync: Value(false), lastError: Value(null)));
        }
      case 'staff_delete':
        final id = payload['id'];
        if (id is int && id > 0) {
          await (_db.delete(_db.staffRows)..where((t) => t.id.equals(id))).go();
        }
      case 'tax_save':
        final localId = payload['local_id'];
        final server = reply is Map ? reply['data'] : null;
        final serverId = server is Map ? server['id'] : null;
        if (localId is int && serverId is int) {
          // The row was created here under a negative id; adopt the server's.
          await (_db.delete(_db.taxRows)..where((t) => t.id.equals(localId))).go();
          await _db.into(_db.taxRows).insertOnConflictUpdate(
                TaxRowsCompanion.insert(
                  id: Value(serverId),
                  name: (payload['tax_name'] as String?) ?? '',
                  percent: ((payload['tax_percent'] as num?) ?? 0).toDouble(),
                  pendingSync: const Value(false),
                  updatedAt: DateTime.now(),
                ),
              );
        } else {
          await (_db.update(_db.taxRows)
                ..where((t) => t.id.equals((payload['id'] as int?) ?? 0)))
              .write(const TaxRowsCompanion(pendingSync: Value(false), lastError: Value(null)));
        }
      case 'tax_delete':
        final id = payload['id'];
        if (id is int && id > 0) {
          await (_db.delete(_db.taxRows)..where((t) => t.id.equals(id))).go();
        }
      case 'menu_category_save':
        final localId = payload['local_id'];
        final serverId = reply is Map && reply['data'] is Map ? reply['data']['id'] is int ? reply['data']['id'] as int : null : null;
        if (localId is int && localId < 0 && serverId != null) {
          final row = await (_db.select(_db.menuCategoryRows)..where((t) => t.id.equals(localId)))
              .getSingleOrNull();
          await (_db.delete(_db.menuCategoryRows)..where((t) => t.id.equals(localId))).go();
          await _db.into(_db.menuCategoryRows).insertOnConflictUpdate(
                MenuCategoryRowsCompanion.insert(
                  id: Value(serverId),
                  name: row?.name ?? (payload['category_name'] as String?) ?? '',
                  sortOrder: Value(row?.sortOrder ?? 0),
                  updatedAt: DateTime.now(),
                ),
              );
        } else if (localId is int) {
          await (_db.update(_db.menuCategoryRows)..where((t) => t.id.equals(localId))).write(
                const MenuCategoryRowsCompanion(pendingSync: Value(false), lastError: Value(null)),
              );
        }
      case 'menu_category_delete':
        final id = payload['id'];
        if (id is int && id > 0) {
          await (_db.delete(_db.menuCategoryRows)..where((t) => t.id.equals(id))).go();
        }
      case 'menu_category_reorder':
        await _db.update(_db.menuCategoryRows).write(
              const MenuCategoryRowsCompanion(pendingSync: Value(false), lastError: Value(null)),
            );
      case 'menu_item_save':
        final localId = payload['local_id'];
        final serverId = reply is Map && reply['data'] is Map ? reply['data']['id'] is int ? reply['data']['id'] as int : null : null;
        if (localId is int && localId < 0 && serverId != null) {
          final row = await (_db.select(_db.menuItemRows)..where((t) => t.id.equals(localId)))
              .getSingleOrNull();
          await (_db.delete(_db.menuItemRows)..where((t) => t.id.equals(localId))).go();
          await _db.into(_db.menuItemRows).insertOnConflictUpdate(
                MenuItemRowsCompanion.insert(
                  id: Value(serverId),
                  categoryId: Value(row?.categoryId),
                  menuId: Value(row?.menuId),
                  name: row?.name ?? (payload['item_name'] as String?) ?? '',
                  description: Value(row?.description),
                  priceMinor: Value(row?.priceMinor ?? 0),
                  isAvailable: Value(row?.isAvailable ?? true),
                  sortOrder: Value(row?.sortOrder ?? 0),
                  updatedAt: DateTime.now(),
                ),
              );
        } else if (localId is int) {
          await (_db.update(_db.menuItemRows)..where((t) => t.id.equals(localId))).write(
                const MenuItemRowsCompanion(pendingSync: Value(false), lastError: Value(null)),
              );
        }
      case 'menu_item_delete':
        final id = payload['id'];
        if (id is int && id > 0) {
          await (_db.delete(_db.menuItemRows)..where((t) => t.id.equals(id))).go();
        }
      case 'menu_item_reorder':
        await _db.update(_db.menuItemRows).write(
              const MenuItemRowsCompanion(pendingSync: Value(false), lastError: Value(null)),
            );
    }
  }

  Future<void> applyFailure(String kind, Map<String, dynamic> payload, String reason) async {
    switch (kind) {
      case 'tax_settings':
        await _db.update(_db.taxSettingsRows).write(
              TaxSettingsRowsCompanion(pendingSync: const Value(true), lastError: Value(reason)),
            );
      case 'receipt_settings':
        await _db.update(_db.receiptSettingsRows).write(
              ReceiptSettingsRowsCompanion(pendingSync: const Value(true), lastError: Value(reason)),
            );
      case 'restaurant_profile':
        await _db.update(_db.restaurantProfileRows).write(
              RestaurantProfileRowsCompanion(pendingSync: const Value(true), lastError: Value(reason)),
            );
      case 'role_save' || 'role_delete':
        final id = payload['id'] is int ? payload['id'] as int : payload['local_id'];
        if (id is int) {
          await (_db.update(_db.roleRows)..where((t) => t.id.equals(id))).write(
                RoleRowsCompanion(pendingSync: const Value(true), lastError: Value(reason)),
              );
        }
      case 'area_save' || 'area_delete':
        final id = payload['id'] is int ? payload['id'] as int : payload['local_id'];
        if (id is int) {
          await (_db.update(_db.areaRows)..where((t) => t.id.equals(id))).write(
                AreaRowsCompanion(pendingSync: const Value(true), lastError: Value(reason)),
              );
        }
      case 'table_save' || 'table_delete':
        final id = payload['id'] is int ? payload['id'] as int : payload['local_id'];
        if (id is int) {
          await (_db.update(_db.tableRows)..where((t) => t.id.equals(id))).write(
                TableRowsCompanion(pendingSync: const Value(true), lastError: Value(reason)),
              );
        }
      case 'printer_save' || 'printer_delete':
        final id = payload['id'] is int ? payload['id'] as int : payload['local_id'];
        if (id is int) {
          await (_db.update(_db.printerRows)..where((t) => t.id.equals(id))).write(
                PrinterRowsCompanion(pendingSync: const Value(true), lastError: Value(reason)),
              );
        }
      case 'staff_save' || 'staff_delete':
        final id = payload['id'] is int ? payload['id'] as int : payload['local_id'];
        if (id is int) {
          await (_db.update(_db.staffRows)..where((t) => t.id.equals(id))).write(
                StaffRowsCompanion(pendingSync: const Value(true), lastError: Value(reason)),
              );
        }
      case 'tax_save' || 'tax_delete':
        final id = payload['id'] is int ? payload['id'] as int : payload['local_id'];
        if (id is int) {
          await (_db.update(_db.taxRows)..where((t) => t.id.equals(id))).write(
                TaxRowsCompanion(pendingSync: const Value(true), lastError: Value(reason)),
              );
        }
      case 'menu_category_save' || 'menu_category_delete' || 'menu_category_reorder':
        final id = payload['id'] is int ? payload['id'] as int : payload['local_id'];
        if (id is int) {
          await (_db.update(_db.menuCategoryRows)..where((t) => t.id.equals(id))).write(
                MenuCategoryRowsCompanion(pendingSync: const Value(true), lastError: Value(reason)),
              );
        }
      case 'menu_item_save' || 'menu_item_delete' || 'menu_item_reorder':
        final id = payload['id'] is int ? payload['id'] as int : payload['local_id'];
        if (id is int) {
          await (_db.update(_db.menuItemRows)..where((t) => t.id.equals(id))).write(
                MenuItemRowsCompanion(pendingSync: const Value(true), lastError: Value(reason)),
              );
        }
    }
  }

  Future<void> _adopt(String kind, int localId, int serverId) async {
    final references = _references[kind];
    if (references == null) return;
    final waiting = await (_db.select(_db.outboxEntries)
          ..where((t) => t.status.isIn(const ['pending', 'failed']) & t.kind.isIn(references.keys)))
        .get();
    for (final entry in waiting) {
      final payload = Map<String, dynamic>.from(jsonDecode(entry.payload) as Map);
      var changed = false;
      for (final key in references[entry.kind]!) {
        if (payload[key] != localId) continue;
        payload[key] = serverId;
        changed = true;
      }
      if (!changed) continue;
      await (_db.update(_db.outboxEntries)..where((t) => t.id.equals(entry.id)))
          .write(OutboxEntriesCompanion(payload: Value(jsonEncode(payload))));
    }
    switch (kind) {
      case 'area_save':
        await (_db.update(_db.tableRows)..where((t) => t.areaId.equals(localId)))
            .write(TableRowsCompanion(areaId: Value(serverId)));
      case 'role_save':
        await (_db.update(_db.staffRows)..where((t) => t.roleId.equals(localId)))
            .write(StaffRowsCompanion(roleId: Value(serverId)));
      case 'menu_category_save':
        await (_db.update(_db.menuItemRows)..where((t) => t.categoryId.equals(localId)))
            .write(MenuItemRowsCompanion(categoryId: Value(serverId)));
    }
  }

  // A row deleted before it ever reached the server takes its queued writes with it.
  Future<void> dropUnsent(String createKind, int localId) async {
    final references = _references[createKind]!;
    final waiting = await (_db.select(_db.outboxEntries)
          ..where((t) => t.status.isIn(const ['pending', 'failed']) & t.kind.isIn(references.keys)))
        .get();
    for (final entry in waiting) {
      final payload = Map<String, dynamic>.from(jsonDecode(entry.payload) as Map);
      final own = entry.kind == createKind || entry.kind.endsWith('_delete');
      if (!own || (payload['id'] != localId && payload['local_id'] != localId)) continue;
      await (_db.delete(_db.outboxEntries)..where((t) => t.id.equals(entry.id))).go();
    }
  }

  static String encodeCharges(Object? raw) => jsonEncode(raw ?? const []);
}
