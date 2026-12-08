import '../../../core/json.dart';

class KotItem {
  const KotItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.status,
    this.note,
    this.modifiers = const [],
  });

  final int id;
  final String name;
  final int quantity;
  final String status;
  final String? note;
  final List<String> modifiers;

  bool get isDone => status.toLowerCase() == 'ready';


  String get statusLabel => switch (status.toLowerCase()) {
        'pending' => 'لم يبدأ',
        'preparing' => 'في المطبخ',
        'cooking' => 'يطبخ',
        'ready' => 'جاهز',
        'served' => 'تم التقديم',
        'cancelled' => 'ملغي',
        _ => status,
      };

  factory KotItem.fromJson(Map<String, dynamic> json) => KotItem(
        id: asInt(pick(json, ['id', 'kot_item_id'])) ?? 0,
        name: localizedName(json, ['item_name', 'name']),
        quantity: asInt(pick(json, ['quantity', 'qty'])) ?? 1,
        status: (asString(pick(json, ['status'])) ?? 'pending').toLowerCase(),
        note: asString(pick(json, ['note', 'notes'])),
        modifiers: asMapList(pick(json, ['modifiers', 'options']))
            .map((m) => asString(pick(m, ['name', 'modifier_name'])) ?? '')
            .where((e) => e.isNotEmpty)
            .toList(),
      );
}

/// The order-type slug the server sends is `dine_in` / `pickup` / `delivery`.
/// A ticket must never print the raw value.
String? _typeLabel(String? name, String? slug) {
  if (name != null && name.trim().isNotEmpty) return name;
  return switch ((slug ?? '').toLowerCase()) {
    'dine_in' || 'dine' => 'صالة',
    'pickup' || 'takeaway' || 'take_away' => 'تيك أواي',
    'delivery' => 'توصيل',
    '' => null,
    _ => slug,
  };
}

class Kot {
  const Kot({
    required this.id,
    required this.number,
    required this.orderNumber,
    required this.status,
    required this.items,
    this.tableName,
    this.orderTypeName,
    this.customerName,
    this.waiterName,
    this.placedAt,
    this.ageMinutes = 0,
    this.placeName,
    this.note,
  });

  final int id;
  final String number;
  final String orderNumber;
  final String status;
  final List<KotItem> items;
  final String? tableName;
  final String? orderTypeName;
  final String? customerName;
  final String? waiterName;
  final DateTime? placedAt;
  final int ageMinutes;
  final String? placeName;
  final String? note;

  bool get isReady =>
      status.toLowerCase() == 'ready' || status.toLowerCase() == 'food_ready';

  String get statusLabel => switch (status.toLowerCase()) {
        'pending_confirmation' || 'pending' => 'جديدة',
        'in_kitchen' || 'preparing' || 'cooking' => 'قيد التحضير',
        'food_ready' || 'ready' => 'جاهزة للتقديم',
        'served' => 'تم التقديم',
        'cancelled' => 'ملغاة',
        _ => status,
      };

  factory Kot.fromJson(Map<String, dynamic> json) {
    final placed = asDate(pick(json, ['created_at', 'placed_at', 'time']));
    return Kot(
      id: asInt(pick(json, ['id', 'kot_id'])) ?? 0,
      number: asString(pick(json, ['kot_number', 'number', 'token_number'])) ?? '',
      orderNumber: asString(pick(json, ['order_number', 'formatted_order_number'])) ?? '',
      status: (asString(pick(json, ['status'])) ?? 'pending_confirmation').toLowerCase(),
      items: asMapList(pick(json, ['items', 'kot_items'])).map(KotItem.fromJson).toList(),
      tableName: asString(pick(json, ['table_name', 'table_code'])),
      orderTypeName: _typeLabel(
        asString(pick(json, ['order_type_name'])),
        asString(pick(json, ['order_type'])),
      ),
      customerName: asString(pick(json, ['customer_name'])),
      waiterName: asString(pick(json, ['waiter_name', 'user_name'])),
      placedAt: placed,
      ageMinutes: placed == null ? 0 : DateTime.now().difference(placed).inMinutes,
      placeName: asString(pick(json, ['kitchen_place_name', 'place_name'])),
      note: asString(pick(json, ['note', 'notes'])),
    );
  }
}
