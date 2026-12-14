import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/database.dart';
import '../../../core/sync/settings_sync.dart';
import '../../../core/json.dart';
import '../domain/models.dart';
import 'taxes_repository.dart';

/// الضرائب والرسوم محليًا أولًا: الشاشة بتقرأ وتكتب على قاعدة بيانات الجهاز،
/// وكل كتابة بتتحط في طابور الرفع بنوعها، والسيرفر يتزامن لما يكون موجود.
/// لو السيرفر رفض، الصف بيفضل معلّم ورسالة الرفض بتظهر على الشاشة.
class LocalTaxesRepository {
  LocalTaxesRepository(this._db, this._api, {this.branchId = 0});

  final PosDatabase _db;
  final ApiClient _api;
  final int branchId;

  TaxesRepository get _remote => TaxesRepository(_api);
  static const _uuid = Uuid();

  Future<TaxSettings> load() async {
    try {
      await _seed(await _remote.settings());
    } on ApiException {
      // Offline: the last copy on the device stands.
    }
    final settings = await _db.select(_db.taxSettingsRows).getSingleOrNull();
    if (settings == null) return TaxSettings.none;
    final taxes = await (_db.select(_db.taxRows)..where((t) => t.deleted.equals(false))).get();
    return TaxSettings(
      mode: settings.mode,
      inclusive: settings.inclusive,
      chargesInBase: settings.chargesInBase,
      taxes: [
        for (final tax in taxes) Tax(id: tax.id, name: tax.name, percent: tax.percent),
      ],
      charges: _charges(settings.chargesJson),
    );
  }

  List<ServiceCharge> _charges(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      return asMapList(jsonDecode(raw)).map(ServiceCharge.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  // Unsent edits on the device are kept; everything else is replaced by the server copy.
  Future<void> _seed(TaxSettings remote) async {
    final settings = await _db.select(_db.taxSettingsRows).getSingleOrNull();
    final pending = {
      for (final row in await (_db.select(_db.taxRows)..where((t) => t.pendingSync.equals(true))).get()) row.id,
    };
    await _db.transaction(() async {
      if (settings?.pendingSync != true) await _writeSettings(remote);
      await (_db.delete(_db.taxRows)..where((t) => t.pendingSync.equals(false))).go();
      for (final tax in remote.taxes.where((tax) => !pending.contains(tax.id))) {
        await _db.into(_db.taxRows).insert(
              TaxRowsCompanion.insert(
                id: Value(tax.id),
                name: tax.name,
                percent: tax.percent.toDouble(),
                updatedAt: DateTime.now(),
              ),
            );
      }
    });
  }

  Future<void> _writeSettings(TaxSettings remote) async {
    await _db.into(_db.taxSettingsRows).insertOnConflictUpdate(
          TaxSettingsRowsCompanion.insert(
            branchId: Value(branchId),
            mode: Value(remote.mode),
            inclusive: Value(remote.inclusive),
            chargesInBase: Value(remote.chargesInBase),
            chargesJson: Value(jsonEncode([for (final charge in remote.charges) _chargeJson(charge)])),
            updatedAt: DateTime.now(),
          ),
        );
  }

  Map<String, dynamic> _chargeJson(ServiceCharge charge) => {
        'name': charge.name,
        'type': charge.type,
        'value': charge.value,
        'order_types': charge.orderTypes,
        'is_taxable': charge.isTaxable,
      };

  Future<void> _touchSettings() async {
    final existing = await _db.select(_db.taxSettingsRows).getSingleOrNull();
    if (existing == null) {
      await _db.into(_db.taxSettingsRows).insert(
            TaxSettingsRowsCompanion.insert(
              branchId: Value(branchId),
              pendingSync: const Value(true),
              updatedAt: DateTime.now(),
            ),
          );
    } else {
      await (_db.update(_db.taxSettingsRows)..where((t) => t.branchId.equals(branchId))).write(
        TaxSettingsRowsCompanion(pendingSync: const Value(true), updatedAt: Value(DateTime.now())),
      );
    }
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

  Future<void> updateSettings({String? mode, bool? inclusive, bool? chargesInBase}) async {
    await _touchSettings();
    final body = <String, dynamic>{
      if (mode != null) 'tax_mode': mode,
      if (inclusive != null) 'tax_inclusive': inclusive,
      if (chargesInBase != null) 'include_charges_in_tax_base': chargesInBase,
    };
    await (_db.update(_db.taxSettingsRows)..where((t) => t.branchId.equals(branchId))).write(
      TaxSettingsRowsCompanion(
        mode: mode == null ? const Value.absent() : Value(mode),
        inclusive: inclusive == null ? const Value.absent() : Value(inclusive),
        chargesInBase: chargesInBase == null ? const Value.absent() : Value(chargesInBase),
      ),
    );
    await _enqueue('tax_settings', body);
  }

  /// يحفظ ضريبة: صف جديد بياخد رقم سالب محلي لحد ما السيرفر يديه رقمه.
  Future<void> saveTax({int? id, required String name, required num percent}) async {
    var rowId = id;
    if (rowId == null) {
      final lowest = await _db.customSelect('SELECT MIN(id) AS m FROM tax_rows').getSingleOrNull();
      final min = lowest?.read<int?>('m');
      rowId = min == null || min >= 0 ? -1 : min - 1;
    }
    await _db.into(_db.taxRows).insertOnConflictUpdate(
          TaxRowsCompanion.insert(
            id: Value(rowId),
            name: name,
            percent: percent.toDouble(),
            pendingSync: const Value(true),
            updatedAt: DateTime.now(),
          ),
        );
    await _enqueue('tax_save', {
      'id': id,
      'local_id': rowId,
      'tax_name': name,
      'tax_percent': percent,
    });
  }

  Future<void> deleteTax(int id) async {
    if (id < 0) {
      // لم يوصل للسيرفر بعد، فيكفي حذفه محليًا وإلغاء رفعه.
      await SettingsSync(_db).dropUnsent('tax_save', id);
      await (_db.delete(_db.taxRows)..where((t) => t.id.equals(id))).go();
      return;
    }
    await (_db.update(_db.taxRows)..where((t) => t.id.equals(id))).write(
      TaxRowsCompanion(deleted: const Value(true), pendingSync: const Value(true), updatedAt: Value(DateTime.now())),
    );
    await _enqueue('tax_delete', {'id': id});
  }

  /// كم صف لسه ما وصلش للسيرفر، للعرض على الشاشة.
  Future<int> pendingCount() async {
    final settings = await _db.select(_db.taxSettingsRows).getSingleOrNull();
    final taxes = await (_db.select(_db.taxRows)..where((t) => t.pendingSync.equals(true))).get();
    return taxes.length + (settings?.pendingSync == true ? 1 : 0);
  }

  /// آخر رفض من السيرفر، عشان الشاشة تقوله بدل ما تفضل ساكتة.
  Future<String?> lastError() async {
    final settings = await _db.select(_db.taxSettingsRows).getSingleOrNull();
    if (settings?.lastError != null) return settings!.lastError;
    final failed = await (_db.select(_db.taxRows)..where((t) => t.lastError.isNotNull())).get();
    return failed.isEmpty ? null : failed.first.lastError;
  }
}
