import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/database.dart';
import '../../../core/json.dart';

/// طرق الدفع من جدول الجهاز، وتُحدَّث من السيرفر لما يرد. للقراءة فقط.
class LocalPaymentMethods {
  LocalPaymentMethods(this._db, this._api);

  final PosDatabase _db;
  final ApiClient _api;

  Future<List<Map<String, dynamic>>> load() async {
    try {
      final list = asMapList(await _api.get('/pos/payment-methods'));
      for (final method in list) {
        await _db.into(_db.paymentMethodRows).insertOnConflictUpdate(
              PaymentMethodRowsCompanion.insert(
                id: Value(asInt(method['id']) ?? 0),
                name: asString(method['name']) ?? asString(method['key']) ?? '',
                key: Value(asString(method['key'])),
                isDue: Value(asBool(method['is_due'])),
                rawJson: jsonEncode(method),
                updatedAt: DateTime.now(),
              ),
            );
      }
      return list;
    } on ApiException {
      final rows = await _db.select(_db.paymentMethodRows).get();
      return [
        for (final row in rows) asMap(jsonDecode(row.rawJson)),
      ];
    }
  }
}
