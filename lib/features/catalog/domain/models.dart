import '../../../core/json.dart';
import '../../../core/money.dart';

class Menu {
  const Menu({required this.id, required this.name, this.sortOrder = 0});

  final int id;
  final String name;
  final int sortOrder;

  factory Menu.fromJson(Map<String, dynamic> json) => Menu(
    id: asInt(pick(json, ['id', 'menu_id'])) ?? 0,
    name: localizedName(json, ['menu_name', 'name', 'title']),
    sortOrder: asInt(pick(json, ['sort_order', 'order'])) ?? 0,
  );
}

class ItemCategory {
  const ItemCategory({
    required this.id,
    required this.name,
    this.sortOrder = 0,
    this.itemCount = 0,
  });

  final int id;
  final String name;
  final int sortOrder;
  final int itemCount;

  factory ItemCategory.fromJson(Map<String, dynamic> json) => ItemCategory(
    id: asInt(pick(json, ['id', 'category_id'])) ?? 0,
    name: localizedName(json, ['category_name', 'name', 'title']),
    sortOrder: asInt(pick(json, ['sort_order', 'order'])) ?? 0,
    itemCount: asInt(pick(json, ['count', 'items_count', 'item_count', 'items'])) ?? 0,
  );
}

class ModifierOption {
  const ModifierOption({
    required this.id,
    required this.name,
    this.price = Money.zero,
  });

  final int id;
  final String name;
  final Money price;

  factory ModifierOption.fromJson(Map<String, dynamic> json) => ModifierOption(
    id: asInt(pick(json, ['id', 'modifier_id'])) ?? 0,
    name: localizedName(json, ['name', 'modifier_name', 'title']),
    price: asMoney(pick(json, ['price', 'amount', 'modifier_price'])),
  );
}

class ModifierGroup {
  const ModifierGroup({
    required this.id,
    required this.name,
    this.required = false,
    this.multiSelect = true,
    this.options = const [],
  });

  final int id;
  final String name;
  final bool required;
  final bool multiSelect;
  final List<ModifierOption> options;

  factory ModifierGroup.fromJson(Map<String, dynamic> json) => ModifierGroup(
    id: asInt(pick(json, ['id', 'modifier_group_id'])) ?? 0,
    name: localizedName(json, ['name', 'group_name', 'title']),
    required: asBool(pick(json, ['is_required', 'required'])),
    multiSelect: asBool(
      pick(json, ['is_multiple', 'multiple', 'multi_select']),
      fallback: true,
    ),
    options: asMapList(pick(json, ['modifiers', 'options', 'modifier_options']))
        .map(ModifierOption.fromJson)
        .toList(),
  );
}

class Variation {
  const Variation({
    required this.id,
    required this.name,
    this.price = Money.zero,
  });

  final int id;
  final String name;
  final Money price;

  factory Variation.fromJson(Map<String, dynamic> json) => Variation(
    id: asInt(pick(json, ['id', 'variation_id'])) ?? 0,
    // The API names a size in `variation`, not `name`.
    name: localizedName(json, ['variation', 'name', 'variation_name', 'title']),
    price: asMoney(pick(json, ['price', 'amount'])),
  );
}

class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    this.description,
    this.categoryId,
    this.menuId,
    this.imageUrl,
    this.photoUrl,
    this.prices = const {},
    this.variations = const [],
    this.modifierGroups = const [],
    this.variationsCount = 0,
    this.modifierGroupsCount = 0,
    this.sortOrder = 0,
    this.taxPercent = 0,
    this.isAvailable = true,
    this.kitchenId,
  });

  final int id;
  final String name;
  final String? description;
  final int? categoryId;
  final int? menuId;
  final int? kitchenId;
  final String? imageUrl;

  /// The server's ready-to-use photo link (`item_photo_url`). Always prefer it
  /// over building a path from `imageUrl`.
  final String? photoUrl;

  /// Price per order type id. `0` holds the base price when the API only sends one.
  final Map<int, Money> prices;
  final List<Variation> variations;
  final List<ModifierGroup> modifierGroups;

  /// The list endpoint sends the counts even when it trims the arrays, so the
  /// card can tell the cashier a size picker is coming without another call.
  final int variationsCount;
  final int modifierGroupsCount;
  final int sortOrder;
  final int taxPercent;
  final bool isAvailable;

  bool get hasVariations => variations.isNotEmpty || variationsCount > 0;
  bool get hasModifiers => modifierGroups.isNotEmpty || modifierGroupsCount > 0;

  /// Item price depends on the order type (dine-in / take away / delivery).
  Money priceFor(int? orderTypeId) {
    if (orderTypeId != null && prices.containsKey(orderTypeId)) {
      return prices[orderTypeId]!;
    }
    if (prices.containsKey(0)) return prices[0]!;
    if (prices.isNotEmpty) return prices.values.first;
    return Money.zero;
  }

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    final priceMap = <int, Money>{};
    final prices = json['prices'] ?? json['item_prices'] ?? json['price_list'];
    for (final row in asMapList(prices)) {
      final typeId =
          asInt(pick(row, ['order_type_id', 'orderTypeId', 'type_id'])) ?? 0;
      priceMap[typeId] = asMoney(pick(row, ['final_price', 'price', 'amount', 'item_price']));
    }
    final basePrice = pick(json, ['price', 'item_price', 'base_price']);
    if (basePrice != null) priceMap.putIfAbsent(0, () => asMoney(basePrice));

    return MenuItem(
      id: asInt(pick(json, ['id', 'item_id'])) ?? 0,
      name: localizedName(json, ['item_name', 'name', 'title']),
      description: asString(pick(json, ['description', 'item_description'])),
      categoryId: asInt(pick(json, ['category_id', 'item_category_id'])),
      menuId: asInt(pick(json, ['menu_id'])),
      imageUrl: asString(
        pick(json, ['image', 'image_url', 'thumb', 'thumbnail']),
      ),
      photoUrl: asString(
        pick(json, ['item_photo_url', 'photo_url', 'image_photo_url']),
      ),
      prices: priceMap,
      variations: asMapList(pick(json, ['variations', 'item_variations']))
          .map(Variation.fromJson)
          .toList(),
      variationsCount: asInt(pick(json, ['variations_count'])) ?? 0,
      modifierGroupsCount:
          asInt(pick(json, ['modifier_groups_count', 'modifiers_count'])) ?? 0,
      modifierGroups: asMapList(
        pick(json, ['modifier_groups', 'modifierGroups', 'modifiers']),
      ).map(ModifierGroup.fromJson).toList(),
      sortOrder: asInt(pick(json, ['sort_order', 'order'])) ?? 0,
      taxPercent: asInt(pick(json, ['tax_percentage', 'tax_percent'])) ?? _taxesPercent(json['taxes']),
      isAvailable: asBool(
        pick(json, ['is_available', 'available']),
        fallback: true,
      ),
      kitchenId: asInt(pick(json, ['kot_place_id'])),
    );
  }
}

/// What the cashier chose on the item dialog before it goes into the cart.
class ItemSelection {
  const ItemSelection({
    required this.item,
    this.variation,
    this.modifiers = const [],
    this.quantity = 1,
    this.note,
  });

  final MenuItem item;
  final Variation? variation;
  final List<ModifierOption> modifiers;
  final int quantity;
  final String? note;

  Money get modifiersTotal =>
      modifiers.fold(Money.zero, (sum, m) => sum + m.price);

  Money get unitPrice =>
      (variation?.price ?? item.priceFor(null)) + modifiersTotal;
}

// The menu sends an item's taxes as a list; item tax mode prices the line with their sum.
int _taxesPercent(Object? taxes) =>
    asMapList(taxes).fold<num>(0, (sum, tax) => sum + (num.tryParse('${tax['tax_percent']}') ?? 0)).round();
