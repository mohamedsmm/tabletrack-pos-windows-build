import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';

import '../../../core/api/api_client.dart';
import '../../../core/money.dart';
import '../../../core/db/database.dart';
import '../../../core/diag/trace.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

/// Reads the branch catalogue from the server, writes it to the device, and
/// serves it from the device afterwards. The sale screen never waits on the
/// network for a menu.
class CatalogRepository {
  CatalogRepository(this._api, this._db);

  final ApiClient _api;
  final PosDatabase _db;

  /// Pulls the catalogue from the server and returns it, so the sale screen can
  /// show a menu even when the local database is not usable. Caching is best
  /// effort: a failed write must not fail the fetch.
  Future<({List<ItemCategory> categories, List<MenuItem> items})> refreshAll() async {
    await _refreshMenus();
    final categories = await _refreshCategories();
    final items = await _refreshItems();
    return (categories: categories, items: items);
  }

  /// Writes the local copy in the background. The menu is already in hand, so
  /// a browser database that is slow or stuck must not delay it.
  void _cache(Future<void> Function() write, String what) {
    // The browser keeps no local database at all: the catalogue lives in the
    // API response and in memory. Writing it here only cost the screen time.
    if (kIsWeb) return;
    write()
        .timeout(const Duration(seconds: 5))
        .catchError((Object error) => trace('catalog cache $what failed: $error'));
  }

  Future<void> _refreshMenus() async {
    final data = await _api.get('/pos/menus', withMachine: true);
    final menus = asMapList(data).map(Menu.fromJson).toList();
    trace('catalog menus raw=${data.runtimeType} keys='
        '${data is Map ? data.keys.take(4).toList() : '-'} parsed=${menus.length}');
    _cache(() => _db.transaction(() async {
      await _db.delete(_db.cachedMenus).go();
      for (final menu in menus) {
        await _db
            .into(_db.cachedMenus)
            .insert(
              CachedMenusCompanion.insert(
                id: Value(menu.id),
                name: menu.name,
                sortOrder: Value(menu.sortOrder),
              ),
            );
      }
    }), 'menus');
  }

  Future<List<ItemCategory>> _refreshCategories() async {
    final data = await _api.get('/pos/categories', withMachine: true);
    final categories = asMapList(data).map(ItemCategory.fromJson).toList();
    trace('catalog categories raw=${data.runtimeType} keys='
        '${data is Map ? data.keys.take(4).toList() : '-'} parsed=${categories.length}');
    _cache(() => _db.transaction(() async {
      await _db.delete(_db.cachedCategories).go();
      for (final category in categories) {
        await _db
            .into(_db.cachedCategories)
            .insert(
              CachedCategoriesCompanion.insert(
                id: Value(category.id),
                name: category.name,
                sortOrder: Value(category.sortOrder),
                itemCount: Value(category.itemCount),
              ),
            );
      }
    }), 'categories');
    return categories;
  }

  Future<List<MenuItem>> _refreshItems() async {
    final data = await _api.get('/pos/items', withMachine: true);
    final items = asMapList(data).map(MenuItem.fromJson).toList();
    trace('catalog items raw=${data.runtimeType} keys='
        '${data is Map ? data.keys.take(4).toList() : '-'} parsed=${items.length} '
        'first=${items.isEmpty ? '-' : '${items.first.id}:${items.first.name}:${items.first.categoryId}'}');
    _cache(() => _db.transaction(() async {
      await _db.delete(_db.cachedItems).go();
      for (final item in items) {
        await _db
            .into(_db.cachedItems)
            .insert(
              CachedItemsCompanion.insert(
                id: Value(item.id),
                categoryId: Value(item.categoryId),
                menuId: Value(item.menuId),
                name: item.name,
                description: Value(item.description),
                imageUrl: Value(item.imageUrl),
                payload: jsonEncode(_toJson(item)),
                sortOrder: Value(item.sortOrder),
              ),
            );
      }
    }), 'items');
    return items;
  }

  Future<List<Menu>> menus() async {
    final rows = await (_db.select(
      _db.cachedMenus,
    )..orderBy([(t) => OrderingTerm(expression: t.sortOrder)])).get();
    return [
      for (final row in rows)
        Menu(id: row.id, name: row.name, sortOrder: row.sortOrder),
    ];
  }

  Future<List<ItemCategory>> categories() async {
    final rows = await (_db.select(
      _db.cachedCategories,
    )..orderBy([(t) => OrderingTerm(expression: t.sortOrder)])).get();
    return [
      for (final row in rows)
        ItemCategory(
          id: row.id,
          name: row.name,
          sortOrder: row.sortOrder,
          itemCount: row.itemCount,
        ),
    ];
  }

  Future<List<MenuItem>> items() async {
    final rows = await (_db.select(
      _db.cachedItems,
    )..orderBy([(t) => OrderingTerm(expression: t.sortOrder)])).get();
    return [
      for (final row in rows)
        _fromJson(jsonDecode(row.payload) as Map<String, dynamic>),
    ];
  }

  Future<DateTime?> lastUpdated() async {
    final row = await (_db.select(
      _db.kvEntries,
    )..where((t) => t.key.equals('catalog.at'))).getSingleOrNull();
    return row == null ? null : DateTime.tryParse(row.value);
  }

  Future<void> touch() async {
    await _db
        .into(_db.kvEntries)
        .insertOnConflictUpdate(
          KvEntriesCompanion.insert(
            key: 'catalog.at',
            value: DateTime.now().toIso8601String(),
            updatedAt: DateTime.now(),
          ),
        );
  }

  // A compact, lossless form of MenuItem for the local table.
  Map<String, dynamic> _toJson(MenuItem item) => {
    'id': item.id,
    'name': item.name,
    'description': item.description,
    'categoryId': item.categoryId,
    'menuId': item.menuId,
    'imageUrl': item.imageUrl,
    'sortOrder': item.sortOrder,
    'taxPercent': item.taxPercent,
    'isAvailable': item.isAvailable,
    'kitchenId': item.kitchenId,
    'prices': {
      for (final e in item.prices.entries) e.key.toString(): e.value.minor,
    },
    'variationsCount': item.variationsCount,
    'modifierGroupsCount': item.modifierGroupsCount,
    'variations': [
      for (final v in item.variations)
        {'id': v.id, 'name': v.name, 'price': v.price.minor},
    ],
    'modifierGroups': [
      for (final g in item.modifierGroups)
        {
          'id': g.id,
          'name': g.name,
          'required': g.required,
          'multiSelect': g.multiSelect,
          'options': [
            for (final o in g.options)
              {'id': o.id, 'name': o.name, 'price': o.price.minor},
          ],
        },
    ],
  };

  MenuItem _fromJson(Map<String, dynamic> json) => MenuItem(
    id: asInt(json['id']) ?? 0,
    name: asString(json['name']) ?? '',
    description: asString(json['description']),
    categoryId: asInt(json['categoryId']),
    menuId: asInt(json['menuId']),
    imageUrl: asString(json['imageUrl']),
    sortOrder: asInt(json['sortOrder']) ?? 0,
    taxPercent: asInt(json['taxPercent']) ?? 0,
    isAvailable: asBool(json['isAvailable'], fallback: true),
    kitchenId: asInt(json['kitchenId']),
    prices: {
      for (final entry in asMap(json['prices']).entries)
        int.tryParse(entry.key) ?? 0: Money(asInt(entry.value) ?? 0),
    },
    variationsCount: asInt(json['variationsCount']) ?? 0,
    modifierGroupsCount: asInt(json['modifierGroupsCount']) ?? 0,
    variations: [
      for (final v in asMapList(json['variations']))
        Variation(
          id: asInt(v['id']) ?? 0,
          name: asString(v['name']) ?? '',
          price: Money(asInt(v['price']) ?? 0),
        ),
    ],
    modifierGroups: [
      for (final g in asMapList(json['modifierGroups']))
        ModifierGroup(
          id: asInt(g['id']) ?? 0,
          name: asString(g['name']) ?? '',
          required: asBool(g['required']),
          multiSelect: asBool(g['multiSelect'], fallback: true),
          options: [
            for (final o in asMapList(g['options']))
              ModifierOption(
                id: asInt(o['id']) ?? 0,
                name: asString(o['name']) ?? '',
                price: Money(asInt(o['price']) ?? 0),
              ),
          ],
        ),
    ],
  );
}
