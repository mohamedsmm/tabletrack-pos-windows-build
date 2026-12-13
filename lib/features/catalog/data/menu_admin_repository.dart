import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/json.dart';

/// Every write the menu editor needs, on the routes and field names the server
/// documents. Nothing here invents a field: a value the caller does not send is
/// simply absent, which the server reads as "leave it as it is".
class MenuAdminRepository {
  MenuAdminRepository(this._api);

  final ApiClient _api;

  // ---------------------------------------------------------------- categories

  Future<Map<String, dynamic>> createCategory({
    required String name,
    int? sortOrder,
    File? image,
  }) => image == null
      ? _post('/pos/categories', {
          'category_name': name,
          if (sortOrder != null) 'sort_order': sortOrder,
        })
      : _postMultipart('/pos/categories', {
          'category_name': name,
          if (sortOrder != null) 'sort_order': '$sortOrder',
        }, image);

  Future<Map<String, dynamic>> updateCategory(
    int id, {
    String? name,
    int? sortOrder,
    File? image,
  }) {
    final body = <String, dynamic>{
      if (name != null) 'category_name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
    };
    return image == null
        ? _put('/pos/categories/$id', body)
        : _putMultipart('/pos/categories/$id', {
            for (final entry in body.entries) entry.key: '${entry.value}',
          }, image);
  }

  /// The server refuses (422) while a category still holds items, which is the
  /// answer the editor shows instead of a silent delete.
  Future<void> deleteCategory(int id) => _api.delete('/pos/categories/$id');

  Future<int> reorderCategories(List<int> ids) async {
    final data = await _api.put(
      '/pos/categories/reorder',
      body: {'order': ids},
    );
    return asInt(asMap(data)['updated']) ?? 0;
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
  }) {
    final body = <String, dynamic>{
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
    };
    return image == null
        ? _post('/pos/items', body)
        : _postMultipart('/pos/items', _asStrings(body), image);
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
  }) {
    final body = <String, dynamic>{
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
    };
    return image == null
        ? _put('/pos/items/$id', body)
        : _putMultipart('/pos/items/$id', _asStrings(body), image);
  }

  Future<void> deleteItem(int id) => _api.delete('/pos/items/$id');

  Future<int> reorderItems(List<int> ids) async {
    final data = await _api.put('/pos/items/reorder', body: {'order': ids});
    return asInt(asMap(data)['updated']) ?? 0;
  }

  // ----------------------------------------------------------------- variations

  Future<Map<String, dynamic>> createVariation(
    int itemId, {
    required String name,
    required num price,
    int? batchServingSize,
    int? batchRecipeId,
  }) => _post('/pos/items/$itemId/variations', {
    'variation': name,
    'price': price,
    if (batchServingSize != null) 'batch_serving_size': batchServingSize,
    if (batchRecipeId != null) 'batch_recipe_id': batchRecipeId,
  });

  Future<Map<String, dynamic>> updateVariation(
    int itemId,
    int variationId, {
    String? name,
    num? price,
    int? batchServingSize,
  }) => _put('/pos/items/$itemId/variations/$variationId', {
    if (name != null) 'variation': name,
    if (price != null) 'price': price,
    if (batchServingSize != null) 'batch_serving_size': batchServingSize,
  });

  Future<void> deleteVariation(int itemId, int variationId) =>
      _api.delete('/pos/items/$itemId/variations/$variationId');

  // ------------------------------------------------------------- modifier groups

  Future<Map<String, dynamic>> createModifierGroup({
    required String name,
    String? description,
    List<Map<String, String>>? translations,
  }) => _post('/pos/modifier-groups', {
    'name': name,
    if (description != null) 'description': description,
    if (translations != null) 'translations': translations,
  });

  Future<Map<String, dynamic>> updateModifierGroup(
    int id, {
    String? name,
    String? description,
  }) => _put('/pos/modifier-groups/$id', {
    if (name != null) 'name': name,
    if (description != null) 'description': description,
  });

  Future<void> deleteModifierGroup(int id) =>
      _api.delete('/pos/modifier-groups/$id');

  Future<Map<String, dynamic>> createOption(
    int groupId, {
    required String name,
    required num price,
    bool? isAvailable,
    bool? isPreselected,
    int? sortOrder,
  }) => _post('/pos/modifier-groups/$groupId/options', {
    'name': name,
    'price': price,
    if (isAvailable != null) 'is_available': isAvailable,
    if (isPreselected != null) 'is_preselected': isPreselected,
    if (sortOrder != null) 'sort_order': sortOrder,
  });

  Future<Map<String, dynamic>> updateOption(
    int groupId,
    int optionId, {
    String? name,
    num? price,
    bool? isAvailable,
    bool? isPreselected,
    int? sortOrder,
  }) => _put('/pos/modifier-groups/$groupId/options/$optionId', {
    if (name != null) 'name': name,
    if (price != null) 'price': price,
    if (isAvailable != null) 'is_available': isAvailable,
    if (isPreselected != null) 'is_preselected': isPreselected,
    if (sortOrder != null) 'sort_order': sortOrder,
  });

  Future<void> deleteOption(int groupId, int optionId) =>
      _api.delete('/pos/modifier-groups/$groupId/options/$optionId');

  // --------------------------------------------------------- attach to an item

  Future<Map<String, dynamic>> attachGroup(
    int itemId, {
    required int groupId,
    int? variationId,
    bool? isRequired,
    bool? allowMultiple,
  }) => _post('/pos/items/$itemId/modifier-groups', {
    'modifier_group_id': groupId,
    if (variationId != null) 'menu_item_variation_id': variationId,
    if (isRequired != null) 'is_required': isRequired,
    if (allowMultiple != null) 'allow_multiple_selection': allowMultiple,
  });

  Future<int> detachGroup(int itemId, int groupId) async {
    final data = await _api.delete(
      '/pos/items/$itemId/modifier-groups/$groupId',
    );
    return asInt(asMap(data)['detached']) ?? 0;
  }

  // ------------------------------------------------------------------- plumbing

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async => asMap(await _api.post(path, body: body));

  Future<Map<String, dynamic>> _put(
    String path,
    Map<String, dynamic> body,
  ) async => asMap(await _api.put(path, body: body));

  Map<String, String> _asStrings(Map<String, dynamic> body) => {
    for (final entry in body.entries)
      if (entry.value is List)
        '${entry.key}[]': (entry.value as List).map((e) => '$e').join(',')
      else
        entry.key: '${entry.value}',
  };

  Future<Map<String, dynamic>> _postMultipart(
    String path,
    Map<String, String> fields,
    File image,
  ) => _multipart('POST', path, fields, image);

  Future<Map<String, dynamic>> _putMultipart(
    String path,
    Map<String, String> fields,
    File image,
  ) => _multipart('PUT', path, fields, image);

  Future<Map<String, dynamic>> _multipart(
    String method,
    String path,
    Map<String, String> fields,
    File image,
  ) async {
    final form = FormData();
    for (final entry in fields.entries) {
      form.fields.add(MapEntry(entry.key, entry.value));
    }
    form.files.add(MapEntry('image', await MultipartFile.fromFile(image.path)));
    final data = await _api.postForm(path, form: form, method: method);
    return asMap(data);
  }
}
