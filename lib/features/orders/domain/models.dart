import '../../../core/json.dart';
import '../../../core/money.dart';

class OrderType {
  const OrderType({required this.id, required this.slug, required this.name, this.type});

  final int id;
  final String slug;
  final String name;
  final String? type;

  factory OrderType.fromJson(Map<String, dynamic> json) => OrderType(
        id: asInt(pick(json, ['id', 'order_type_id'])) ?? 0,
        slug: (asString(pick(json, ['slug', 'type'])) ?? '').toLowerCase(),
        name: localizedName(json, ['order_type_name', 'name', 'title']),
        type: asString(pick(json, ['type'])),
      );

  bool get isDineIn => slug.contains('dine') || name.contains('صالة');
  bool get isDelivery => slug.contains('delivery') || name.contains('توصيل');
  bool get isTakeAway =>
      slug.contains('take') || slug.contains('away') || name.contains('تيك');
}

class OrderLine {
  const OrderLine({
    required this.id,
    required this.name,
    required this.quantity,
    required this.price,
    this.note,
    this.variationName,
    this.modifiers = const [],
  });

  final int id;
  final String name;
  final int quantity;
  final Money price;
  final String? note;
  final String? variationName;
  final List<String> modifiers;

  Money get total => price * quantity;

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
        id: asInt(pick(json, ['id', 'order_item_id'])) ?? 0,
        name: localizedName(json, ['item_name', 'name', 'menu_item_name']),
        quantity: asInt(pick(json, ['quantity', 'qty'])) ?? 1,
        price: asMoney(pick(json, ['price', 'amount', 'unit_price'])),
        note: asString(pick(json, ['note', 'notes'])),
        variationName: asString(pick(json, ['variation_name', 'variation'])),
        modifiers: asMapList(pick(json, ['modifiers', 'modifier_options']))
            .map((m) => asString(pick(m, ['name', 'modifier_name'])) ?? '')
            .where((e) => e.isNotEmpty)
            .toList(),
      );
}

class OrderPayment {
  const OrderPayment({
    required this.id,
    required this.amount,
    required this.method,
    this.refunded = false,
    this.paidAt,
  });

  final int id;
  final Money amount;
  final String method;
  final bool refunded;
  final DateTime? paidAt;

  String get methodLabel => switch (method.toLowerCase()) {
        'cash' => 'نقدًا',
        'card' => 'بطاقة',
        'online' || 'wallet' => 'محفظة إلكترونية',
        'instapay' => 'إنستاباي',
        _ => method,
      };

  factory OrderPayment.fromJson(Map<String, dynamic> json) => OrderPayment(
        id: asInt(pick(json, ['id', 'payment_id'])) ?? 0,
        amount: asMoney(pick(json, ['amount', 'paid_amount'])),
        method: asString(pick(json, ['method', 'payment_method'])) ?? 'cash',
        refunded: asBool(pick(json, ['refunded', 'is_refunded'])),
        paidAt: asDate(pick(json, ['paid_at', 'created_at', 'date'])),
      );
}

class PosOrder {
  const PosOrder({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.orderStatus,
    required this.total,
    required this.amountPaid,
    this.orderTypeName,
    this.orderTypeSlug,
    this.tableName,
    this.customerName,
    this.customerPhone,
    this.createdAt,
    this.itemsCount = 0,
    this.items = const [],
    this.payments = const [],
    this.deliveryStatus,
    this.deliveryAddress,
    this.note,
    this.tempNumber,
    this.isOffline = false,
    this.kotIds = const [],
  });

  final int id;
  final String orderNumber;
  final String status;
  final String orderStatus;
  final Money total;
  final Money amountPaid;
  final String? orderTypeName;
  final String? orderTypeSlug;
  final String? tableName;
  final String? customerName;
  final String? customerPhone;
  final DateTime? createdAt;
  final int itemsCount;
  final List<OrderLine> items;
  final List<OrderPayment> payments;
  final String? deliveryStatus;
  final String? deliveryAddress;
  final String? note;
  final String? tempNumber;
  final bool isOffline;
  final List<int> kotIds;

  Money get balance => total - amountPaid;
  bool get isPaid => status.toLowerCase() == 'paid' || amountPaid >= total;

  String get statusLabel => switch (status.toLowerCase()) {
        'open' => 'مفتوح',
        'running' => 'جارٍ',
        'draft' => 'مسودة',
        'placed' => 'جديد',
        'confirmed' => 'مؤكد',
        'kot' => 'قيد التحضير',
        'billed' => 'بانتظار الدفع',
        'paid' => 'مدفوع',
        'payment_due' => 'دفع عند الاستلام',
        'canceled' || 'cancelled' => 'ملغي',
        'refunded' => 'مرتجع',
        _ => status,
      };

  String get displayNumber => tempNumber ?? (orderNumber.isEmpty ? '#$id' : orderNumber);

  factory PosOrder.fromJson(Map<String, dynamic> json) => PosOrder(
        id: asInt(pick(json, ['id', 'order_id'])) ?? 0,
        orderNumber: asString(pick(json, ['formatted_order_number', 'order_number', 'number'])) ?? '',
        status: (asString(pick(json, ['status'])) ?? 'placed').toLowerCase(),
        orderStatus: (asString(pick(json, ['order_status'])) ?? '').toLowerCase(),
        total: asMoney(pick(json, ['total', 'total_amount', 'grand_total'])),
        amountPaid: asMoney(pick(json, ['amount_paid', 'paid_amount'])),
        orderTypeName: asString(pick(json, ['order_type_name', 'order_type'])),
        orderTypeSlug: asString(pick(json, ['order_type_slug', 'type'])),
        tableName: asString(pick(json, ['table_name', 'table_code'])),
        customerName: asString(pick(json, ['customer_name', 'name'])),
        customerPhone: asString(pick(json, ['customer_phone', 'phone'])),
        createdAt: asDate(pick(json, ['created_at', 'date', 'ordered_at'])),
        itemsCount: asInt(pick(json, ['items_count', 'total_items'])) ??
            asMapList(pick(json, ['items', 'order_items'])).length,
        items: asMapList(pick(json, ['items', 'order_items'])).map(OrderLine.fromJson).toList(),
        payments: asMapList(pick(json, ['payments', 'order_payments']))
            .map(OrderPayment.fromJson)
            .toList(),
        deliveryStatus: asString(pick(json, ['delivery_status'])),
        deliveryAddress: asString(pick(json, ['delivery_address'])),
        note: asString(pick(json, ['note', 'order_note'])),
        kotIds: (pick(json, ['kot_ids']) as List?)?.map((e) => asInt(e) ?? 0).toList() ?? const [],
      );

  PosOrder asOffline(String temp) => PosOrder(
        id: id,
        orderNumber: orderNumber,
        status: status,
        orderStatus: orderStatus,
        total: total,
        amountPaid: amountPaid,
        orderTypeName: orderTypeName,
        orderTypeSlug: orderTypeSlug,
        tableName: tableName,
        customerName: customerName,
        customerPhone: customerPhone,
        createdAt: createdAt,
        itemsCount: itemsCount,
        items: items,
        payments: payments,
        deliveryStatus: deliveryStatus,
        deliveryAddress: deliveryAddress,
        note: note,
        tempNumber: temp,
        isOffline: true,
        kotIds: kotIds,
      );
}
