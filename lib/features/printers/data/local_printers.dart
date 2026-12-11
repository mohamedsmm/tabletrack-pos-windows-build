import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/database.dart';
import '../../../core/sync/settings_sync.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/printing/receipt.dart';
import '../domain/models.dart';
import 'printers_repository.dart';

/// طابعات الفرع محليًا أولًا: الشاشة بتقرأ من جدول الجهاز، وأول مرة بتتبنى
/// من /platform/printers. كل حفظ أو حذف بيتسجل محليًا ويدخل الطابور.
class LocalPrinters {
  LocalPrinters(this._db, this._api);

  final PosDatabase _db;
  final ApiClient _api;

  static const _uuid = Uuid();

  PrintersRepository get _remote => PrintersRepository(_api, KvCache(_db));

  Future<List<BranchPrinter>> printers({bool cached = false}) async {
    final saved = await (_db.select(_db.printerRows)..where((t) => t.deleted.equals(false))).get();
    // Printing reads the device copy for speed, and only reaches the server when there is none yet.
    if (cached && saved.isNotEmpty) return [for (final row in saved) _fromRow(row)];
    try {
      final list = await _remote.printers();
      final pending = {
        for (final row in await (_db.select(_db.printerRows)..where((t) => t.pendingSync.equals(true))).get())
          row.id,
      };
      await _db.transaction(() async {
        await (_db.delete(_db.printerRows)..where((t) => t.pendingSync.equals(false))).go();
        for (final printer in list.where((printer) => printer.id != null && !pending.contains(printer.id))) {
          await _write(printer, pending: false);
        }
      });
    } on ApiException {
      // Offline: the last copy on the device stands.
    }
    final rows = await (_db.select(_db.printerRows)..where((t) => t.deleted.equals(false))).get();
    return [for (final row in rows) _fromRow(row)];
  }

  BranchPrinter _fromRow(PrinterRow row) => BranchPrinter(
        id: row.id,
        name: row.name,
        paper: row.paper == 'thermal56mm' ? PaperWidth.mm58 : PaperWidth.mm80,
        kitchenIds: row.kitchenIdsJson == null
            ? const []
            : [for (final id in (jsonDecode(row.kitchenIdsJson!) as List)) (id as num).toInt()],
        isDefault: row.isDefault,
        isActive: row.isActive,
        opensDrawer: row.opensDrawer,
      );

  Future<void> _write(BranchPrinter printer, {required bool pending, int? forcedId}) async {
    final id = forcedId ?? printer.id ?? await _nextId();
    await _db.into(_db.printerRows).insertOnConflictUpdate(
          PrinterRowsCompanion.insert(
            id: Value(id),
            name: printer.name,
            paper: Value(printer.paper == PaperWidth.mm58 ? 'thermal56mm' : 'thermal80mm'),
            kitchenIdsJson: Value(jsonEncode(printer.kitchenIds)),
            isDefault: Value(printer.isDefault),
            isActive: Value(printer.isActive),
            opensDrawer: Value(printer.opensDrawer),
            pendingSync: Value(pending),
            lastError: const Value(null),
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<int> _nextId() async {
    final row = await _db.customSelect('SELECT MIN(id) AS m FROM printer_rows').getSingleOrNull();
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

  Future<void> save(BranchPrinter printer) async {
    final localId = printer.id ?? await _nextId();
    await _write(printer, pending: true, forcedId: localId);
    await _enqueue('printer_save', {
      'id': printer.id,
      'local_id': localId,
      ...printer.toJson(),
    });
  }

  Future<void> delete(int id) async {
    if (id < 0) {
      await SettingsSync(_db).dropUnsent('printer_save', id);
      await (_db.delete(_db.printerRows)..where((t) => t.id.equals(id))).go();
      return;
    }
    await (_db.update(_db.printerRows)..where((t) => t.id.equals(id))).write(
      PrinterRowsCompanion(
        deleted: const Value(true),
        pendingSync: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await _enqueue('printer_delete', {'id': id});
  }

  Future<List<Kitchen>> kitchens() => _remote.kitchens();

  Future<ReceiptOptions> receiptOptions({bool cached = false}) =>
      _remote.receiptOptions(cached: cached);
}
