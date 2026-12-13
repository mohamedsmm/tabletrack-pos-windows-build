import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/database.dart';
import '../../../core/sync/settings_sync.dart';
import '../../../core/money.dart';
import '../domain/models.dart';
import 'catalog_repository.dart';
import 'menu_admin_repository.dart';

/// المنيو محليًا أولًا: الأقسام والأصناف بتتكتب على جدول الجهاز وبتدخل طابور
/// الرفع، والقوائم المعروضة = كتالوج الجهاز + التغييرات اللي لسه ما اترفعتش.
/// الصور تفضل رفع للسيرفر، لأن مفيش معنى لطابور صورة محلية.
class LocalMenu {
  LocalMenu(this._db, this._api);

  final PosDatabase _db;
  final ApiClient _api;

  static const _uuid = Uuid();

  MenuAdminRepository get _admin => MenuAdminRepository(_api);
  CatalogRepository get _catalog => CatalogRepository(_api, _db);

  Future<({List<ItemCategory> categories, List<MenuItem> items})> load() async {
    List<ItemCategory> categories;
    List<MenuItem> items;
    try {
      final fresh = await _catalog.refreshAll();
      categories = fresh.categories;
      items = fresh.items;
    } on ApiException {
      categories = await _catalog.categories();
      items = await _catalog.items();
    }
    return (
      categories: await _mergeCategories(categories),
      items: await _mergeItems(items),
    );
  }

  Future<List<ItemCategory>> _mergeCategories(List<ItemCategory> base) async {
    // Only unsent edits sit over the server copy; once synced the server is the source again.
    final local = await (_db.select(_db.menuCategoryRows)..where((t) => t.pendingSync.equals(true))).get();
    if (local.isEmpty) return base;
    final byId = {for (final category in base) category.id: category};
    for (final row in local) {
      if (row.deleted) {
        byId.remove(row.id);
      } else {
        byId[row.id] = ItemCategory(
          id: row.id,
          name: row.name,
          sortOrder: row.sortOrder,
          itemCount: byId[row.id]?.itemCount ?? 0,
        );
      }
    }
    return byId.values.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  Future<List<MenuItem>> _mergeItems(List<MenuItem> base) async {
    // Only unsent edits sit over the server copy; once synced the server is the source again.
    final local = await (_db.select(_db.menuItemRows)..where((t) => t.pendingSync.equals(true))).get();
    if (local.isEmpty) return base;
    final byId = {for (final item in base) item.id: item};
    for (final row in local) {
      if (row.deleted) {
        byId.remove(row.id);
      } else {
        final existing = byId[row.id];
        byId[row.id] = MenuItem(
          id: row.id,
          name: row.name,
          description: row.description,
          categoryId: row.categoryId,
          menuId: row.menuId,
          imageUrl: existing?.imageUrl,
          photoUrl: existing?.photoUrl,
          prices: {0: Money(row.priceMinor)},
          variations: existing?.variations ?? const [],
          modifierGroups: existing?.modifierGroups ?? const [],
          variationsCount: existing?.variationsCount ?? 0,
          modifierGroupsCount: existing?.modifierGroupsCount ?? 0,
          sortOrder: row.sortOrder,
          taxPercent: existing?.taxPercent ?? 0,
          isAvailable: row.isAvailable,
          kitchenId: existing?.kitchenId,
        );
      }
    }
    return byId.values.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  Future<int> _nextId(String table) async {
    final row = await _db
        .customSelect('SELECT MIN(id) AS m FROM $table')
        .getSingleOrNull();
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

  // ---------------------------------------------------------------- categories

  Future<Map<String, dynamic>> createCategory({
    required String name,
    int? sortOrder,
    File? image,
  }) async {
    if (image != null) {
      // الصورة تحتاج رفعًا للسيرفر، فالحفظ كله يروح هناك.
      return _admin.createCategory(name: name, sortOrder: sortOrder, image: image);
    }
    final localId = await _nextId('menu_category_rows');
    await _db.into(_db.menuCategoryRows).insertOnConflictUpdate(
          MenuCategoryRowsCompanion.insert(
            id: Value(localId),
            name: name,
            sortOrder: Value(sortOrder ?? 0),
            pendingSync: const Value(true),
            updatedAt: DateTime.now(),
          ),
        );
    await _enqueue('menu_category_save', {
      'local_id': localId,
      'category_name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
    return {'id': localId};
  }

  Future<Map<String, dynamic>> updateCategory(
    int id, {
    String? name,
    int? sortOrder,
    File? image,
  }) async {
    if (image != null) {
      return _admin.updateCategory(id, name: name, sortOrder: sortOrder, image: image);
    }
    final existing =
        await (_db.select(_db.menuCategoryRows)..where((t) => t.id.equals(id)))
            .getSingleOrNull();
    await _db.into(_db.menuCategoryRows).insertOnConflictUpdate(
          MenuCategoryRowsCompanion.insert(
            id: Value(id),
            name: name ?? existing?.name ?? '',
            sortOrder: Value(sortOrder ?? existing?.sortOrder ?? 0),
            pendingSync: const Value(true),
            updatedAt: DateTime.now(),
          ),
        );
    await _enqueue('menu_category_save', {
      'id': id,
      if (name != null) 'category_name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
    return {'id': id};
  }

  Future<void> deleteCategory(int id) async {
    if (id < 0) {
      await SettingsSync(_db).dropUnsent('menu_category_save', id);
      await (_db.delete(_db.menuCategoryRows)..where((t) => t.id.equals(id))).go();
      return;
    }
    await (_db.update(_db.menuCategoryRows)..where((t) => t.id.equals(id))).write(
      MenuCategoryRowsCompanion(
        deleted: const Value(true),
        pendingSync: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await _enqueue('menu_category_delete', {'id': id});
  }

  Future<int> reorderCategories(List<int> ids) async {
    for (var i = 0; i < ids.length; i++) {
      final id = ids[i];
      final existing =
          await (_db.select(_db.menuCategoryRows)..where((t) => t.id.equals(id)))
              .getSingleOrNull();
      await _db.into(_db.menuCategoryRows).insertOnConflictUpdate(
            MenuCategoryRowsCompanion.insert(
              id: Value(id),
              name: existing?.name ?? '',
              sortOrder: Value(i),
              pendingSync: Value(existing?.pendingSync ?? false),
              updatedAt: DateTime.now(),
            ),
          );
    }
    // الأصناف/الأقسام اللي لسه ما اترفعتش عندها ids سالبة محلية؛ مش بنبعتها
    // للسيرفر لأنه مش يعرفها، وترتيبها بيتبعت مع حفظها.
    await _enqueue('menu_category_reorder', {
      'order': ids.where((id) => id > 0).toList(),
    });
    return ids.length;
  }

  // --------------------------------------------------------------------- items

  Future<Map<String, dynamic>> createItem({
    required String name,
    required num price,
    required int menuId,
    required int categoryId,
    String? description,
    String? type,
    bool? isAvailable,
    bool? inStock,
    bool? sellByWeight,
    bool? taxInclusive,
    int? preparationTime,
    int? kotPlaceId,
    int? sortOrder,
    List<String>? dietaryLabels,
    List<String>? allergenKeys,
    File? image,
  }) async {
    if (image != null) {
      return _admin.createItem(
        name: name,
        price: price,
        menuId: menuId,
        categoryId: categoryId,
        description: description,
        type: type,
        isAvailable: isAvailable,
        inStock: inStock,
        sellByWeight: sellByWeight,
        taxInclusive: taxInclusive,
        preparationTime: preparationTime,
        kotPlaceId: kotPlaceId,
        sortOrder: sortOrder,
        dietaryLabels: dietaryLabels,
        allergenKeys: allergenKeys,
        image: image,
      );
    }
    final localId = await _nextId('menu_item_rows');
    await _db.into(_db.menuItemRows).insertOnConflictUpdate(
          MenuItemRowsCompanion.insert(
            id: Value(localId),
            categoryId: Value(categoryId),
            menuId: Value(menuId),
            name: name,
            description: Value(description),
            priceMinor: Value(_minor(price)),
            isAvailable: Value(isAvailable ?? true),
            sortOrder: Value(sortOrder ?? 0),
            pendingSync: const Value(true),
            updatedAt: DateTime.now(),
          ),
        );
    await _enqueue('menu_item_save', {
      'local_id': localId,
      'item_name': name,
      'price': price,
      'menu_id': menuId,
      'item_category_id': categoryId,
      if (description != null) 'description': description,
      if (type != null) 'type': type,
      if (isAvailable != null) 'is_available': isAvailable,
      if (inStock != null) 'in_stock': inStock,
      if (sellByWeight != null) 'sell_by_weight': sellByWeight,
      if (taxInclusive != null) 'tax_inclusive': taxInclusive,
      if (preparationTime != null) 'preparation_time': preparationTime,
      if (kotPlaceId != null) 'kot_place_id': kotPlaceId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (dietaryLabels != null) 'dietary_labels': dietaryLabels,
      if (allergenKeys != null) 'eu_allergen_keys': allergenKeys,
    });
    return {'id': localId};
  }

  Future<Map<String, dynamic>> updateItem(
    int id, {
    String? name,
    num? price,
    int? categoryId,
    String? description,
    bool? isAvailable,
    bool? inStock,
    bool? sellByWeight,
    bool? taxInclusive,
    int? preparationTime,
    int? kotPlaceId,
    int? sortOrder,
    List<String>? dietaryLabels,
    List<String>? allergenKeys,
    File? image,
    bool allBranches = false,
  }) async {
    if (image != null) {
      return _admin.updateItem(
        id,
        name: name,
        price: price,
        categoryId: categoryId,
        description: description,
        isAvailable: isAvailable,
        inStock: inStock,
        sellByWeight: sellByWeight,
        taxInclusive: taxInclusive,
        preparationTime: preparationTime,
        kotPlaceId: kotPlaceId,
        sortOrder: sortOrder,
        dietaryLabels: dietaryLabels,
        allergenKeys: allergenKeys,
        image: image,
        allBranches: allBranches,
      );
    }
    final existing =
        await (_db.select(_db.menuItemRows)..where((t) => t.id.equals(id)))
            .getSingleOrNull();
    await _db.into(_db.menuItemRows).insertOnConflictUpdate(
          MenuItemRowsCompanion.insert(
            id: Value(id),
            categoryId: Value(categoryId ?? existing?.categoryId),
            menuId: Value(existing?.menuId),
            name: name ?? existing?.name ?? '',
            description: Value(description ?? existing?.description),
            priceMinor: Value(price == null ? (existing?.priceMinor ?? 0) : _minor(price)),
            isAvailable: Value(isAvailable ?? existing?.isAvailable ?? true),
            sortOrder: Value(sortOrder ?? existing?.sortOrder ?? 0),
            pendingSync: const Value(true),
            updatedAt: DateTime.now(),
          ),
        );
    await _enqueue('menu_item_save', {
      'id': id,
      if (name != null) 'item_name': name,
      if (price != null) 'price': price,
      if (allBranches) 'all_branches': true,
      if (categoryId != null) 'item_category_id': categoryId,
      if (description != null) 'description': description,
      if (isAvailable != null) 'is_available': isAvailable,
      if (inStock != null) 'in_stock': inStock,
      if (sellByWeight != null) 'sell_by_weight': sellByWeight,
      if (taxInclusive != null) 'tax_inclusive': taxInclusive,
      if (preparationTime != null) 'preparation_time': preparationTime,
      if (kotPlaceId != null) 'kot_place_id': kotPlaceId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (dietaryLabels != null) 'dietary_labels': dietaryLabels,
      if (allergenKeys != null) 'eu_allergen_keys': allergenKeys,
    });
    return {'id': id};
  }

  Future<void> deleteItem(int id) async {
    if (id < 0) {
      await SettingsSync(_db).dropUnsent('menu_item_save', id);
      await (_db.delete(_db.menuItemRows)..where((t) => t.id.equals(id))).go();
      return;
    }
    await (_db.update(_db.menuItemRows)..where((t) => t.id.equals(id))).write(
      MenuItemRowsCompanion(
        deleted: const Value(true),
        pendingSync: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await _enqueue('menu_item_delete', {'id': id});
  }

  Future<int> reorderItems(List<int> ids) async {
    for (var i = 0; i < ids.length; i++) {
      final id = ids[i];
      final existing =
          await (_db.select(_db.menuItemRows)..where((t) => t.id.equals(id)))
              .getSingleOrNull();
      if (existing == null) continue;
      await (_db.update(_db.menuItemRows)..where((t) => t.id.equals(id))).write(
        MenuItemRowsCompanion(sortOrder: Value(i), updatedAt: Value(DateTime.now())),
      );
    }
    await _enqueue('menu_item_reorder', {
      'order': ids.where((id) => id > 0).toList(),
    });
    return ids.length;
  }

  static int _minor(num price) => (price * 100).round();

  Future<int> pendingCount() async {
    final categories = await (_db.select(_db.menuCategoryRows)
          ..where((t) => t.pendingSync.equals(true)))
        .get();
    final items = await (_db.select(_db.menuItemRows)
          ..where((t) => t.pendingSync.equals(true)))
        .get();
    return categories.length + items.length;
  }

  Future<String?> lastError() async {
    final categories = await (_db.select(_db.menuCategoryRows)
          ..where((t) => t.lastError.isNotNull()))
        .get();
    if (categories.isNotEmpty) return categories.first.lastError;
    final items =
        await (_db.select(_db.menuItemRows)..where((t) => t.lastError.isNotNull())).get();
    return items.isEmpty ? null : items.first.lastError;
  }
}
