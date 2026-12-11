import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/database.dart';
import '../../../core/json.dart';
import '../../printers/domain/models.dart';

/// إعدادات الإيصال محليًا أولًا: الشاشة بتقرأ وتكتب على جدول الجهاز،
/// والـPUT بيتحط في الطابور ويتزامن لما السيرفر يرد.
class LocalReceiptSettings {
  LocalReceiptSettings(this._db, this._api, {this.branchId = 0});

  final PosDatabase _db;
  final ApiClient _api;
  final int branchId;

  static const _uuid = Uuid();

  Future<ReceiptOptions> load() async {
    final row = await (_db.select(_db.receiptSettingsRows)
          ..where((t) => t.branchId.equals(branchId)))
        .getSingleOrNull();
    // An unsent edit on the device wins until it reaches the server.
    if (row != null && row.pendingSync) {
      return ReceiptOptions(
        showCustomer: row.showCustomer,
        showTable: row.showTable,
        showPayments: row.showPayments,
      );
    }
    try {
      final remote = ReceiptOptions.fromJson(
        asMap(await _api.get('/platform/receipt-settings')),
      );
      await _write(remote, pending: false);
      return remote;
    } on ApiException {
      if (row == null) return const ReceiptOptions();
      return ReceiptOptions(
        showCustomer: row.showCustomer,
        showTable: row.showTable,
        showPayments: row.showPayments,
      );
    }
  }

  Future<void> _write(ReceiptOptions options, {required bool pending}) async {
    await _db.into(_db.receiptSettingsRows).insertOnConflictUpdate(
          ReceiptSettingsRowsCompanion.insert(
            branchId: Value(branchId),
            showCustomer: Value(options.showCustomer),
            showTable: Value(options.showTable),
            showPayments: Value(options.showPayments),
            pendingSync: Value(pending),
            lastError: const Value(null),
            updatedAt: DateTime.now(),
          ),
        );
  }

  /// يحفظ التغيير محليًا ويضع الـPUT في الطابور. القراءة اللي بعدها بترجع
  /// نفس القيمة حتى لو التطبيق اتقفل قبل الرفع.
  Future<ReceiptOptions> save({
    bool? showCustomer,
    bool? showTable,
    bool? showPayments,
  }) async {
    final current = await load();
    final next = ReceiptOptions(
      showCustomer: showCustomer ?? current.showCustomer,
      showTable: showTable ?? current.showTable,
      showPayments: showPayments ?? current.showPayments,
    );
    await _write(next, pending: true);
    await _db.into(_db.outboxEntries).insert(
          OutboxEntriesCompanion.insert(
            uuid: _uuid.v4(),
            kind: 'receipt_settings',
            payload: jsonEncode({
              'show_customer_name': next.showCustomer,
              'show_table_number': next.showTable,
              'show_payment_details': next.showPayments,
            }),
            createdAt: DateTime.now(),
          ),
        );
    return next;
  }

  Future<int> pendingCount() async {
    final row = await (_db.select(_db.receiptSettingsRows)
          ..where((t) => t.branchId.equals(branchId)))
        .getSingleOrNull();
    return row?.pendingSync == true ? 1 : 0;
  }

  Future<String?> lastError() async {
    final row = await (_db.select(_db.receiptSettingsRows)
          ..where((t) => t.branchId.equals(branchId)))
        .getSingleOrNull();
    return row?.lastError;
  }
}
