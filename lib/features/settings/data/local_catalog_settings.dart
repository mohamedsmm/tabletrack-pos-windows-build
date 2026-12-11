import 'package:drift/drift.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/database.dart';
import '../../../core/json.dart';
import '../../orders/domain/models.dart';
import '../../printers/domain/models.dart';

/// أنواع الطلبات ومحطات المطبخ: السيرفر هو المصدر، والجهاز بيحتفظ بآخر نسخة
/// في جدوله الخاص عشان الشاشة تفتح بدون إنترنت. لا يوجد مسار كتابة، فمفيش
/// طابور رفع هنا.
class LocalCatalogSettings {
  LocalCatalogSettings(this._db, this._api);

  final PosDatabase _db;
  final ApiClient _api;

  Future<List<OrderType>> orderTypes() async {
    try {
      final list = asMapList(
        await _api.get('/pos/order-types', withMachine: true),
      ).map(OrderType.fromJson).toList();
      for (final type in list) {
        await _db.into(_db.orderTypeRows).insertOnConflictUpdate(
              OrderTypeRowsCompanion.insert(
                id: Value(type.id),
                slug: type.slug,
                name: type.name,
                type: Value(type.type),
                updatedAt: DateTime.now(),
              ),
            );
      }
      return list;
    } on ApiException {
      final rows = await _db.select(_db.orderTypeRows).get();
      return [
        for (final row in rows)
          OrderType(id: row.id, slug: row.slug, name: row.name, type: row.type),
      ];
    }
  }

  Future<List<Kitchen>> kitchens() async {
    try {
      final list = asMapList(await _api.get('/pos/kot-places')).map(Kitchen.fromJson).toList();
      for (final kitchen in list) {
        await _db.into(_db.kitchenRows).insertOnConflictUpdate(
              KitchenRowsCompanion.insert(
                id: Value(kitchen.id),
                name: kitchen.name,
                isDefault: Value(kitchen.isDefault),
                printerId: Value(kitchen.printerId),
                updatedAt: DateTime.now(),
              ),
            );
      }
      return list;
    } on ApiException {
      final rows = await _db.select(_db.kitchenRows).get();
      return [
        for (final row in rows)
          Kitchen(
            id: row.id,
            name: row.name,
            isDefault: row.isDefault,
            printerId: row.printerId,
          ),
      ];
    }
  }
}
